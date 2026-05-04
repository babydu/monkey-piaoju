import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/config/app_config.dart';
import 'package:ticket_manager_app/features/auth/application/auth_api_client.dart';
import 'package:ticket_manager_app/features/auth/application/auth_state.dart';
import 'package:ticket_manager_app/features/payments/application/payment_api_client.dart';

void main() {
  test('createOrder rejects placeholder pocketbase base url', () async {
    final client = PaymentApiClient(
      dio: Dio(
        BaseOptions(
          baseUrl: AppConfig.pocketBaseUrl,
        ),
      ),
    );

    await expectLater(
      () => client.createOrder(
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
        productId: 'member_lifetime',
        amount: 199,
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

  test('createOrder parses payment order payload', () async {
    final client = PaymentApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'orderId': 'order-001',
            'externalOrderId': 'tm_123',
            'status': 'pending',
            'channel': 'mock',
            'amount': 199,
            'currency': 'CNY',
            'paymentParams': {
              'mode': 'manual_callback',
              'orderId': 'order-001',
            },
            'pollAfterSeconds': 3,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    final result = await client.createOrder(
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
      productId: 'member_lifetime',
      amount: 199,
    );

    expect(result.orderId, 'order-001');
    expect(result.externalOrderId, 'tm_123');
    expect(result.status, 'pending');
    expect(result.paymentParams['mode'], 'manual_callback');
  });

  test('getOrderStatus parses payment order status payload', () async {
    final client = PaymentApiClient(
      dio: _buildDio(
        (options) => ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'orderId': 'order-001',
            'externalOrderId': 'tm_123',
            'productId': 'member_lifetime',
            'status': 'paid',
            'channel': 'mock',
            'amount': 199,
            'paidAt': '2026-04-21T10:00:00Z',
            'canRefreshMembership': true,
            'pollAfterSeconds': 3,
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      ),
    );

    final result = await client.getOrderStatus(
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
      externalOrderId: 'tm_123',
    );

    expect(result.orderId, 'order-001');
    expect(result.productId, 'member_lifetime');
    expect(result.status, 'paid');
    expect(result.canRefreshMembership, isTrue);
  });

  test('getOrderStatus sends external order identifier query', () async {
    late RequestOptions capturedOptions;
    final client = PaymentApiClient(
      dio: _buildDio(
        (options) {
          capturedOptions = options;
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{
              'orderId': 'order-001',
              'externalOrderId': 'tm_123',
              'productId': 'member_lifetime',
              'status': 'pending',
              'channel': 'mock',
              'amount': 199,
              'canRefreshMembership': false,
              'pollAfterSeconds': 3,
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        },
      ),
    );

    await client.getOrderStatus(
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
      externalOrderId: 'tm_123',
    );

    expect(capturedOptions.path, '/api/custom/payment/order-status');
    expect(capturedOptions.queryParameters['externalOrderId'], 'tm_123');
    expect(capturedOptions.queryParameters.containsKey('orderId'), isFalse);
  });

  test('getOrderStatus requires one identifier', () async {
    final client = PaymentApiClient(dio: _buildDio((_) {
      throw StateError('should not request without identifiers');
    }));

    expect(
      () => client.getOrderStatus(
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
