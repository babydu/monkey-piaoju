import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/application/auth_state.dart';
import 'sync_api_client.dart';
import 'sync_service.dart';

typedef SyncLifecycleTrigger = Future<void> Function({
  required AuthState current,
});

final syncApiClientProvider = Provider<SyncApiClient>((ref) {
  return SyncApiClient();
});

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    database: ref.watch(appDatabaseProvider),
    apiClient: ref.watch(syncApiClientProvider),
  );
});

final syncControllerProvider =
    AsyncNotifierProvider<SyncController, SyncRunResult?>(SyncController.new);

final cloudRestoreControllerProvider =
    AsyncNotifierProvider<CloudRestoreController, CloudRestoreApplyResult?>(
  CloudRestoreController.new,
);

final syncLifecycleAuthStateProvider = Provider<AuthState>((ref) {
  return ref.watch(authControllerProvider).valueOrNull ??
      const AuthState.guest();
});

final syncLifecycleIsSyncingProvider = Provider<bool>((ref) {
  return ref.watch(syncControllerProvider).isLoading;
});

final syncLifecycleTriggerProvider = Provider<SyncLifecycleTrigger>((ref) {
  return ({required AuthState current}) {
    return ref
        .read(syncControllerProvider.notifier)
        .pushMetadataSnapshotIfNeeded(current: current);
  };
});

final syncPeriodicIntervalProvider = Provider<Duration>((ref) {
  return const Duration(minutes: 15);
});

final cloudSavePendingProvider = FutureProvider<bool>((ref) async {
  ref.watch(syncControllerProvider);
  final authState = ref.watch(syncLifecycleAuthStateProvider);
  if (authState.isGuest) {
    return false;
  }

  final userId = authState.userId?.trim();
  if (userId == null || userId.isEmpty) {
    return false;
  }

  return ref
      .watch(appDatabaseProvider)
      .hasPendingCloudSyncChanges(userId: userId);
});

final latestCloudSaveAtProvider = FutureProvider<String?>((ref) async {
  ref.watch(syncControllerProvider);
  final authState = ref.watch(syncLifecycleAuthStateProvider);
  if (authState.isGuest) {
    return null;
  }

  final userId = authState.userId?.trim();
  if (userId == null || userId.isEmpty) {
    return null;
  }

  return ref
      .watch(syncServiceProvider)
      .latestSuccessfulMetadataSyncAt(userId: userId);
});

final latestCloudSaveSummaryProvider =
    FutureProvider<CloudSaveSummary?>((ref) async {
  ref.watch(syncControllerProvider);
  final authState = ref.watch(syncLifecycleAuthStateProvider);
  if (authState.isGuest) {
    return null;
  }

  final userId = authState.userId?.trim();
  if (userId == null || userId.isEmpty) {
    return null;
  }

  return ref
      .watch(syncServiceProvider)
      .latestSuccessfulCloudSaveSummary(userId: userId);
});

final cloudRestorePreparationProvider =
    FutureProvider<CloudRestorePreparation?>((ref) async {
  ref.watch(syncControllerProvider);
  final authState = ref.watch(syncLifecycleAuthStateProvider);
  if (authState.isGuest) {
    return null;
  }

  return ref
      .watch(syncServiceProvider)
      .buildCloudRestorePreparation(current: authState);
});

final cloudSaveRetryHintProvider = FutureProvider<String?>((ref) async {
  ref.watch(syncControllerProvider);
  final authState = ref.watch(syncLifecycleAuthStateProvider);
  if (authState.isGuest) {
    return null;
  }

  final userId = authState.userId?.trim();
  if (userId == null || userId.isEmpty) {
    return null;
  }

  final pendingImageUploads = await ref
      .watch(syncServiceProvider)
      .pendingTicketImageUploadCount(userId: userId);
  if (pendingImageUploads <= 0) {
    return null;
  }

  return '还有 $pendingImageUploads 张票据图片待补传，系统会在后续自动重试，也可以手动再次保存到云端。';
});

final cloudSaveProgressHintProvider = FutureProvider<String>((ref) async {
  ref.watch(syncControllerProvider);
  final authState = ref.watch(syncLifecycleAuthStateProvider);
  if (authState.isGuest) {
    return '登录后可启用云端保存';
  }

  final userId = authState.userId?.trim();
  if (userId == null || userId.isEmpty) {
    return '当前账号缺少用户标识';
  }

  final service = ref.watch(syncServiceProvider);
  final pendingChanges = await ref.watch(cloudSavePendingProvider.future);
  final pendingImageUploads =
      await service.pendingTicketImageUploadCount(userId: userId);

  if (pendingImageUploads > 0) {
    return '还有 $pendingImageUploads 张票据图片待补传，系统会自动重试，也可以手动再次保存到云端。';
  }

  if (pendingChanges) {
    return '当前还有本地内容未保存到云端。';
  }

  return '当前已是最新云端保存状态';
});

class SyncController extends AsyncNotifier<SyncRunResult?> {
  @override
  Future<SyncRunResult?> build() async {
    return null;
  }

  Future<SyncRunResult> pushMetadataSnapshot(
      {required AuthState current}) async {
    final previous = state.valueOrNull;
    state = const AsyncLoading<SyncRunResult?>().copyWithPrevious(state);
    try {
      final result = await ref
          .read(syncServiceProvider)
          .pushMetadataSnapshot(current: current);
      state = AsyncData(result);
      return result;
    } catch (error, stackTrace) {
      state = previous == null
          ? AsyncError(error, stackTrace)
          : AsyncData(previous);
      rethrow;
    }
  }

  Future<SyncRunResult?> pushMetadataSnapshotIfNeeded(
      {required AuthState current}) async {
    final service = ref.read(syncServiceProvider);
    final shouldPush =
        await service.shouldPushMetadataSnapshot(current: current);
    if (!shouldPush) {
      return state.valueOrNull;
    }

    final previous = state.valueOrNull;
    state = const AsyncLoading<SyncRunResult?>().copyWithPrevious(state);
    try {
      final result = await service.pushMetadataSnapshot(current: current);
      state = AsyncData(result);
      return result;
    } catch (error, stackTrace) {
      state = previous == null
          ? AsyncError(error, stackTrace)
          : AsyncData(previous);
      return previous;
    }
  }
}

class CloudRestoreController extends AsyncNotifier<CloudRestoreApplyResult?> {
  @override
  Future<CloudRestoreApplyResult?> build() async {
    return null;
  }

  Future<CloudRestoreApplyResult> restoreMissingTicketsFromSnapshot({
    required AuthState current,
  }) async {
    final previous = state.valueOrNull;
    state =
        const AsyncLoading<CloudRestoreApplyResult?>().copyWithPrevious(state);
    try {
      final result = await ref
          .read(syncServiceProvider)
          .restoreMissingTicketsFromSnapshot(current: current);
      state = AsyncData(result);
      return result;
    } catch (error, stackTrace) {
      state = previous == null
          ? AsyncError(error, stackTrace)
          : AsyncData(previous);
      rethrow;
    }
  }
}
