import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/database/app_database_web.dart';
import 'package:ticket_manager_app/core/database/database_models.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';
import 'package:ticket_manager_app/features/sync/application/sync_api_client.dart';
import 'package:ticket_manager_app/features/sync/application/sync_service.dart';

void main() {
  final current = AuthState(
    mode: AuthMode.authenticated,
    userId: 'user-001',
    phone: '13800000000',
    token: 'token-001',
    memberStatus: 'trial',
    memberPlan: 'free',
    trialEndsAt: DateTime(2030, 4, 24),
    isSuperAdmin: false,
    isMember: false,
    memberLabel: '试用会员',
    syncStatus: '试用中，可使用云端保存',
    cloudSpaceLabel: '0 MB / 0 MB',
  );

  Future<SyncMetadataSnapshot> buildRemoteSnapshot(
    AppDatabaseWeb database,
  ) async {
    return SyncMetadataSnapshot(
      syncedAt: '2026-04-22T08:30:00Z',
      tickets: await database.exportSyncTickets(userId: 'user-001'),
      tags: await database.exportSyncTags(userId: 'user-001'),
      collections: await database.exportSyncCollections(userId: 'user-001'),
      message: 'latest cloud metadata snapshot prepared',
    );
  }

  test('pushMetadataSnapshot enqueues task and marks it succeeded', () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicket(
      sourceLabel: '测试导入',
      userId: current.userId,
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          expect(tickets, isNotEmpty);
          expect(tags, isEmpty);
          expect(collections, isEmpty);
          expect(
            tickets.every((item) => item.userId == 'user-001'),
            isTrue,
          );
          expect(tags.every((item) => item.userId == 'user-001'), isTrue);
          expect(
            collections.every((item) => item.userId == 'user-001'),
            isTrue,
          );
          return SyncPushResult(
            success: true,
            stage: 'metadata_snapshot_persisted',
            syncedAt: '2026-04-21T12:00:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: 'ok',
          );
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    final result = await service.pushMetadataSnapshot(current: current);

    expect(result.metadata.success, isTrue);
    expect(result.ticketImages.totalCandidates, 0);
    expect(
      await database.getRunnableSyncTasks(beforeOrAt: DateTime.now()),
      isEmpty,
    );
  });

  test('pushMetadataSnapshot marks failed task for retry when api fails',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicket(
      sourceLabel: '测试导入',
      userId: current.userId,
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) {
          throw const AuthException('sync failed');
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await expectLater(
      () => service.pushMetadataSnapshot(current: current),
      throwsA(isA<AuthException>()),
    );

    expect(
      await database.getRunnableSyncTasks(
        beforeOrAt: DateTime.now().add(const Duration(seconds: 30)),
      ),
      isEmpty,
    );
    expect(
      await database.getRunnableSyncTasks(
        beforeOrAt: DateTime.now().add(const Duration(minutes: 2)),
        type: 'metadata_push',
      ),
      hasLength(1),
    );
  });

  test('pushMetadataSnapshot ignores stale metadata tasks from other users',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicket(
      sourceLabel: '测试导入',
      userId: current.userId,
    );
    await database.enqueueSyncTask(
      type: 'metadata_push',
      payload: '{"userId":"user-999"}',
    );

    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: 'metadata_snapshot_persisted',
            syncedAt: '2026-04-21T12:00:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: 'ok',
          );
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    final result = await service.pushMetadataSnapshot(current: current);

    expect(result.metadata.success, isTrue);
    final metadataTasks = await database.getSyncTasks(type: 'metadata_push');
    expect(metadataTasks, hasLength(2));
    expect(metadataTasks.where((task) => task.status == 'succeeded'),
        hasLength(1));
    expect(
      metadataTasks
          .where((task) => task.payload?.contains('user-999') ?? false)
          .single
          .status,
      'pending',
    );
  });

  test('pushMetadataSnapshot uploads ticket images after metadata sync',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    final ticketId = await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt.png',
      userId: current.userId,
    );

    final uploadedTicketIds = <String>[];
    final pushedTicketSnapshots = <List<SyncTicketRecord>>[];
    final pushedModes = <String?>[];
    var pushInvocationCount = 0;
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          pushInvocationCount += 1;
          pushedTicketSnapshots.add(List<SyncTicketRecord>.from(tickets));
          pushedModes.add(syncMode);
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: pushInvocationCount == 1
                ? '2026-04-21T12:00:00Z'
                : '2030-04-21T12:00:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: 'ok',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          uploadedTicketIds.add(ticketId);
          expect(filePath, '/tmp/receipt.png');
          expect(bytes, isNotEmpty);
          return const TicketImageUploadResponse(
            success: true,
            objectKey: 'img-001',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-001/receipt.png',
          );
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    final result = await service.pushMetadataSnapshot(current: current);

    expect(result.metadata.success, isTrue);
    expect(result.ticketImages.totalCandidates, 1);
    expect(result.ticketImages.uploadedCount, 1);
    expect(uploadedTicketIds, [ticketId]);
    expect(pushedTicketSnapshots, hasLength(2));
    expect(pushedModes, ['full', 'incremental']);

    final exported = await database.exportSyncTickets(userId: 'user-001');
    final uploaded = exported.singleWhere((item) => item.id == ticketId);
    expect(uploaded.imageOriginalRemoteObjectKey, isNotEmpty);
    expect(uploaded.imageOriginalRemoteDownloadUrl, isNotEmpty);
    expect(uploaded.imageOriginalUploadedAt, isNotEmpty);

    final firstSnapshotTicket =
        pushedTicketSnapshots.first.singleWhere((item) => item.id == ticketId);
    expect(firstSnapshotTicket.imageOriginalRemoteObjectKey, isNull);
    expect(firstSnapshotTicket.imageOriginalRemoteDownloadUrl, isNull);
    expect(firstSnapshotTicket.imageOriginalUploadedAt, isNull);

    final secondSnapshotTicket =
        pushedTicketSnapshots.last.singleWhere((item) => item.id == ticketId);
    expect(secondSnapshotTicket.imageOriginalRemoteObjectKey, isNotEmpty);
    expect(secondSnapshotTicket.imageOriginalRemoteDownloadUrl, isNotEmpty);
    expect(secondSnapshotTicket.imageOriginalUploadedAt, isNotEmpty);

    final secondRun = await service.pushMetadataSnapshot(current: current);
    expect(secondRun.metadata.stage, 'metadata_snapshot_skipped');
    expect(secondRun.ticketImages.totalCandidates, 0);
    expect(uploadedTicketIds, [ticketId]);
    expect(pushedTicketSnapshots, hasLength(2));
  });

  test('latestSuccessfulCloudSaveSummary includes metadata and image results',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt.png',
      userId: current.userId,
    );

    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2030-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>['metadata warning'],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return const TicketImageUploadResponse(
            success: true,
            objectKey: 'img-001',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-001/receipt.png',
          );
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await service.pushMetadataSnapshot(current: current);
    final summary =
        await service.latestSuccessfulCloudSaveSummary(userId: current.userId!);

    expect(summary, isNotNull);
    expect(summary!.syncMode, 'full');
    expect(summary.uploadedImages, 1);
    expect(summary.failedImages, 0);
    expect(summary.warningCount, 1);
    expect(summary.totalTickets, greaterThan(0));
  });

  test('buildCloudRestorePreparation summarizes latest restore readiness',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt.png',
      userId: current.userId,
    );

    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2030-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return const TicketImageUploadResponse(
            success: true,
            objectKey: 'img-001',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-001/receipt.png',
          );
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await service.pushMetadataSnapshot(current: current);

    final preparation =
        await service.buildCloudRestorePreparation(current: current);

    expect(preparation.latestSummary, isNotNull);
    expect(preparation.hasPendingLocalChanges, isFalse);
    expect(preparation.pendingImageUploads, 0);
    expect(preparation.hasBlockingIssues, isFalse);
  });

  test('buildCloudRestorePreparation reports pending local changes', () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicket(
      sourceLabel: '测试导入',
      userId: current.userId,
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: 'metadata_snapshot_persisted',
            syncedAt: '2026-04-21T12:00:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: 'ok',
          );
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    final preparation =
        await service.buildCloudRestorePreparation(current: current);

    expect(preparation.latestSummary, isNull);
    expect(preparation.hasPendingLocalChanges, isTrue);
    expect(preparation.pendingImageUploads, 0);
    expect(preparation.hasBlockingIssues, isTrue);
  });

  test('collectRestoreImageCandidates returns remote image download list',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt.png',
      userId: current.userId,
    );

    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2026-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return const TicketImageUploadResponse(
            success: true,
            objectKey: 'img-001',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-001/receipt.png',
          );
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await service.pushMetadataSnapshot(current: current);

    final candidates =
        await service.collectRestoreImageCandidates(current: current);

    expect(candidates, hasLength(1));
    expect(candidates.single.ticketId, isNotEmpty);
    expect(
      candidates.single.downloadUrl,
      '/api/files/ticket_images/img-001/receipt.png',
    );
  });

  test('downloadRestoreImagesPreview downloads all candidate images', () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-a.png',
      userId: current.userId,
    );
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-b.png',
      userId: current.userId,
    );

    final downloadedUrls = <String>[];
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2026-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return TicketImageUploadResponse(
            success: true,
            objectKey: 'img-$ticketId',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-$ticketId/receipt.png',
          );
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          downloadedUrls.add(downloadUrl);
          return Uint8List.fromList(<int>[1, 2, 3, 4]);
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await service.pushMetadataSnapshot(current: current);
    final result = await service.downloadRestoreImagesPreview(current: current);

    expect(result.totalCandidates, 2);
    expect(result.downloadedCount, 2);
    expect(result.failedCount, 0);
    expect(result.downloadedBytes, 8);
    expect(downloadedUrls, hasLength(2));
  });

  test('downloadRestoreImagesPreview records failed downloads and continues',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-a.png',
      userId: current.userId,
    );
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-b.png',
      userId: current.userId,
    );

    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2026-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return TicketImageUploadResponse(
            success: true,
            objectKey: 'img-$ticketId',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-$ticketId/receipt.png',
          );
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await service.pushMetadataSnapshot(current: current);
    final candidates =
        await service.collectRestoreImageCandidates(current: current);
    expect(candidates, hasLength(2));

    final failedUrl = candidates.first.downloadUrl;
    final okUrl = candidates.last.downloadUrl;

    final controlledService = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          throw StateError('should not push during download preview');
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          if (downloadUrl == failedUrl) {
            throw const AuthException('download failed');
          }
          if (downloadUrl == okUrl) {
            return Uint8List.fromList(<int>[1, 2, 3, 4]);
          }
          throw StateError('unexpected download url');
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    final result = await controlledService.downloadRestoreImagesPreview(
      current: current,
    );

    expect(result.totalCandidates, 2);
    expect(result.downloadedCount, 1);
    expect(result.failedCount, 1);
    expect(result.downloadedBytes, 4);
    expect(result.warnings, hasLength(1));
  });

  test('cacheRestoreImagesLocally writes downloaded images to cache files',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-a.png',
      userId: current.userId,
    );

    final fileAccess = _FakeSyncFileAccess(
      cacheDirectory: '/tmp/cloud_restore_cache',
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2026-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return TicketImageUploadResponse(
            success: true,
            objectKey: 'img-$ticketId',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-$ticketId/receipt.png',
          );
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          return Uint8List.fromList(<int>[1, 2, 3, 4]);
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: fileAccess,
    );

    await service.pushMetadataSnapshot(current: current);
    final result = await service.cacheRestoreImagesLocally(current: current);

    expect(result.totalCandidates, 1);
    expect(result.failedCount, 0);
    expect(result.downloaded, hasLength(1));
    expect(result.cacheDirectory, '/tmp/cloud_restore_cache/user-001');
    expect(result.downloaded.single.localPath,
        '/tmp/cloud_restore_cache/user-001/${result.downloaded.single.ticketId}_original.bin');
    expect(fileAccess.writtenFiles.keys, [result.downloaded.single.localPath]);
    expect(fileAccess.writtenFiles[result.downloaded.single.localPath],
        Uint8List.fromList(<int>[1, 2, 3, 4]));
  });

  test(
      'cacheRestoreImagesLocally keeps successful files when one download fails',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-a.png',
      userId: current.userId,
    );
    await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-b.png',
      userId: current.userId,
    );

    final bootstrapService = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2026-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return TicketImageUploadResponse(
            success: true,
            objectKey: 'img-$ticketId',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-$ticketId/receipt.png',
          );
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await bootstrapService.pushMetadataSnapshot(current: current);
    final candidates =
        await bootstrapService.collectRestoreImageCandidates(current: current);
    expect(candidates, hasLength(2));

    final failUrl = candidates.first.downloadUrl;
    final fileAccess = _FakeSyncFileAccess();
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          throw StateError('should not push during restore cache');
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          if (downloadUrl == failUrl) {
            throw const AuthException('download failed');
          }
          return Uint8List.fromList(<int>[5, 6, 7]);
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: fileAccess,
    );

    final result = await service.cacheRestoreImagesLocally(current: current);

    expect(result.totalCandidates, 2);
    expect(result.downloaded, hasLength(1));
    expect(result.failedCount, 1);
    expect(result.warnings, hasLength(1));
    expect(fileAccess.writtenFiles, hasLength(1));
  });

  test('buildRestoreInputSnapshot aligns cached image paths with tickets',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    final firstTicketId = await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-a.png',
      userId: current.userId,
    );
    final secondTicketId = await database.createDraftTicketWithImage(
      sourceLabel: '测试导入',
      imageOriginalPath: '/tmp/receipt-b.png',
      userId: current.userId,
    );

    final bootstrapService = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: syncMode == 'incremental'
                ? 'metadata_delta_persisted'
                : 'metadata_snapshot_persisted',
            syncedAt: '2026-04-22T08:30:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: '最近一次云端保存已完成',
          );
        },
        onUploadTicketImage: ({
          required current,
          required ticketId,
          required filePath,
          required bytes,
        }) async {
          return TicketImageUploadResponse(
            success: true,
            objectKey: 'img-$ticketId',
            fileName: 'receipt.png',
            downloadUrl: '/api/files/ticket_images/img-$ticketId/receipt.png',
          );
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    await bootstrapService.pushMetadataSnapshot(current: current);
    await database.softDeleteTicket(
      ticketId: secondTicketId,
      userId: current.userId,
    );

    final fileAccess = _FakeSyncFileAccess(
      cacheDirectory: '/tmp/cloud_restore_cache',
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          throw StateError('should not push during restore snapshot');
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          if (downloadUrl.contains(firstTicketId)) {
            return Uint8List.fromList(<int>[1, 2, 3, 4]);
          }
          throw const AuthException('download failed');
        },
        onFetchLatestMetadataSnapshot: ({required current}) {
          return buildRemoteSnapshot(database);
        },
      ),
      fileAccess: fileAccess,
    );

    final snapshot = await service.buildRestoreInputSnapshot(current: current);

    expect(snapshot.syncedAt, '2026-04-22T08:30:00Z');
    expect(snapshot.cachedImageCount, 1);
    expect(snapshot.failedImageCount, 0);
    expect(
      snapshot.tickets.any((item) => item.ticketId == secondTicketId),
      isFalse,
    );
    final restoredTicket =
        snapshot.tickets.singleWhere((item) => item.ticketId == firstTicketId);
    expect(
      restoredTicket.cachedImagePath,
      '/tmp/cloud_restore_cache/user-001/${firstTicketId}_original.bin',
    );
    expect(
      restoredTicket.remoteDownloadUrl,
      '/api/files/ticket_images/img-$firstTicketId/receipt.png',
    );
  });

  test('restoreMissingTicketsFromSnapshot inserts missing remote tickets',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    final fileAccess = _FakeSyncFileAccess(
      cacheDirectory: '/tmp/cloud_restore_cache',
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          throw StateError('should not push during restore');
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          return Uint8List.fromList(<int>[1, 2, 3, 4]);
        },
        onFetchLatestMetadataSnapshot: ({required current}) async {
          return const SyncMetadataSnapshot(
            syncedAt: '2026-04-22T08:30:00Z',
            tickets: [
              SyncTicketRecord(
                id: 'remote-ticket-001',
                userId: 'user-001',
                title: '远端恢复票据',
                type: '火车票',
                ticketDate: '2026-04-18',
                expireDate: null,
                ocrRawText: 'ocr',
                ocrEditedText: 'edited',
                aiSummary: 'summary',
                remark: 'remark',
                tagIds: ['tag-001'],
                collectionId: 'collection-001',
                isPrivate: false,
                isDeleted: false,
                deletedAt: null,
                createdAt: '2026-04-20T10:00:00Z',
                updatedAt: '2026-04-21T10:00:00Z',
                imageOriginalPath: null,
                imageOriginalRemoteObjectKey: null,
                imageOriginalRemoteDownloadUrl:
                    '/api/files/ticket_images/img-remote-ticket-001/receipt.png',
                imageOriginalUploadedAt: '2026-04-21T10:00:00Z',
                imageOriginalByteSize: 4,
                imageCorrectedPath: null,
              ),
            ],
            tags: [
              SyncTagRecord(
                id: 'tag-001',
                userId: 'user-001',
                name: '差旅',
                color: '#0D9488',
                createdAt: '2026-04-20T10:00:00Z',
              ),
            ],
            collections: [
              SyncCollectionRecord(
                id: 'collection-001',
                userId: 'user-001',
                name: '差旅',
                coverImage: null,
                createdAt: '2026-04-20T10:00:00Z',
              ),
            ],
            message: 'latest cloud metadata snapshot prepared',
          );
        },
      ),
      fileAccess: fileAccess,
    );

    final result = await service.restoreMissingTicketsFromSnapshot(
      current: current,
    );

    expect(result.totalTickets, 1);
    expect(result.restoredCount, 1);
    expect(result.skippedExistingCount, 0);

    final detail = await database.getTicketDetail(
      'remote-ticket-001',
      userId: current.userId,
    );
    expect(detail, isNotNull);
    expect(detail!.title, '远端恢复票据');
    expect(
      detail.imageOriginalPath,
      '/tmp/cloud_restore_cache/user-001/remote-ticket-001_original.bin',
    );
  });

  test('restoreMissingTicketsFromSnapshot skips tickets already stored locally',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    const existingTicketId = 'remote-ticket-001';
    await database.createDraftTicketWithImage(
      ticketId: existingTicketId,
      sourceLabel: '本地已存在',
      imageOriginalPath: '/tmp/existing.png',
      userId: current.userId,
    );

    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          throw StateError('should not push during restore');
        },
        onDownloadTicketImage: ({
          required current,
          required downloadUrl,
        }) async {
          return Uint8List.fromList(<int>[1, 2, 3, 4]);
        },
        onFetchLatestMetadataSnapshot: ({required current}) async {
          return const SyncMetadataSnapshot(
            syncedAt: '2026-04-22T08:30:00Z',
            tickets: [
              SyncTicketRecord(
                id: existingTicketId,
                userId: 'user-001',
                title: '远端恢复票据',
                type: '火车票',
                ticketDate: '2026-04-18',
                expireDate: null,
                ocrRawText: 'ocr',
                ocrEditedText: 'edited',
                aiSummary: 'summary',
                remark: 'remark',
                tagIds: ['tag-001'],
                collectionId: 'collection-001',
                isPrivate: false,
                isDeleted: false,
                deletedAt: null,
                createdAt: '2026-04-20T10:00:00Z',
                updatedAt: '2026-04-21T10:00:00Z',
                imageOriginalPath: null,
                imageOriginalRemoteObjectKey: null,
                imageOriginalRemoteDownloadUrl:
                    '/api/files/ticket_images/img-remote-ticket-001/receipt.png',
                imageOriginalUploadedAt: '2026-04-21T10:00:00Z',
                imageOriginalByteSize: 4,
                imageCorrectedPath: null,
              ),
            ],
            tags: [],
            collections: [],
            message: 'latest cloud metadata snapshot prepared',
          );
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    final result = await service.restoreMissingTicketsFromSnapshot(
      current: current,
    );

    expect(result.totalTickets, 1);
    expect(result.restoredCount, 0);
    expect(result.skippedExistingCount, 1);

    final detail = await database.getTicketDetail(
      existingTicketId,
      userId: current.userId,
    );
    expect(detail, isNotNull);
    expect(detail!.title, '本地已存在导入票据草稿');
    expect(detail.imageOriginalPath, '/tmp/existing.png');
  });

  test('shouldPushMetadataSnapshot only returns true when local changes exist',
      () async {
    final database = AppDatabaseWeb();
    await database.seedDemoDataIfEmpty();
    await database.createDraftTicket(
      sourceLabel: '初始票据',
      userId: current.userId,
    );
    final service = SyncService(
      database: database,
      apiClient: _FakeSyncApiClient(
        onPush: ({
          required current,
          required tickets,
          required tags,
          required collections,
          required syncMode,
          required baseSyncedAt,
        }) async {
          return SyncPushResult(
            success: true,
            stage: 'metadata_snapshot_persisted',
            syncedAt: '2026-04-21T12:00:00Z',
            acceptedTickets: tickets.length,
            acceptedTags: tags.length,
            acceptedCollections: collections.length,
            totalTickets: tickets.length,
            totalTags: tags.length,
            totalCollections: collections.length,
            warnings: const <String>[],
            message: 'ok',
          );
        },
      ),
      fileAccess: _FakeSyncFileAccess(),
    );

    expect(
      await service.shouldPushMetadataSnapshot(current: current),
      isTrue,
    );

    await service.pushMetadataSnapshot(current: current);

    expect(
      await service.shouldPushMetadataSnapshot(current: current),
      isFalse,
    );

    await database.createDraftTicket(
      sourceLabel: '新增票据',
      userId: current.userId,
    );

    expect(
      await service.shouldPushMetadataSnapshot(current: current),
      isTrue,
    );
  });
}

class _FakeSyncApiClient extends SyncApiClient {
  _FakeSyncApiClient({
    required this.onPush,
    this.onUploadTicketImage,
    this.onDownloadTicketImage,
    this.onFetchLatestMetadataSnapshot,
  });

  final Future<SyncPushResult> Function({
    required AuthState current,
    required List<SyncTicketRecord> tickets,
    required List<SyncTagRecord> tags,
    required List<SyncCollectionRecord> collections,
    required String? syncMode,
    required String? baseSyncedAt,
  }) onPush;

  final Future<TicketImageUploadResponse> Function({
    required AuthState current,
    required String ticketId,
    required String filePath,
    required List<int> bytes,
  })? onUploadTicketImage;

  final Future<Uint8List> Function({
    required AuthState current,
    required String downloadUrl,
  })? onDownloadTicketImage;

  final Future<SyncMetadataSnapshot> Function({
    required AuthState current,
  })? onFetchLatestMetadataSnapshot;

  @override
  Future<SyncPushResult> pushMetadataSnapshot({
    required AuthState current,
    required List<SyncTicketRecord> tickets,
    required List<SyncTagRecord> tags,
    required List<SyncCollectionRecord> collections,
    String? syncMode,
    String? baseSyncedAt,
  }) {
    return onPush(
      current: current,
      tickets: tickets,
      tags: tags,
      collections: collections,
      syncMode: syncMode,
      baseSyncedAt: baseSyncedAt,
    );
  }

  @override
  Future<TicketImageUploadResponse> uploadTicketImage({
    required AuthState current,
    required String ticketId,
    required String filePath,
    required bytes,
  }) {
    final handler = onUploadTicketImage;
    if (handler == null) {
      throw UnimplementedError();
    }
    return handler(
      current: current,
      ticketId: ticketId,
      filePath: filePath,
      bytes: List<int>.from(bytes),
    );
  }

  @override
  Future<Uint8List> downloadTicketImage({
    required AuthState current,
    required String downloadUrl,
  }) {
    final handler = onDownloadTicketImage;
    if (handler == null) {
      throw UnimplementedError();
    }
    return handler(current: current, downloadUrl: downloadUrl);
  }

  @override
  Future<SyncMetadataSnapshot> fetchLatestMetadataSnapshot({
    required AuthState current,
  }) {
    final handler = onFetchLatestMetadataSnapshot;
    if (handler == null) {
      throw UnimplementedError();
    }
    return handler(current: current);
  }
}

class _FakeSyncFileAccess extends SyncFileAccess {
  _FakeSyncFileAccess({this.cacheDirectory = '/tmp/cloud_restore_cache'});

  final String cacheDirectory;
  final Map<String, Uint8List> writtenFiles = <String, Uint8List>{};

  @override
  String basename(String path) => 'receipt.png';

  @override
  Future<bool> exists(String path) async => true;

  @override
  Future<Uint8List> readAsBytes(String path) async =>
      Uint8List.fromList(<int>[1, 2, 3]);

  @override
  Future<String> restoreCacheDirectoryPath() async => cacheDirectory;

  @override
  Future<void> writeAsBytes(String path, Uint8List bytes) async {
    writtenFiles[path] = bytes;
  }
}
