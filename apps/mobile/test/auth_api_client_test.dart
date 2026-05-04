import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/config/app_config.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';

void main() {
  test('sendSmsCode rejects default placeholder base url', () async {
    final client = AuthApiClient(
      dio: Dio(
        BaseOptions(
          baseUrl: AppConfig.pocketBaseUrl,
        ),
      ),
    );

    await expectLater(
      () => client.sendSmsCode(phone: '13800000000'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          '当前版本暂未连接云端登录服务，请稍后再试',
        ),
      ),
    );
  });

  test('sendSmsCode rejects unsuccessful payloads', () async {
    final client = AuthApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'success': false,
            'message': '短信服务暂不可用',
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    await expectLater(
      () => client.sendSmsCode(phone: '13800000000'),
      throwsA(
        isA<AuthException>()
            .having((error) => error.message, 'message', '短信服务暂不可用'),
      ),
    );
  });

  test('verifySmsCode rejects guest-like payloads', () async {
    final client = AuthApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'message': 'ok'}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    await expectLater(
      () => client.verifySmsCode(
        phone: '13800000000',
        code: '1234',
        bizId: 'biz-001',
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          '登录结果无效，请重新获取验证码后再试',
        ),
      ),
    );
  });

  test(
      'renewTrialMembership synthesizes trial window when payload omits trialEndsAt',
      () async {
    final client = AuthApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'token': 'trial-token',
            'record': <String, dynamic>{
              'id': 'user-001',
              'phone': '13800000000',
              'memberStatus': 'trial',
              'memberPlan': 'free',
            },
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    final session = await client.renewTrialMembership(
      current: const AuthState(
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
    );

    expect(session.hasActiveTrial, isTrue);
    expect(session.hasMemberAccess, isTrue);
    expect(session.memberLabel, '试用会员');
  });

  test(
      'refreshAuth preserves existing trial window when payload only returns trial status',
      () async {
    final client = AuthApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'token': 'token-001',
            'record': <String, dynamic>{
              'id': 'user-001',
              'phone': '13800000000',
              'memberStatus': 'trial',
              'memberPlan': 'free',
            },
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    final previousTrialEndsAt =
        DateTime.now().toUtc().add(const Duration(hours: 6));
    final session = await client.refreshAuth(
      current: AuthState(
        mode: AuthMode.authenticated,
        userId: 'user-001',
        phone: '13800000000',
        token: 'token-001',
        memberStatus: 'trial',
        memberPlan: 'free',
        trialEndsAt: previousTrialEndsAt,
        isSuperAdmin: false,
        isMember: false,
        memberLabel: '试用会员',
        syncStatus: '试用中，可体验会员云能力',
        cloudSpaceLabel: '0 MB / 0 MB',
      ),
    );

    expect(session.hasActiveTrial, isTrue);
    expect(session.trialEndsAt, previousTrialEndsAt);
    expect(session.memberLabel, '试用会员');
  });

  test('refreshAuth maps 401 to invalid session error', () async {
    final client = AuthApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'message': '登录态已失效'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    await expectLater(
      () => client.refreshAuth(
        current: const AuthState(
          mode: AuthMode.authenticated,
          userId: 'user-001',
          phone: '13800000000',
          token: 'expired-token',
          memberStatus: 'inactive',
          memberPlan: 'free',
          isSuperAdmin: false,
          cloudSpaceUsed: 0,
          cloudSpaceQuota: 0,
          isMember: false,
          memberLabel: '免费版',
          syncStatus: '已登录，可继续升级会员并启用云端保存',
          cloudSpaceLabel: '0 MB / 0 MB',
        ),
      ),
      throwsA(
        isA<AuthException>()
            .having(
                (error) => error.isInvalidSession, 'isInvalidSession', isTrue)
            .having((error) => error.message, 'message', '登录态已失效'),
      ),
    );
  });

  test('refreshAuth maps connection timeout to network error', () async {
    final client = AuthApiClient(
      dio: _buildDio(
        (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
        ),
      ),
    );

    await expectLater(
      () => client.refreshAuth(
        current: const AuthState(
          mode: AuthMode.authenticated,
          userId: 'user-001',
          phone: '13800000000',
          token: 'token-001',
          memberStatus: 'inactive',
          memberPlan: 'free',
          isSuperAdmin: false,
          cloudSpaceUsed: 0,
          cloudSpaceQuota: 0,
          isMember: false,
          memberLabel: '免费版',
          syncStatus: '已登录，可继续升级会员并启用云端保存',
          cloudSpaceLabel: '0 MB / 0 MB',
        ),
      ),
      throwsA(
        isA<AuthException>()
            .having((error) => error.isNetworkError, 'isNetworkError', isTrue)
            .having((error) => error.message, 'message', '会员状态刷新失败'),
      ),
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
