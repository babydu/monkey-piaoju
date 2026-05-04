import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ticket_manager_app/app/app.dart';
import 'package:ticket_manager_app/core/database/app_database_service.dart';
import 'package:ticket_manager_app/core/database/database_models.dart';
import 'package:ticket_manager_app/core/database/database_provider.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_providers.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';
import 'package:ticket_manager_app/features/home/presentation/home_page.dart';
import 'package:ticket_manager_app/features/home/presentation/home_providers.dart';
import 'package:ticket_manager_app/features/payments/application/payment_api_client.dart';
import 'package:ticket_manager_app/features/payments/presentation/membership_page.dart';
import 'package:ticket_manager_app/features/profile/presentation/profile_page.dart';
import 'package:ticket_manager_app/features/settings/presentation/settings_page.dart';
import 'package:ticket_manager_app/features/sync/application/sync_api_client.dart';
import 'package:ticket_manager_app/features/sync/application/sync_providers.dart';
import 'package:ticket_manager_app/features/sync/application/sync_service.dart';
import 'package:ticket_manager_app/features/sync/presentation/cloud_restore_page.dart';
import 'package:ticket_manager_app/features/tickets/presentation/ticket_detail_page.dart';

void main() {
  testWidgets('home page renders top bar', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TicketManagerApp()));
    await tester.pump();

    expect(find.text('票据管理'), findsOneWidget);
  });

  testWidgets('app triggers lifecycle sync when entering background', (
    tester,
  ) async {
    AuthState? syncedState;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncLifecycleAuthStateProvider.overrideWithValue(
            const AuthState(
              mode: AuthMode.authenticated,
              userId: 'user-001',
              phone: '13800000000',
              token: 'token-001',
              memberStatus: 'trial',
              memberPlan: 'free',
              isSuperAdmin: false,
              isMember: false,
              memberLabel: '试用会员',
              syncStatus: '试用中，可使用云端保存',
              cloudSpaceLabel: '0 MB / 0 MB',
            ),
          ),
          syncLifecycleIsSyncingProvider.overrideWithValue(false),
          syncLifecycleTriggerProvider.overrideWithValue(({
            required current,
          }) async {
            syncedState = current;
          }),
        ],
        child: const TicketManagerApp(),
      ),
    );
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(syncedState?.userId, 'user-001');
  });

  testWidgets('app triggers periodic sync while in foreground', (tester) async {
    var syncCount = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncLifecycleAuthStateProvider.overrideWithValue(
            const AuthState(
              mode: AuthMode.authenticated,
              userId: 'user-001',
              phone: '13800000000',
              token: 'token-001',
              memberStatus: 'trial',
              memberPlan: 'free',
              isSuperAdmin: false,
              isMember: false,
              memberLabel: '试用会员',
              syncStatus: '试用中，可使用云端保存',
              cloudSpaceLabel: '0 MB / 0 MB',
            ),
          ),
          syncLifecycleIsSyncingProvider.overrideWithValue(false),
          syncLifecycleTriggerProvider.overrideWithValue(({
            required current,
          }) async {
            syncCount += 1;
          }),
          syncPeriodicIntervalProvider.overrideWithValue(
            const Duration(seconds: 1),
          ),
        ],
        child: const TicketManagerApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 10));

    expect(syncCount, 1);
  });

  testWidgets('home page shows empty state when no tickets exist',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homePageDataProvider.overrideWith(
            (ref) async => const HomePageData(
              tags: <AppTag>[],
              collections: <TicketCollection>[],
              tickets: <TicketCardRecord>[],
            ),
          ),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();

    expect(find.text('当前筛选条件下没有票据'), findsOneWidget);
    expect(find.text('重置筛选'), findsOneWidget);
  });

  testWidgets('ticket detail shows missing state for unknown ticket', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ticketDetailProvider('missing-ticket').overrideWith(
            (ref) async => null,
          ),
        ],
        child: const MaterialApp(
          home: TicketDetailPage(ticketId: 'missing-ticket'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('未找到票据'), findsOneWidget);
    expect(find.textContaining('missing-ticket'), findsOneWidget);
  });

  testWidgets('ticket detail shows image fallback when file is invalid', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ticketDetailProvider('ticket-with-image').overrideWith(
            (ref) async => const TicketDetailRecord(
              id: 'ticket-with-image',
              title: '相册导入票据',
              type: '待整理',
              ticketDate: null,
              expireDate: null,
              summary: '等待 OCR',
              ocrRawText: '原始文本',
              ocrEditedText: '编辑文本',
              remark: '备注',
              isPrivate: false,
              tagNames: <String>[],
              collectionName: null,
              imageOriginalPath: '/invalid/path/to/image.png',
              imageOriginalRemoteDownloadUrl: null,
              imageOriginalUploadedAt: null,
              updatedAt: '2026-04-20T10:00:00.000',
            ),
          ),
        ],
        child: const MaterialApp(
          home: TicketDetailPage(ticketId: 'ticket-with-image'),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });

  testWidgets('ticket detail uses remote preview when local image is missing', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ticketDetailProvider('ticket-remote-image').overrideWith(
            (ref) async => const TicketDetailRecord(
              id: 'ticket-remote-image',
              title: '云端票据',
              type: '待整理',
              ticketDate: null,
              expireDate: null,
              summary: '等待回放',
              ocrRawText: '原始文本',
              ocrEditedText: '编辑文本',
              remark: '备注',
              isPrivate: false,
              tagNames: <String>[],
              collectionName: null,
              imageOriginalPath: '/invalid/path/to/image.png',
              imageOriginalRemoteDownloadUrl: 'https://example.com/ticket.png',
              imageOriginalUploadedAt: '2026-04-21T12:00:00.000',
              updatedAt: '2026-04-21T12:00:00.000',
            ),
          ),
        ],
        child: const MaterialApp(
          home: TicketDetailPage(ticketId: 'ticket-remote-image'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('云端预览'), findsOneWidget);
  });

  testWidgets('ticket detail resolves relative remote preview url',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ticketDetailProvider('ticket-relative-remote-image').overrideWith(
            (ref) async => const TicketDetailRecord(
              id: 'ticket-relative-remote-image',
              title: '相对地址云端票据',
              type: '待整理',
              ticketDate: null,
              expireDate: null,
              summary: '等待回放',
              ocrRawText: '原始文本',
              ocrEditedText: '编辑文本',
              remark: '备注',
              isPrivate: false,
              tagNames: <String>[],
              collectionName: null,
              imageOriginalPath: '/invalid/path/to/image.png',
              imageOriginalRemoteDownloadUrl:
                  '/api/files/ticket_images/img-001/receipt.png',
              imageOriginalUploadedAt: '2026-04-21T12:00:00.000',
              updatedAt: '2026-04-21T12:00:00.000',
            ),
          ),
        ],
        child: const MaterialApp(
          home: TicketDetailPage(ticketId: 'ticket-relative-remote-image'),
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });

  testWidgets('cloud restore page renders restore readiness summary', (
    tester,
  ) async {
    final database = _FakeAppDatabaseService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncLifecycleAuthStateProvider.overrideWithValue(
            const AuthState(
              mode: AuthMode.authenticated,
              userId: 'user-001',
              phone: '13800000000',
              token: 'token-001',
              memberStatus: 'trial',
              memberPlan: 'free',
              isSuperAdmin: false,
              isMember: false,
              memberLabel: '试用会员',
              syncStatus: '试用中，可使用云端保存',
              cloudSpaceLabel: '0 MB / 0 MB',
            ),
          ),
          cloudRestorePreparationProvider.overrideWith(
            (ref) async => const CloudRestorePreparation(
              latestSummary: CloudSaveSummary(
                syncedAt: '2026-04-22T08:30:00.000Z',
                syncMode: 'incremental',
                metadataStage: 'metadata_delta_persisted',
                acceptedTickets: 3,
                totalTickets: 3,
                acceptedTags: 2,
                totalTags: 2,
                acceptedCollections: 1,
                totalCollections: 1,
                uploadedImages: 2,
                failedImages: 0,
                warningCount: 0,
                message: '最近一次云端保存已完成',
              ),
              hasPendingLocalChanges: true,
              pendingImageUploads: 2,
            ),
          ),
          syncServiceProvider.overrideWithValue(
            SyncService(
              database: database,
              apiClient: _FakeSyncApiClient(
                snapshot: const SyncMetadataSnapshot(
                  syncedAt: '2026-04-22T08:30:00.000Z',
                  tickets: [
                    SyncTicketRecord(
                      id: 'remote-ticket-001',
                      userId: 'user-001',
                      title: '远端票据',
                      type: '机票',
                      ticketDate: '2026-04-22',
                      expireDate: null,
                      ocrRawText: 'ocr',
                      ocrEditedText: 'edited',
                      aiSummary: 'summary',
                      remark: 'remark',
                      tagIds: <String>[],
                      collectionId: null,
                      isPrivate: false,
                      isDeleted: false,
                      deletedAt: null,
                      createdAt: '2026-04-22T08:00:00.000Z',
                      updatedAt: '2026-04-22T08:30:00.000Z',
                      imageOriginalPath: null,
                      imageOriginalRemoteObjectKey: null,
                      imageOriginalRemoteDownloadUrl:
                          '/api/files/ticket_images/img-remote-ticket-001/receipt.png',
                      imageOriginalUploadedAt: '2026-04-22T08:30:00.000Z',
                      imageOriginalByteSize: 3,
                      imageCorrectedPath: null,
                    ),
                  ],
                  tags: <SyncTagRecord>[],
                  collections: <SyncCollectionRecord>[],
                  message: 'latest cloud metadata snapshot prepared',
                ),
              ),
              fileAccess: _FakeSyncFileAccess(),
            ),
          ),
        ],
        child: const MaterialApp(home: CloudRestorePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('从云端恢复', skipOffstage: false), findsWidgets);
    expect(find.text('恢复准备状态'), findsOneWidget);
    expect(find.text('恢复前基础提醒'), findsOneWidget);
    expect(find.text('图片补传进度'), findsOneWidget);
    expect(
      find.text('当前设备还有未保存到云端的本地变更。建议先保存到云端，再基于同一批摘要执行恢复。'),
      findsOneWidget,
    );

    await tester.dragUntilVisible(
      find.text('最近一次云端保存', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.text('最近一次云端保存', skipOffstage: false), findsOneWidget);
    expect(find.text('票据同步', skipOffstage: false), findsOneWidget);
    expect(find.text('可恢复票据', skipOffstage: false), findsNothing);

    await tester.dragUntilVisible(
      find.text('恢复缺失票据', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.text('恢复缺失票据'), findsOneWidget);
    expect(find.text('恢复模式', skipOffstage: false), findsOneWidget);
    expect(
      find.textContaining('建议先回到个人中心执行“保存到云端”', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.textContaining('还有 2 张票据图片待补传', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.text('恢复缺失票据'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.textContaining('已从云端恢复 1 张缺失票据'), findsOneWidget);
    expect(database.restoredTicketIds, ['remote-ticket-001']);
  });

  testWidgets('profile page shows merged cloud save progress hint', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthState(
                mode: AuthMode.authenticated,
                userId: 'user-001',
                phone: '13800000000',
                token: 'token-001',
                memberStatus: 'trial',
                memberPlan: 'free',
                isSuperAdmin: false,
                isMember: false,
                memberLabel: '试用会员',
                syncStatus: '试用中，可使用云端保存',
                cloudSpaceLabel: '0 MB / 0 MB',
              ),
            ),
          ),
          cloudSaveProgressHintProvider.overrideWith(
            (ref) async => '还有 2 张票据图片待补传，系统会自动重试，也可以手动再次保存到云端。',
          ),
          latestCloudSaveAtProvider.overrideWith(
            (ref) async => '2026-04-22T08:30:00.000Z',
          ),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('保存进度'), findsOneWidget);
    expect(
      find.text('还有 2 张票据图片待补传，系统会自动重试，也可以手动再次保存到云端。'),
      findsOneWidget,
    );
  });

  testWidgets('cloud restore page refreshes latest summary after invalidation',
      (tester) async {
    final syncService = _MutableRestoreSyncService(
      database: _FakeAppDatabaseService(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncLifecycleAuthStateProvider.overrideWithValue(
            const AuthState(
              mode: AuthMode.authenticated,
              userId: 'user-001',
              phone: '13800000000',
              token: 'token-001',
              memberStatus: 'trial',
              memberPlan: 'free',
              isSuperAdmin: false,
              isMember: false,
              memberLabel: '试用会员',
              syncStatus: '试用中，可使用云端保存',
              cloudSpaceLabel: '0 MB / 256 MB',
            ),
          ),
          syncServiceProvider.overrideWithValue(syncService),
        ],
        child: const MaterialApp(home: CloudRestorePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('最近一次云端保存', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.text('当前还没有可用于恢复的云端保存摘要。'), findsOneWidget);

    syncService.preparation = const CloudRestorePreparation(
      latestSummary: CloudSaveSummary(
        syncedAt: '2026-04-22T08:30:00.000Z',
        syncMode: 'full',
        metadataStage: 'metadata_snapshot_persisted',
        acceptedTickets: 1,
        totalTickets: 1,
        acceptedTags: 0,
        totalTags: 0,
        acceptedCollections: 0,
        totalCollections: 0,
        uploadedImages: 1,
        failedImages: 0,
        warningCount: 0,
        message: '最近一次云端保存已完成',
      ),
      hasPendingLocalChanges: false,
      pendingImageUploads: 0,
    );

    final container = ProviderScope.containerOf(
        tester.element(find.byType(CloudRestorePage)));
    container.invalidate(cloudRestorePreparationProvider);
    await tester.pumpAndSettle();

    expect(find.text('票据同步', skipOffstage: false), findsOneWidget);
    expect(find.text('1/1', skipOffstage: false), findsOneWidget);
    expect(find.text('图片已随本次云端保存处理', skipOffstage: false), findsOneWidget);
  });

  testWidgets(
      'cloud restore page does not retain previous user summary after account switch',
      (tester) async {
    final authController = _SwitchableAuthController(
      const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '3.5 MB / 256 MB',
      ),
    );
    final syncService = _UserScopedRestoreSyncService(
      database: _FakeAppDatabaseService(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => authController),
          syncServiceProvider.overrideWithValue(syncService),
        ],
        child: const MaterialApp(home: CloudRestorePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('最近一次云端保存', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.text('票据同步', skipOffstage: false), findsOneWidget);
    expect(find.text('1/1', skipOffstage: false), findsOneWidget);
    expect(find.text('图片已随本次云端保存处理', skipOffstage: false), findsOneWidget);

    authController.setAuthState(
      const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-002',
        phone: '13900000000',
        token: 'token-002',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '0 MB / 256 MB',
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
        find.text('当前还没有可用于恢复的云端保存摘要。', skipOffstage: false), findsOneWidget);
    expect(find.text('票据同步', skipOffstage: false), findsNothing);
    expect(find.text('1/1', skipOffstage: false), findsNothing);
  });

  testWidgets('profile page shows original cloud save error message', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthState(
                mode: AuthMode.authenticated,
                userId: 'user-001',
                phone: '13800000000',
                token: 'token-001',
                memberStatus: 'trial',
                memberPlan: 'free',
                isSuperAdmin: false,
                isMember: false,
                memberLabel: '试用会员',
                syncStatus: '试用中，可使用云端保存',
                cloudSpaceLabel: '0 MB / 0 MB',
              ),
            ),
          ),
          syncServiceProvider.overrideWithValue(
            _FailingSyncService(
              error: const AuthException('保存到云端失败：ticket_images 创建被拒绝'),
            ),
          ),
          cloudSaveProgressHintProvider.overrideWith(
            (ref) async => '当前还有本地内容未保存到云端。',
          ),
          latestCloudSaveAtProvider.overrideWith(
            (ref) async => null,
          ),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('保存到云端', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存到云端'));
    await tester.pump();
    await tester.pump();

    expect(find.text('保存到云端失败：ticket_images 创建被拒绝'), findsOneWidget);
  });

  testWidgets('profile page refreshes cloud summary and space after save', (
    tester,
  ) async {
    final database = _MutableFakeAppDatabaseService();
    final authController = _MutableAuthController(
      initialState: const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '0 MB / 256 MB',
      ),
      refreshedState: const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '3 MB / 256 MB',
      ),
    );
    final syncService = _SuccessfulSyncService(databaseInstance: database);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authControllerProvider.overrideWith(() => authController),
          syncServiceProvider.overrideWithValue(syncService),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 MB / 256 MB'), findsOneWidget);
    expect(find.text('当前还有本地内容未保存到云端。'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('保存到云端', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存到云端'));
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, 600),
    );
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ProfilePage)),
    );
    final latestSummary =
        await container.read(latestCloudSaveSummaryProvider.future);
    final restorePreparation =
        await container.read(cloudRestorePreparationProvider.future);

    expect(find.text('3 MB / 256 MB'), findsOneWidget);
    expect(find.text('当前已是最新云端保存状态'), findsOneWidget);
    expect(latestSummary?.acceptedTickets, 1);
    expect(latestSummary?.uploadedImages, 1);
    expect(restorePreparation?.latestSummary?.acceptedTickets, 1);
    expect(restorePreparation?.pendingImageUploads, 0);
    expect(restorePreparation?.hasPendingLocalChanges, isFalse);
    expect(
      find.textContaining('票据 1/1，标签 0/0，合集 0/0', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('已更新云端内容：票据 1/1、标签 0/0、合集 0/0；图片已处理 1 张'),
      findsOneWidget,
    );
  });

  testWidgets('profile page refreshes cloud space after membership refresh', (
    tester,
  ) async {
    final authController = _MutableAuthController(
      initialState: const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '0 MB / 256 MB',
      ),
      refreshedState: const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '3.5 MB / 256 MB',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(() => authController),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 MB / 256 MB'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('刷新会员状态', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('刷新会员状态'));
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, 600),
    );
    await tester.pumpAndSettle();

    expect(find.text('3.5 MB / 256 MB'), findsOneWidget);
    expect(find.text('会员状态已刷新'), findsOneWidget);
  });

  testWidgets('profile save flows through to cloud restore page summary', (
    tester,
  ) async {
    final database = _MutableFakeAppDatabaseService();
    final authController = _MutableAuthController(
      initialState: const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '0 MB / 256 MB',
      ),
      refreshedState: const AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可使用云端保存',
        cloudSpaceLabel: '3 MB / 256 MB',
      ),
    );
    final syncService = _SuccessfulSyncService(databaseInstance: database);
    final router = GoRouter(
      initialLocation: ProfilePage.routePath,
      routes: <RouteBase>[
        GoRoute(
          path: ProfilePage.routePath,
          builder: (context, state) => const ProfilePage(),
        ),
        GoRoute(
          path: CloudRestorePage.routePath,
          builder: (context, state) => const CloudRestorePage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authControllerProvider.overrideWith(() => authController),
          syncServiceProvider.overrideWithValue(syncService),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('保存到云端', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存到云端'));
    await tester.pump();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.cloud_download_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('从云端恢复', skipOffstage: false), findsWidgets);

    await tester.dragUntilVisible(
      find.text('最近一次云端保存', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.text('票据同步', skipOffstage: false), findsOneWidget);
    expect(find.text('1/1', skipOffstage: false), findsOneWidget);
    expect(find.text('图片已随本次云端保存处理', skipOffstage: false), findsOneWidget);
  });

  testWidgets('failed profile save does not update cloud restore summary', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: ProfilePage.routePath,
      routes: <RouteBase>[
        GoRoute(
          path: ProfilePage.routePath,
          builder: (context, state) => const ProfilePage(),
        ),
        GoRoute(
          path: CloudRestorePage.routePath,
          builder: (context, state) => const CloudRestorePage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthState(
                mode: AuthMode.authenticated,
                userId: 'user-001',
                phone: '13800000000',
                token: 'token-001',
                memberStatus: 'trial',
                memberPlan: 'free',
                isSuperAdmin: false,
                isMember: false,
                memberLabel: '试用会员',
                syncStatus: '试用中，可使用云端保存',
                cloudSpaceLabel: '0 MB / 256 MB',
              ),
            ),
          ),
          syncServiceProvider.overrideWithValue(
            _FailingSyncService(
              error: const AuthException('保存到云端失败：ticket_images 创建被拒绝'),
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('保存到云端', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存到云端'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('保存到云端失败：ticket_images 创建被拒绝'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.cloud_download_outlined).first);
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('最近一次云端保存', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.text('当前还没有可用于恢复的云端保存摘要。'), findsOneWidget);
    expect(find.text('票据同步', skipOffstage: false), findsNothing);
  });

  testWidgets(
      'profile and restore stay consistent when metadata save fails after partial sync',
      (
    tester,
  ) async {
    final database = _MutableFakeAppDatabaseService()
      ..hasPendingChanges = false;
    final syncService = _PartialFailureSyncService(databaseInstance: database);
    final router = GoRouter(
      initialLocation: ProfilePage.routePath,
      routes: <RouteBase>[
        GoRoute(
          path: ProfilePage.routePath,
          builder: (context, state) => const ProfilePage(),
        ),
        GoRoute(
          path: CloudRestorePage.routePath,
          builder: (context, state) => const CloudRestorePage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(
              const AuthState(
                mode: AuthMode.authenticated,
                userId: 'user-001',
                phone: '13800000000',
                token: 'token-001',
                memberStatus: 'trial',
                memberPlan: 'free',
                isSuperAdmin: false,
                isMember: false,
                memberLabel: '试用会员',
                syncStatus: '试用中，可使用云端保存',
                cloudSpaceLabel: '3.5 MB / 256 MB',
              ),
            ),
          ),
          syncServiceProvider.overrideWithValue(syncService),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('保存到云端', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存到云端'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
        find.text('保存到云端失败：metadata snapshot persisted but final sync failed'),
        findsOneWidget);
    expect(
      find.text('当前还有本地内容未保存到云端。', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.cloud_download_outlined).first);
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('最近一次云端保存', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.text('票据同步', skipOffstage: false), findsOneWidget);
    expect(find.text('1/1', skipOffstage: false), findsOneWidget);
    expect(find.text('图片已随本次云端保存处理', skipOffstage: false), findsOneWidget);
  });

  testWidgets('ticket detail saves draft and returns to previous page', (
    tester,
  ) async {
    final database = _FakeAppDatabaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          ticketDetailProvider('ticket-save').overrideWith(
            (ref) async => const TicketDetailRecord(
              id: 'ticket-save',
              title: '待保存票据',
              type: '待整理',
              ticketDate: null,
              expireDate: null,
              summary: '',
              ocrRawText: '原始文本',
              ocrEditedText: '编辑文本',
              remark: '备注',
              isPrivate: false,
              tagNames: <String>[],
              collectionName: null,
              imageOriginalPath: null,
              imageOriginalRemoteDownloadUrl: null,
              imageOriginalUploadedAt: null,
              updatedAt: '2026-04-21T10:00:00.000',
            ),
          ),
          homePageDataProvider.overrideWith(
            (ref) async => const HomePageData(
              tags: <AppTag>[],
              collections: <TicketCollection>[],
              tickets: <TicketCardRecord>[],
            ),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TicketDetailPage(
                          ticketId: 'ticket-save',
                        ),
                      ),
                    );
                  },
                  child: const Text('open detail'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open detail'));
    await tester.pumpAndSettle();

    expect(find.text('保存草稿'), findsOneWidget);
    await tester.tap(find.text('保存草稿'));
    await tester.pumpAndSettle();

    expect(database.savedTicketId, 'ticket-save');
    expect(find.text('open detail'), findsOneWidget);
    expect(find.text('保存草稿'), findsNothing);
  });

  testWidgets('ticket detail places OCR action above preprocess section', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ticketDetailProvider('ticket-ocr-action').overrideWith(
            (ref) async => const TicketDetailRecord(
              id: 'ticket-ocr-action',
              title: 'OCR 票据',
              type: '待整理',
              ticketDate: null,
              expireDate: null,
              summary: '',
              ocrRawText: '等待本地 OCR 识别',
              ocrEditedText: '',
              remark: '',
              isPrivate: false,
              tagNames: <String>[],
              collectionName: null,
              imageOriginalPath: null,
              imageOriginalRemoteDownloadUrl: null,
              imageOriginalUploadedAt: null,
              updatedAt: '2026-04-21T10:00:00.000',
            ),
          ),
        ],
        child: const MaterialApp(
          home: TicketDetailPage(ticketId: 'ticket-ocr-action'),
        ),
      ),
    );
    await tester.pump();

    final ocrAction = tester.getTopLeft(find.text('OCR 识别'));
    final preprocess = tester.getTopLeft(find.text('图像预处理'));

    expect(ocrAction.dy, lessThan(preprocess.dy));
    expect(find.text('开始识别'), findsOneWidget);
    expect(find.text('重试'), findsNothing);
    expect(find.text('云端 OCR'), findsNothing);
  });

  testWidgets('ticket detail shows retry dialog after OCR exists', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ticketDetailProvider('ticket-ocr-retry').overrideWith(
            (ref) async => const TicketDetailRecord(
              id: 'ticket-ocr-retry',
              title: '已识别票据',
              type: '待整理',
              ticketDate: null,
              expireDate: null,
              summary: '',
              ocrRawText: '这里已经有一段 OCR 文本',
              ocrEditedText: '',
              remark: '',
              isPrivate: false,
              tagNames: <String>[],
              collectionName: null,
              imageOriginalPath: '/invalid/path/to/image.png',
              imageOriginalRemoteDownloadUrl: null,
              imageOriginalUploadedAt: null,
              updatedAt: '2026-04-22T10:00:00.000',
            ),
          ),
        ],
        child: const MaterialApp(
          home: TicketDetailPage(ticketId: 'ticket-ocr-retry'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('重试'), findsOneWidget);
    expect(find.text('开始识别'), findsNothing);
    expect(find.text('云端 OCR'), findsNothing);

    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();

    expect(find.text('选择识别方式'), findsOneWidget);
    expect(find.text('继续本地 OCR'), findsOneWidget);
    expect(find.text('云端 OCR'), findsOneWidget);
  });

  testWidgets('membership page disables order query for guest', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MembershipPageContent(authState: AuthState.guest()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('订单状态查询', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.text('订单状态查询'), findsOneWidget);
    expect(find.text('请先登录，再使用订单状态查询。'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, '查询订单状态'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('membership page shows refresh action after paid order lookup', (
    tester,
  ) async {
    final paymentClient = _FakePaymentApiClient(
      result: const PaymentOrderStatusResult(
        orderId: 'order-001',
        externalOrderId: 'tm_123',
        productId: 'member_lifetime',
        status: 'paid',
        channel: 'mock',
        amount: 199,
        paidAt: '2026-04-21T10:00:00Z',
        canRefreshMembership: true,
        pollAfterSeconds: 3,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MembershipPageContent(
          paymentApiClient: paymentClient,
          authState: const AuthState(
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
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('订单状态查询', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, '外部订单号（可选）'),
      'tm_123',
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, '查询订单状态'));
    await tester.pump();
    await tester.pump();

    expect(paymentClient.lastExternalOrderId, 'tm_123');
    expect(find.text('订单已进入 paid 状态，可继续刷新会员状态。'), findsOneWidget);
    expect(find.text('订单已支付，刷新会员状态'), findsOneWidget);
    expect(find.text('member_lifetime'), findsOneWidget);
  });

  testWidgets('membership page keeps query disabled without identifier', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MembershipPageContent(
          authState: AuthState(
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
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('订单状态查询', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.text('请输入 orderId 或 externalOrderId 后再查询。'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, '查询订单状态'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('membership page shows query error message on lookup failure', (
    tester,
  ) async {
    final paymentClient = _FakePaymentApiClient(
      error: const AuthException('订单不存在或当前账号无权查看'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MembershipPageContent(
          paymentApiClient: paymentClient,
          authState: const AuthState(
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
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('订单状态查询', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, '订单 ID（可选）'),
      'order-missing',
    );
    await tester.pump();

    await tester.tap(find.widgetWithText(ElevatedButton, '查询订单状态'));
    await tester.pump();
    await tester.pump();

    expect(paymentClient.lastOrderId, 'order-missing');
    expect(find.text('订单不存在或当前账号无权查看'), findsOneWidget);
    expect(find.text('订单已支付，刷新会员状态'), findsNothing);
  });

  testWidgets(
      'membership page does not report success when trial renewal fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _ConfigurableAuthController(
              const AuthState(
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
              ),
              onRenewTrialMembership: () async {
                throw const AuthException('Invalid module');
              },
            ),
          ),
        ],
        child: const MaterialApp(home: MembershipPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('试用会员', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, '开启 3 天试用'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Invalid module'), findsOneWidget);
    expect(find.text('试用会员状态已更新'), findsNothing);
  });

  testWidgets('settings page shows server-driven OCR and AI copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('设置'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('OCR 与 AI', skipOffstage: false),
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('服务端环境变量决定'), findsOneWidget);
    expect(find.textContaining('后端环境变量切换'), findsOneWidget);
    expect(find.text('联调配置'), findsNothing);
    expect(find.text('PocketBase'), findsNothing);
    expect(find.textContaining('服务地址'), findsNothing);
  });

  testWidgets('profile login blocks verify after failed sms send',
      (tester) async {
    var verifyCallCount = 0;
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _ConfigurableAuthController(
              const AuthState.guest(),
              onSendSmsCode: ({required phone}) async {
                throw const AuthException('短信服务暂不可用');
              },
              onVerifySmsCode: ({
                required phone,
                required code,
                String? bizId,
              }) async {
                verifyCallCount += 1;
              },
            ),
          ),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    final loginButton = find.text('短信验证码登录', skipOffstage: false);
    await tester.dragUntilVisible(
      loginButton,
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, '手机号'), '13800000000');
    await tester.tap(find.widgetWithText(TextButton, '发送验证码'));
    await tester.pump();
    await tester.pump();

    expect(find.text('短信服务暂不可用'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '验证码'), '1234');
    await tester.tap(find.widgetWithText(FilledButton, '登录'));
    await tester.pump();
    await tester.pump();

    expect(verifyCallCount, 0);
    expect(find.text('登录成功，已切换为云端账号'), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('profile login invalidates previous bizId after phone change',
      (tester) async {
    var verifyCallCount = 0;
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(
            () => _ConfigurableAuthController(
              const AuthState.guest(),
              onSendSmsCode: ({required phone}) async => const SmsSendResult(
                success: true,
                bizId: 'biz-001',
                expireSeconds: 300,
              ),
              onVerifySmsCode: ({
                required phone,
                required code,
                String? bizId,
              }) async {
                verifyCallCount += 1;
              },
            ),
          ),
        ],
        child: const MaterialApp(home: ProfilePage()),
      ),
    );
    await tester.pumpAndSettle();

    final loginButton = find.text('短信验证码登录', skipOffstage: false);
    await tester.dragUntilVisible(
      loginButton,
      find.byType(Scrollable).first,
      const Offset(0, -200),
    );
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, '手机号'),
      '13800000000',
    );
    await tester.tap(find.widgetWithText(TextButton, '发送验证码'));
    await tester.pump();
    await tester.pump();

    await tester.enterText(
      find.widgetWithText(TextField, '手机号'),
      '13900000000',
    );
    await tester.enterText(find.widgetWithText(TextField, '验证码'), '1234');
    await tester.tap(find.widgetWithText(FilledButton, '登录'));
    await tester.pump();
    await tester.pump();

    expect(verifyCallCount, 0);
    expect(find.text('登录成功，已切换为云端账号'), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}

class _FakePaymentApiClient extends PaymentApiClient {
  _FakePaymentApiClient({this.result, this.error});

  final PaymentOrderStatusResult? result;
  final AuthException? error;
  String? lastOrderId;
  String? lastExternalOrderId;

  @override
  Future<PaymentOrderStatusResult> getOrderStatus({
    required AuthState current,
    String? orderId,
    String? externalOrderId,
  }) async {
    lastOrderId = orderId;
    lastExternalOrderId = externalOrderId;
    if (error != null) {
      throw error!;
    }
    return result!;
  }
}

class _FakeSyncApiClient extends SyncApiClient {
  _FakeSyncApiClient({required this.snapshot});

  final SyncMetadataSnapshot snapshot;

  @override
  Future<SyncMetadataSnapshot> fetchLatestMetadataSnapshot({
    required AuthState current,
  }) async {
    return snapshot;
  }

  @override
  Future<Uint8List> downloadTicketImage({
    required AuthState current,
    required String downloadUrl,
  }) async {
    return Uint8List.fromList(<int>[1, 2, 3]);
  }
}

class _FakeSyncFileAccess extends SyncFileAccess {
  @override
  String basename(String path) => 'restored.bin';

  @override
  Future<bool> exists(String path) async => true;

  @override
  Future<Uint8List> readAsBytes(String path) async =>
      Uint8List.fromList(<int>[1, 2, 3]);

  @override
  Future<String> restoreCacheDirectoryPath() async =>
      '/tmp/cloud_restore_cache';

  @override
  Future<void> writeAsBytes(String path, Uint8List bytes) async {}
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

class _MutableAuthController extends AuthController {
  _MutableAuthController({
    required this.initialState,
    required this.refreshedState,
  }) : _currentState = initialState;

  final AuthState initialState;
  final AuthState refreshedState;
  AuthState _currentState;

  @override
  Future<AuthState> build() async => _currentState;

  @override
  Future<void> refreshMembership() async {
    _currentState = refreshedState;
    state = AsyncData(_currentState);
  }
}

class _SwitchableAuthController extends AuthController {
  _SwitchableAuthController(this._currentState);

  AuthState _currentState;

  @override
  Future<AuthState> build() async => _currentState;

  void setAuthState(AuthState nextState) {
    _currentState = nextState;
    state = AsyncData(_currentState);
  }
}

typedef _SendSmsCodeHandler = Future<SmsSendResult> Function({
  required String phone,
});
typedef _VerifySmsCodeHandler = Future<void> Function({
  required String phone,
  required String code,
  String? bizId,
});
typedef _RenewTrialMembershipHandler = Future<void> Function();

class _ConfigurableAuthController extends AuthController {
  _ConfigurableAuthController(
    this._state, {
    this.onSendSmsCode,
    this.onVerifySmsCode,
    this.onRenewTrialMembership,
  });

  final AuthState _state;
  final _SendSmsCodeHandler? onSendSmsCode;
  final _VerifySmsCodeHandler? onVerifySmsCode;
  final _RenewTrialMembershipHandler? onRenewTrialMembership;

  @override
  Future<AuthState> build() async => _state;

  @override
  Future<SmsSendResult> sendSmsCode({required String phone}) async {
    final handler = onSendSmsCode;
    if (handler != null) {
      return handler(phone: phone);
    }
    return super.sendSmsCode(phone: phone);
  }

  @override
  Future<void> verifySmsCode({
    required String phone,
    required String code,
    String? bizId,
  }) async {
    final handler = onVerifySmsCode;
    if (handler != null) {
      return handler(phone: phone, code: code, bizId: bizId);
    }
    return super.verifySmsCode(phone: phone, code: code, bizId: bizId);
  }

  @override
  Future<void> renewTrialMembership() async {
    final handler = onRenewTrialMembership;
    if (handler != null) {
      return handler();
    }
    return super.renewTrialMembership();
  }
}

class _FakeAppDatabaseService implements AppDatabaseService {
  String? savedTicketId;
  final List<String> restoredTicketIds = <String>[];

  @override
  Future<String> createDraftTicket(
      {required String sourceLabel, String? userId}) {
    throw UnimplementedError();
  }

  @override
  Future<String> createDraftTicketWithImage({
    String? ticketId,
    required String sourceLabel,
    required String? imageOriginalPath,
    String? userId,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> close() async {}

  @override
  Future<List<TicketCollection>> getAllCollections({String? userId}) async {
    return const <TicketCollection>[];
  }

  @override
  Future<List<AppTag>> getAllTags({String? userId}) async {
    return const <AppTag>[];
  }

  @override
  Future<List<TicketCardRecord>> getHomeTickets({String? userId}) async {
    return const <TicketCardRecord>[];
  }

  @override
  Future<List<SyncTicketRecord>> exportSyncTickets({
    required String userId,
    String? updatedAfter,
  }) async {
    return const <SyncTicketRecord>[];
  }

  @override
  Future<List<SyncTagRecord>> exportSyncTags({
    required String userId,
    String? updatedAfter,
  }) async {
    return const <SyncTagRecord>[];
  }

  @override
  Future<List<SyncCollectionRecord>> exportSyncCollections(
      {required String userId, String? updatedAfter}) async {
    return const <SyncCollectionRecord>[];
  }

  @override
  Future<String> enqueueSyncTask(
      {required String type, String? payload}) async {
    return 'fake-sync-task';
  }

  @override
  Future<List<SyncTaskRecord>> getSyncTasks({String? type}) async {
    return const <SyncTaskRecord>[];
  }

  @override
  Future<bool> hasPendingCloudSyncChanges({required String userId}) async {
    return false;
  }

  @override
  Future<List<SyncTaskRecord>> getRunnableSyncTasks({
    required DateTime beforeOrAt,
    String? type,
    int limit = 10,
  }) async {
    return const <SyncTaskRecord>[];
  }

  @override
  Future<void> markSyncTaskRunning({required String taskId}) async {}

  @override
  Future<void> markSyncTaskSucceeded(
      {required String taskId, String? payload}) async {}

  @override
  Future<void> markSyncTaskFailed({
    required String taskId,
    required String errorMessage,
    required DateTime nextRetryAt,
  }) async {}

  @override
  Future<bool> markTicketImageUploaded({
    required String ticketId,
    required String objectKey,
    required String downloadUrl,
  }) async {
    return true;
  }

  @override
  Future<bool> restoreMissingSyncTicket({
    required RestorableTicketRecord ticket,
  }) async {
    restoredTicketIds.add(ticket.id);
    return true;
  }

  @override
  Future<List<TrashTicketRecord>> getDeletedTickets({String? userId}) async {
    return const <TrashTicketRecord>[];
  }

  @override
  Future<TicketDetailRecord?> getTicketDetail(String ticketId,
      {String? userId}) {
    throw UnimplementedError();
  }

  @override
  Future<void> bindGuestDataToUser({required String userId}) async {}

  @override
  String newTicketId() => 'fake-ticket-id';

  @override
  Future<void> seedDemoDataIfEmpty() async {}

  @override
  Future<List<TicketCardRecord>> searchTickets(
      {required String query, String? userId}) async {
    return const <TicketCardRecord>[];
  }

  @override
  Future<bool> softDeleteTicket(
      {required String ticketId, String? userId}) async {
    return true;
  }

  @override
  Future<bool> restoreTicket({required String ticketId, String? userId}) async {
    return true;
  }

  @override
  Future<bool> updateTicketDraft({
    required String ticketId,
    String? userId,
    required String title,
    required String ocrEditedText,
    required String remark,
  }) async {
    savedTicketId = ticketId;
    return true;
  }

  @override
  Future<bool> updateTicketOcrRawText({
    required String ticketId,
    String? userId,
    required String ocrRawText,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<bool> updateTicketAiSummary({
    required String ticketId,
    String? userId,
    required String aiSummary,
  }) {
    throw UnimplementedError();
  }
}

class _MutableFakeAppDatabaseService extends _FakeAppDatabaseService {
  bool hasPendingChanges = true;

  void markCloudSaveCompleted() {
    hasPendingChanges = false;
  }

  @override
  Future<bool> hasPendingCloudSyncChanges({required String userId}) async {
    return hasPendingChanges;
  }
}

class _FailingSyncService extends SyncService {
  _FailingSyncService({required this.error})
      : super(
          database: _FakeAppDatabaseService(),
          apiClient: _FakeSyncApiClient(
            snapshot: const SyncMetadataSnapshot(
              syncedAt: '',
              tickets: <SyncTicketRecord>[],
              tags: <SyncTagRecord>[],
              collections: <SyncCollectionRecord>[],
              message: '',
            ),
          ),
        );

  final Object error;

  @override
  Future<SyncRunResult> pushMetadataSnapshot(
      {required AuthState current}) async {
    throw error;
  }

  @override
  Future<String?> latestSuccessfulMetadataSyncAt(
      {required String userId}) async {
    return null;
  }

  @override
  Future<int> pendingTicketImageUploadCount({required String userId}) async {
    return 0;
  }
}

class _SuccessfulSyncService extends SyncService {
  _SuccessfulSyncService({
    required _MutableFakeAppDatabaseService databaseInstance,
  })  : _database = databaseInstance,
        super(
          database: databaseInstance,
          apiClient: _FakeSyncApiClient(
            snapshot: const SyncMetadataSnapshot(
              syncedAt: '2026-04-22T08:30:00.000Z',
              tickets: <SyncTicketRecord>[],
              tags: <SyncTagRecord>[],
              collections: <SyncCollectionRecord>[],
              message: '',
            ),
          ),
        );

  final _MutableFakeAppDatabaseService _database;
  CloudSaveSummary? _summary;
  String? _latestSyncedAt;

  @override
  Future<SyncRunResult> pushMetadataSnapshot(
      {required AuthState current}) async {
    _database.markCloudSaveCompleted();
    _latestSyncedAt = '2026-04-22T08:30:00.000Z';
    _summary = CloudSaveSummary(
      syncedAt: _latestSyncedAt!,
      syncMode: 'full',
      metadataStage: 'metadata_snapshot_persisted',
      acceptedTickets: 1,
      totalTickets: 1,
      acceptedTags: 0,
      totalTags: 0,
      acceptedCollections: 0,
      totalCollections: 0,
      uploadedImages: 1,
      failedImages: 0,
      warningCount: 0,
      message: '最近一次云端保存已完成',
    );
    return SyncRunResult(
      metadata: SyncPushResult(
        success: true,
        stage: 'metadata_snapshot_persisted',
        syncedAt: _latestSyncedAt!,
        acceptedTickets: 1,
        acceptedTags: 0,
        acceptedCollections: 0,
        totalTickets: 1,
        totalTags: 0,
        totalCollections: 0,
        warnings: const <String>[],
        message: 'ok',
      ),
      ticketImages: const TicketImageSyncResult(
        totalCandidates: 1,
        uploadedCount: 1,
        failedCount: 0,
        warnings: <String>[],
      ),
    );
  }

  @override
  Future<CloudSaveSummary?> latestSuccessfulCloudSaveSummary({
    required String userId,
  }) async {
    return _summary;
  }

  @override
  Future<String?> latestSuccessfulMetadataSyncAt(
      {required String userId}) async {
    return _latestSyncedAt;
  }

  @override
  Future<int> pendingTicketImageUploadCount({required String userId}) async {
    return 0;
  }
}

class _PartialFailureSyncService extends SyncService {
  _PartialFailureSyncService({
    required _MutableFakeAppDatabaseService databaseInstance,
  })  : _database = databaseInstance,
        super(
          database: databaseInstance,
          apiClient: _FakeSyncApiClient(
            snapshot: const SyncMetadataSnapshot(
              syncedAt: '2026-04-22T08:30:00.000Z',
              tickets: <SyncTicketRecord>[],
              tags: <SyncTagRecord>[],
              collections: <SyncCollectionRecord>[],
              message: '',
            ),
          ),
        );

  final _MutableFakeAppDatabaseService _database;
  final CloudSaveSummary _latestSummary = const CloudSaveSummary(
    syncedAt: '2026-04-22T08:30:00.000Z',
    syncMode: 'full',
    metadataStage: 'metadata_snapshot_persisted',
    acceptedTickets: 1,
    totalTickets: 1,
    acceptedTags: 0,
    totalTags: 0,
    acceptedCollections: 0,
    totalCollections: 0,
    uploadedImages: 1,
    failedImages: 0,
    warningCount: 0,
    message: '最近一次云端保存已完成',
  );

  @override
  Future<SyncRunResult> pushMetadataSnapshot(
      {required AuthState current}) async {
    _database.hasPendingChanges = true;
    throw const AuthException(
      '保存到云端失败：metadata snapshot persisted but final sync failed',
    );
  }

  @override
  Future<CloudSaveSummary?> latestSuccessfulCloudSaveSummary({
    required String userId,
  }) async {
    return _latestSummary;
  }

  @override
  Future<String?> latestSuccessfulMetadataSyncAt(
      {required String userId}) async {
    return _latestSummary.syncedAt;
  }

  @override
  Future<bool> hasPendingCloudSyncChanges({required String userId}) async {
    return _database.hasPendingChanges;
  }

  @override
  Future<int> pendingTicketImageUploadCount({required String userId}) async {
    return 0;
  }
}

class _MutableRestoreSyncService extends SyncService {
  _MutableRestoreSyncService({required super.database})
      : super(
          apiClient: _FakeSyncApiClient(
            snapshot: const SyncMetadataSnapshot(
              syncedAt: '',
              tickets: <SyncTicketRecord>[],
              tags: <SyncTagRecord>[],
              collections: <SyncCollectionRecord>[],
              message: '',
            ),
          ),
        );

  CloudRestorePreparation preparation = const CloudRestorePreparation(
    latestSummary: null,
    hasPendingLocalChanges: true,
    pendingImageUploads: 0,
  );

  @override
  Future<CloudRestorePreparation> buildCloudRestorePreparation({
    required AuthState current,
  }) async {
    return preparation;
  }
}

class _UserScopedRestoreSyncService extends SyncService {
  _UserScopedRestoreSyncService({required super.database})
      : super(
          apiClient: _FakeSyncApiClient(
            snapshot: const SyncMetadataSnapshot(
              syncedAt: '',
              tickets: <SyncTicketRecord>[],
              tags: <SyncTagRecord>[],
              collections: <SyncCollectionRecord>[],
              message: '',
            ),
          ),
        );

  @override
  Future<CloudRestorePreparation> buildCloudRestorePreparation({
    required AuthState current,
  }) async {
    if (current.userId == 'user-001') {
      return const CloudRestorePreparation(
        latestSummary: CloudSaveSummary(
          syncedAt: '2026-04-22T08:30:00.000Z',
          syncMode: 'full',
          metadataStage: 'metadata_snapshot_persisted',
          acceptedTickets: 1,
          totalTickets: 1,
          acceptedTags: 0,
          totalTags: 0,
          acceptedCollections: 0,
          totalCollections: 0,
          uploadedImages: 1,
          failedImages: 0,
          warningCount: 0,
          message: '最近一次云端保存已完成',
        ),
        hasPendingLocalChanges: false,
        pendingImageUploads: 0,
      );
    }

    return const CloudRestorePreparation(
      latestSummary: null,
      hasPendingLocalChanges: false,
      pendingImageUploads: 0,
    );
  }
}
