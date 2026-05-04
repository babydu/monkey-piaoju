import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/config/app_config.dart';
import '../../../core/database/database_provider.dart';
import 'auth_api_client.dart';
import 'auth_state.dart';
import 'member_access.dart';

const _authSessionStorageKey = 'ticket_manager.auth.session';

final authStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final authApiClientProvider = Provider<AuthApiClient>((ref) {
  return AuthApiClient();
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);

final pendingSmsSendResultProvider = StateProvider<SmsSendResult?>(
  (ref) => null,
);

final memberAccessProvider = Provider<MemberAccess>((ref) {
  final authState =
      ref.watch(authControllerProvider).valueOrNull ?? const AuthState.guest();
  return MemberAccess(authState);
});

class AuthController extends AsyncNotifier<AuthState> {
  FlutterSecureStorage get _storage => ref.read(authStorageProvider);

  @override
  Future<AuthState> build() async {
    final raw = await _storage.read(key: _authSessionStorageKey);
    if (raw == null || raw.isEmpty) {
      return const AuthState.guest();
    }

    try {
      final restored =
          AuthState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return _hydrateSession(restored);
    } catch (_) {
      await _storage.delete(key: _authSessionStorageKey);
      return const AuthState.guest();
    }
  }

  Future<void> continueAsGuest() async {
    const guest = AuthState.guest();
    await _persist(guest);
    state = const AsyncData(guest);
  }

  Future<SmsSendResult> sendSmsCode({required String phone}) async {
    ref.read(pendingSmsSendResultProvider.notifier).state = null;
    final result =
        await ref.read(authApiClientProvider).sendSmsCode(phone: phone);
    ref.read(pendingSmsSendResultProvider.notifier).state = result;
    return result;
  }

  Future<void> verifySmsCode({
    required String phone,
    required String code,
    String? bizId,
  }) async {
    final previous = state.valueOrNull ?? const AuthState.guest();
    await _runAuthenticatedMutation(previous, () async {
      final effectiveBizId =
          bizId ?? ref.read(pendingSmsSendResultProvider)?.bizId;
      final session = await ref
          .read(authApiClientProvider)
          .verifySmsCode(phone: phone, code: code, bizId: effectiveBizId);
      final userId = session.userId;
      if (userId != null && userId.isNotEmpty) {
        await ref.read(appDatabaseProvider).bindGuestDataToUser(userId: userId);
      }
      await _persist(session);
      ref.read(pendingSmsSendResultProvider.notifier).state = null;
      return session;
    });
  }

  Future<void> refreshMembership() async {
    final current = state.valueOrNull ?? await future;
    if (current.isGuest) {
      return;
    }

    await _runAuthenticatedMutation(current, () async {
      final refreshed =
          await ref.read(authApiClientProvider).refreshAuth(current: current);
      await _persist(refreshed);
      return refreshed;
    });
  }

  Future<void> renewTrialMembership() async {
    final current = state.valueOrNull ?? await future;
    if (current.isGuest) {
      throw const AuthException('请先登录后再开启或续期试用会员');
    }

    await _runAuthenticatedMutation(current, () async {
      final refreshed = await ref
          .read(authApiClientProvider)
          .renewTrialMembership(current: current);
      await _persist(refreshed);
      return refreshed;
    });
  }

  Future<void> signOut() async {
    await _storage.delete(key: _authSessionStorageKey);
    ref.read(pendingSmsSendResultProvider.notifier).state = null;
    state = const AsyncData(AuthState.guest());
  }

  Future<void> _persist(AuthState session) {
    return _storage.write(
      key: _authSessionStorageKey,
      value: jsonEncode(session.toJson()),
    );
  }

  Future<AuthState> _runAuthenticatedMutation(
    AuthState previous,
    Future<AuthState> Function() action,
  ) async {
    state = AsyncData(previous);
    final result = await AsyncValue.guard(action);
    if (result.hasError) {
      state = AsyncData(previous);
      final error = result.error;
      if (error is AuthException) {
        throw error;
      }
      throw AuthException(error.toString());
    }
    state = result;
    return result.requireValue;
  }

  Future<AuthState> _hydrateSession(AuthState restored) async {
    if (restored.isGuest || !AppConfig.hasPocketBaseConfigured) {
      return restored;
    }

    final token = restored.token;
    if (token == null || token.isEmpty) {
      return restored;
    }

    try {
      final refreshed =
          await ref.read(authApiClientProvider).refreshAuth(current: restored);
      await _persist(refreshed);
      return refreshed;
    } on AuthException catch (error) {
      if (error.isInvalidSession) {
        await _storage.delete(key: _authSessionStorageKey);
        ref.read(pendingSmsSendResultProvider.notifier).state = null;
        return const AuthState.guest();
      }
      return restored;
    }
  }
}
