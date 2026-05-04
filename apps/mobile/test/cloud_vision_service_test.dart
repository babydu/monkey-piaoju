import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/config/app_config.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';
import 'package:ticket_manager_app/features/ocr/application/cloud_vision_service.dart';
import 'package:ticket_manager_app/core/database/database_models.dart';

void main() {
  const current = AuthState(
    mode: AuthMode.authenticated,
    userId: 'user-001',
    phone: '13800000000',
    token: 'token-001',
    memberStatus: 'active',
    memberPlan: 'lifetime',
    isSuperAdmin: false,
    isMember: true,
    memberLabel: '终身会员',
    syncStatus: '已登录，可使用会员云能力',
    cloudSpaceLabel: '0 MB / 0 MB',
  );

  const ticket = TicketDetailRecord(
    id: 'ticket-001',
    title: '上海出差电子行程单',
    type: '机票',
    ticketDate: null,
    expireDate: null,
    summary: '',
    ocrRawText: '原始 OCR 文本',
    ocrEditedText: '修正后的 OCR 文本',
    remark: '用于报销',
    isPrivate: false,
    tagNames: <String>[],
    collectionName: null,
    imageOriginalPath: '/tmp/a.png',
    imageOriginalRemoteDownloadUrl: null,
    imageOriginalUploadedAt: null,
    updatedAt: '2026-04-22T10:00:00Z',
  );

  test('runCloudOcr sends base64 payload and parses result', () async {
    late RequestOptions capturedOptions;
    final service = CloudVisionService(
      apiClient: CloudVisionApiClient(
        dio: _buildDio((options) {
          capturedOptions = options;
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'success': true,
              'provider': 'mock-ocr',
              'text': '云端识别结果',
              'message': '云端 OCR 已完成',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }),
      ),
      fileAccess: const _FakeCloudVisionFileAccess(
        existsResult: true,
        bytes: <int>[1, 2, 3],
      ),
    );

    final result = await service.runCloudOcr(current: current, ticket: ticket);

    expect(capturedOptions.path, '/api/custom/ocr');
    expect(
      (capturedOptions.data as Map<String, dynamic>)['imageBase64'],
      base64Encode(<int>[1, 2, 3]),
    );
    expect((capturedOptions.data as Map<String, dynamic>)['fileName'], 'a.png');
    expect(result.text, '云端识别结果');
    expect(result.provider, 'mock-ocr');
  });

  test('generateAiSummary sends OCR text and parses summary', () async {
    late RequestOptions capturedOptions;
    final service = CloudVisionService(
      apiClient: CloudVisionApiClient(
        dio: _buildDio((options) {
          capturedOptions = options;
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'success': true,
              'provider': 'mock-ai',
              'summary': '提取出航班号、金额和报销关键信息。',
              'message': 'AI 整理已完成',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }),
      ),
    );

    final result = await service.generateAiSummary(
      current: current,
      ticket: ticket,
    );

    expect(capturedOptions.path, '/api/custom/ai/summarize');
    expect(
      (capturedOptions.data as Map<String, dynamic>)['ocrText'],
      '修正后的 OCR 文本',
    );
    expect(result.summary, '提取出航班号、金额和报销关键信息。');
    expect(result.provider, 'mock-ai');
  });

  test('runCloudOcr uses custom target url and headers', () async {
    late RequestOptions capturedOptions;
    final service = CloudVisionService(
      apiClient: CloudVisionApiClient(
        dio: _buildDio((options) {
          capturedOptions = options;
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'success': true,
              'provider': 'custom-ocr',
              'text': '来自自定义接口的识别结果',
              'message': 'ok',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }),
      ),
      fileAccess: const _FakeCloudVisionFileAccess(
        existsResult: true,
        bytes: <int>[4, 5, 6],
      ),
    );

    final result = await service.runCloudOcr(
      current: current,
      ticket: ticket,
      target: const CloudApiTarget.custom(
        url: 'https://ocr.example.com/run',
        headers: <String, String>{'x-api-key': 'demo-key'},
      ),
    );

    expect(capturedOptions.path, 'https://ocr.example.com/run');
    expect(capturedOptions.headers['x-api-key'], 'demo-key');
    expect(capturedOptions.headers.containsKey('Authorization'), isFalse);
    expect(result.provider, 'custom-ocr');
  });

  test('generateAiSummary rejects empty OCR text', () async {
    final service = CloudVisionService(
      apiClient: CloudVisionApiClient(
        dio: _buildDio((_) {
          throw StateError('should not send request');
        }),
      ),
    );

    const emptyTextTicket = TicketDetailRecord(
      id: 'ticket-002',
      title: '空白票据',
      type: '待整理',
      ticketDate: null,
      expireDate: null,
      summary: '',
      ocrRawText: '',
      ocrEditedText: '',
      remark: '',
      isPrivate: false,
      tagNames: <String>[],
      collectionName: null,
      imageOriginalPath: null,
      imageOriginalRemoteDownloadUrl: null,
      imageOriginalUploadedAt: null,
      updatedAt: '2026-04-22T10:00:00Z',
    );

    await expectLater(
      () =>
          service.generateAiSummary(current: current, ticket: emptyTextTicket),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          contains('请先完成 OCR 识别'),
        ),
      ),
    );
  });

  test('runCloudOcr rejects placeholder pocketbase base url', () async {
    final service = CloudVisionService(
      apiClient: CloudVisionApiClient(
        dio: Dio(
          BaseOptions(
            baseUrl: AppConfig.pocketBaseUrl,
          ),
        ),
      ),
      fileAccess: const _FakeCloudVisionFileAccess(
        existsResult: true,
        bytes: <int>[1, 2, 3],
      ),
    );

    await expectLater(
      () => service.runCloudOcr(current: current, ticket: ticket),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          AppConfig.pocketBaseUnavailableMessage,
        ),
      ),
    );
  });
}

class _FakeCloudVisionFileAccess extends CloudVisionFileAccess {
  const _FakeCloudVisionFileAccess({
    required this.existsResult,
    required this.bytes,
  });

  final bool existsResult;
  final List<int> bytes;

  @override
  String basename(String path) => path.split('/').last;

  @override
  Future<bool> exists(String path) async => existsResult;

  @override
  Future<Uint8List> readAsBytes(String path) async => Uint8List.fromList(bytes);
}

Dio _buildDio(FutureOr<ResponseBody> Function(RequestOptions options) handler) {
  final adapter = _FakeHttpClientAdapter(handler);
  final dio = Dio(
    BaseOptions(baseUrl: 'https://pb.example.com'),
  );
  dio.httpClientAdapter = adapter;
  return dio;
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }
}
