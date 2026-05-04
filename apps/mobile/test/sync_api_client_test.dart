import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/config/app_config.dart';
import 'package:ticket_manager_app/core/database/database_models.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';
import 'package:ticket_manager_app/features/sync/application/sync_api_client.dart';

void main() {
  test('pushMetadataSnapshot rejects placeholder pocketbase base url',
      () async {
    final client = SyncApiClient(
      dio: Dio(
        BaseOptions(
          baseUrl: AppConfig.pocketBaseUrl,
        ),
      ),
    );

    await expectLater(
      () => client.pushMetadataSnapshot(
        current: const AuthState(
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
        tickets: const <SyncTicketRecord>[],
        tags: const <SyncTagRecord>[],
        collections: const <SyncCollectionRecord>[],
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          AppConfig.pocketBaseUnavailableMessage,
        ),
      ),
    );
  });

  test('pushMetadataSnapshot posts metadata payload and parses response',
      () async {
    late RequestOptions capturedOptions;
    final client = SyncApiClient(
      dio: _buildDio((options) {
        capturedOptions = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'success': true,
            'stage': 'metadata_snapshot_persisted',
            'syncedAt': '2026-04-21T12:00:00Z',
            'acceptedTickets': 2,
            'acceptedTags': 1,
            'acceptedCollections': 1,
            'totalTickets': 2,
            'totalTags': 1,
            'totalCollections': 1,
            'warnings': ['some tickets were skipped because id is missing'],
            'message': 'metadata snapshot persisted to PocketBase',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }),
    );

    final result = await client.pushMetadataSnapshot(
      current: const AuthState(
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
      tickets: const [
        SyncTicketRecord(
          id: 'ticket-001',
          userId: 'user-001',
          title: '上海出差电子行程单',
          type: '机票',
          ticketDate: '2026-04-18',
          expireDate: null,
          ocrRawText: 'ocr',
          ocrEditedText: 'ocr edited',
          aiSummary: 'summary',
          remark: 'remark',
          tagIds: ['tag-001'],
          collectionId: 'collection-001',
          isPrivate: false,
          isDeleted: false,
          deletedAt: null,
          createdAt: '2026-04-20T10:00:00Z',
          updatedAt: '2026-04-21T10:00:00Z',
          imageOriginalPath: '/tmp/a.png',
          imageOriginalRemoteObjectKey: null,
          imageOriginalRemoteDownloadUrl: null,
          imageOriginalUploadedAt: null,
          imageOriginalByteSize: 3,
          imageCorrectedPath: null,
        ),
      ],
      tags: const [
        SyncTagRecord(
          id: 'tag-001',
          userId: 'user-001',
          name: '差旅',
          color: '#0D9488',
          createdAt: '2026-04-20T10:00:00Z',
        ),
      ],
      collections: const [
        SyncCollectionRecord(
          id: 'collection-001',
          userId: 'user-001',
          name: '差旅',
          coverImage: null,
          createdAt: '2026-04-20T10:00:00Z',
        ),
      ],
    );

    expect(capturedOptions.path, '/api/custom/sync/metadata/push');
    expect((capturedOptions.data as Map<String, dynamic>)['syncMode'], 'full');
    expect(
        (capturedOptions.data as Map<String, dynamic>)['baseSyncedAt'], isNull);
    expect((capturedOptions.data as Map<String, dynamic>)['tickets'],
        hasLength(1));
    expect(result.acceptedTickets, 2);
    expect(result.warnings, hasLength(1));
  });

  test('pushMetadataSnapshot posts incremental metadata payload when requested',
      () async {
    late RequestOptions capturedOptions;
    final client = SyncApiClient(
      dio: _buildDio((options) {
        capturedOptions = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'success': true,
            'stage': 'metadata_delta_persisted',
            'syncedAt': '2026-04-21T13:00:00Z',
            'acceptedTickets': 1,
            'acceptedTags': 0,
            'acceptedCollections': 0,
            'totalTickets': 1,
            'totalTags': 0,
            'totalCollections': 0,
            'warnings': <String>[],
            'message': 'metadata delta persisted to PocketBase',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }),
    );

    await client.pushMetadataSnapshot(
      current: const AuthState(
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
      tickets: const [
        SyncTicketRecord(
          id: 'ticket-001',
          userId: 'user-001',
          title: '上海出差电子行程单',
          type: '机票',
          ticketDate: '2026-04-18',
          expireDate: null,
          ocrRawText: 'ocr',
          ocrEditedText: 'ocr edited',
          aiSummary: 'summary',
          remark: 'remark',
          tagIds: ['tag-001'],
          collectionId: 'collection-001',
          isPrivate: false,
          isDeleted: false,
          deletedAt: null,
          createdAt: '2026-04-20T10:00:00Z',
          updatedAt: '2026-04-21T10:00:00Z',
          imageOriginalPath: '/tmp/a.png',
          imageOriginalRemoteObjectKey: null,
          imageOriginalRemoteDownloadUrl: null,
          imageOriginalUploadedAt: null,
          imageOriginalByteSize: 3,
          imageCorrectedPath: null,
        ),
      ],
      tags: const <SyncTagRecord>[],
      collections: const <SyncCollectionRecord>[],
      syncMode: 'incremental',
      baseSyncedAt: '2026-04-21T12:00:00Z',
    );

    expect((capturedOptions.data as Map<String, dynamic>)['syncMode'],
        'incremental');
    expect(
      (capturedOptions.data as Map<String, dynamic>)['baseSyncedAt'],
      '2026-04-21T12:00:00Z',
    );
  });

  test('fetchLatestMetadataSnapshot parses aggregated cloud metadata snapshot',
      () async {
    late RequestOptions capturedOptions;
    final client = SyncApiClient(
      dio: _buildDio((options) {
        capturedOptions = options;
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'success': true,
            'syncedAt': '2026-04-22T08:30:00Z',
            'ticketCount': 1,
            'tagCount': 1,
            'collectionCount': 1,
            'tickets': [
              {
                'id': 'ticket-001',
                'userId': 'user-001',
                'title': '上海出差电子行程单',
                'type': '机票',
                'ticketDate': '2026-04-18',
                'expireDate': null,
                'ocrRawText': 'ocr',
                'ocrEditedText': 'ocr edited',
                'aiSummary': 'summary',
                'remark': 'remark',
                'tagIds': ['tag-001'],
                'collectionId': 'collection-001',
                'isPrivate': false,
                'isDeleted': false,
                'deletedAt': null,
                'createdAt': '2026-04-20T10:00:00Z',
                'updatedAt': '2026-04-21T10:00:00Z',
                'imageOriginalPath': null,
                'imageOriginalRemoteObjectKey': 'img-001',
                'imageOriginalRemoteDownloadUrl':
                    '/api/files/ticket_images/img-001/a.png',
                'imageOriginalUploadedAt': '2026-04-21T10:00:00Z',
                'imageCorrectedPath': null,
              },
            ],
            'tags': [
              {
                'id': 'tag-001',
                'userId': 'user-001',
                'name': '差旅',
                'color': '#0D9488',
                'createdAt': '2026-04-20T10:00:00Z',
              },
            ],
            'collections': [
              {
                'id': 'collection-001',
                'userId': 'user-001',
                'name': '差旅',
                'coverImage': null,
                'createdAt': '2026-04-20T10:00:00Z',
              },
            ],
            'message': 'latest cloud metadata snapshot prepared',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }),
    );

    final snapshot = await client.fetchLatestMetadataSnapshot(
      current: const AuthState(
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
    );

    expect(capturedOptions.path, '/api/custom/sync/metadata/latest');
    expect(capturedOptions.method, 'GET');
    expect(snapshot.syncedAt, '2026-04-22T08:30:00Z');
    expect(snapshot.tickets, hasLength(1));
    expect(snapshot.tags, hasLength(1));
    expect(snapshot.collections, hasLength(1));
    expect(
      snapshot.tickets.single.imageOriginalRemoteDownloadUrl,
      '/api/files/ticket_images/img-001/a.png',
    );
  });

  test('fetchLatestMetadataSnapshot requires auth token', () async {
    final client = SyncApiClient(dio: _buildDio((_) {
      throw StateError('should not request without token');
    }));

    await expectLater(
      () => client.fetchLatestMetadataSnapshot(
        current: const AuthState(
          mode: AuthMode.authenticated,
          userId: 'user-001',
          phone: '13800000000',
          token: null,
          memberStatus: 'trial',
          memberPlan: 'free',
          isSuperAdmin: false,
          isMember: false,
          memberLabel: '试用会员',
          syncStatus: '试用中，可使用云端保存',
          cloudSpaceLabel: '0 MB / 0 MB',
        ),
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          '当前账号缺少登录态，无法保存到云端',
        ),
      ),
    );
  });

  test(
      'uploadTicketImage creates PocketBase file record when remote record is missing',
      () async {
    final captured = <RequestOptions>[];
    final client = SyncApiClient(
      dio: _buildDio((options) {
        captured.add(options);
        if (captured.length == 1) {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'items': <Map<String, dynamic>>[],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'id': 'img-001',
            'originalImage': 'a.png',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }),
    );

    final result = await client.uploadTicketImage(
      current: const AuthState(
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
      ticketId: 'ticket-001',
      filePath: '/tmp/a.png',
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
    );

    expect(captured, hasLength(2));
    expect(captured.first.path, '/api/collections/ticket_images/records');
    expect(captured.first.method, 'GET');
    expect(captured.first.queryParameters['perPage'], 1);
    expect(
      captured.first.queryParameters['filter'],
      'ticketId = "ticket-001" && user = "user-001"',
    );
    expect(
      captured.first.headers['Authorization'],
      'Bearer token-001',
    );

    expect(captured.last.path, '/api/collections/ticket_images/records');
    expect(captured.last.method, 'POST');
    expect(captured.last.data, isA<FormData>());
    final formData = captured.last.data as FormData;
    expect(
      formData.fields.any(
        (entry) => entry.key == 'ticketId' && entry.value == 'ticket-001',
      ),
      isTrue,
    );
    expect(
      formData.fields.any(
        (entry) => entry.key == 'user' && entry.value == 'user-001',
      ),
      isTrue,
    );
    expect(formData.files, hasLength(1));
    expect(formData.files.single.key, 'originalImage');
    expect(result.success, isTrue);
    expect(result.objectKey, 'img-001');
    expect(result.downloadUrl, '/api/files/ticket_images/img-001/a.png');
  });

  test(
      'uploadTicketImage patches PocketBase file record when remote record exists',
      () async {
    final captured = <RequestOptions>[];
    final client = SyncApiClient(
      dio: _buildDio((options) {
        captured.add(options);
        if (captured.length == 1) {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'items': <Map<String, dynamic>>[
                <String, dynamic>{'id': 'img-001'},
              ],
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'id': 'img-001',
            'originalImage': <String>['updated.png'],
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }),
    );

    final result = await client.uploadTicketImage(
      current: const AuthState(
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
      ticketId: 'ticket-001',
      filePath: '/tmp/updated.png',
      bytes: Uint8List.fromList(<int>[4, 5, 6]),
    );

    expect(captured, hasLength(2));
    expect(
        captured.last.path, '/api/collections/ticket_images/records/img-001');
    expect(captured.last.method, 'PATCH');
    final formData = captured.last.data as FormData;
    expect(formData.fields, isEmpty);
    expect(formData.files.single.key, 'originalImage');
    expect(result.objectKey, 'img-001');
    expect(result.fileName, 'updated.png');
    expect(result.downloadUrl, '/api/files/ticket_images/img-001/updated.png');
  });

  test('downloadTicketImage downloads bytes from PocketBase file url',
      () async {
    late RequestOptions capturedOptions;
    final client = SyncApiClient(
      dio: _buildDio((options) {
        capturedOptions = options;
        return ResponseBody.fromBytes(
          <int>[1, 2, 3, 4],
          200,
          headers: {
            Headers.contentTypeHeader: ['image/png'],
          },
        );
      }),
    );

    final bytes = await client.downloadTicketImage(
      current: const AuthState(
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
      downloadUrl: '/api/files/ticket_images/img-001/a.png',
    );

    expect(capturedOptions.path, '/api/files/ticket_images/img-001/a.png');
    expect(capturedOptions.method, 'GET');
    expect(capturedOptions.headers['Authorization'], 'Bearer token-001');
    expect(bytes, Uint8List.fromList(const <int>[1, 2, 3, 4]));
  });

  test('downloadTicketImage rejects empty download url', () async {
    final client = SyncApiClient(dio: _buildDio((_) {
      throw StateError('should not request without download url');
    }));

    await expectLater(
      () => client.downloadTicketImage(
        current: const AuthState(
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
        downloadUrl: '   ',
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          '票据图片下载地址无效，无法从云端恢复',
        ),
      ),
    );
  });

  test('downloadTicketImage requires auth token', () async {
    final client = SyncApiClient(dio: _buildDio((_) {
      throw StateError('should not request without token');
    }));

    await expectLater(
      () => client.downloadTicketImage(
        current: const AuthState(
          mode: AuthMode.authenticated,
          userId: 'user-001',
          phone: '13800000000',
          token: null,
          memberStatus: 'trial',
          memberPlan: 'free',
          isSuperAdmin: false,
          isMember: false,
          memberLabel: '试用会员',
          syncStatus: '试用中，可使用云端保存',
          cloudSpaceLabel: '0 MB / 0 MB',
        ),
        downloadUrl: '/api/files/ticket_images/img-001/a.png',
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          '当前账号缺少登录态，无法保存到云端',
        ),
      ),
    );
  });

  test('pushMetadataSnapshot requires auth token', () async {
    final client = SyncApiClient(dio: _buildDio((_) {
      throw StateError('should not request without token');
    }));

    expect(
      () => client.pushMetadataSnapshot(
        current: const AuthState(
          mode: AuthMode.authenticated,
          userId: 'user-001',
          phone: '13800000000',
          token: null,
          memberStatus: 'trial',
          memberPlan: 'free',
          isSuperAdmin: false,
          isMember: false,
          memberLabel: '试用会员',
          syncStatus: '试用中，可使用云端保存',
          cloudSpaceLabel: '0 MB / 0 MB',
        ),
        tickets: const <SyncTicketRecord>[],
        tags: const <SyncTagRecord>[],
        collections: const <SyncCollectionRecord>[],
      ),
      throwsA(isA<AuthException>()),
    );
  });
}

Dio _buildDio(_ResponseHandler handler) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://example.com',
      connectTimeout: const Duration(seconds: 1),
      receiveTimeout: const Duration(seconds: 1),
    ),
  );
  dio.httpClientAdapter = _FakeHttpClientAdapter(handler);
  return dio;
}

typedef _ResponseHandler = FutureOr<ResponseBody> Function(
    RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final _ResponseHandler _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
