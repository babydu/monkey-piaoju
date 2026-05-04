import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_providers.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';

void main() {
  test('renewTrialMembership keeps previous auth state when request fails',
      () async {
    const previous = AuthState(
      mode: AuthMode.authenticated,
      userId: 'user-001',
      phone: '13800000000',
      token: 'token-001',
      memberStatus: 'inactive',
      memberPlan: 'free',
      isSuperAdmin: false,
      isMember: false,
      memberLabel: '免费版',
      syncStatus: '已登录，可继续升级会员并启用云端保存',
      cloudSpaceLabel: '0 MB / 0 MB',
    );

    final container = ProviderContainer(
      overrides: [
        authStorageProvider.overrideWithValue(
          _FakeSecureStorage(
            seed: <String, String>{
              'ticket_manager.auth.session': jsonEncode(previous.toJson()),
            },
          ),
        ),
        authApiClientProvider.overrideWithValue(
          _ThrowingAuthApiClient(const AuthException('Invalid module')),
        ),
      ],
    );
    addTearDown(container.dispose);

    final initial = await container.read(authControllerProvider.future);
    expect(initial.userId, 'user-001');

    await expectLater(
      container.read(authControllerProvider.notifier).renewTrialMembership(),
      throwsA(
        isA<AuthException>()
            .having((error) => error.message, 'message', 'Invalid module'),
      ),
    );

    final current = container.read(authControllerProvider).valueOrNull;
    expect(current, isNotNull);
    expect(current?.isGuest, isFalse);
    expect(current?.userId, 'user-001');
    expect(current?.memberStatus, 'inactive');
  });
}

class _ThrowingAuthApiClient extends AuthApiClient {
  _ThrowingAuthApiClient(this.error);

  final AuthException error;

  @override
  Future<AuthState> renewTrialMembership({required AuthState current}) async {
    throw error;
  }
}

class _FakeSecureStorage extends FlutterSecureStorage {
  _FakeSecureStorage({Map<String, String>? seed}) : _values = {...?seed};

  final Map<String, String> _values;

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _values.remove(key);
  }
}
