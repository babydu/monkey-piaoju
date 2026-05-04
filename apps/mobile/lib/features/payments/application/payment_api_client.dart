import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_state.dart';

class PaymentOrderResult {
  const PaymentOrderResult({
    required this.orderId,
    required this.externalOrderId,
    required this.status,
    required this.channel,
    required this.amount,
    required this.currency,
    required this.paymentParams,
    required this.pollAfterSeconds,
  });

  final String orderId;
  final String externalOrderId;
  final String status;
  final String channel;
  final double amount;
  final String currency;
  final Map<String, dynamic> paymentParams;
  final int pollAfterSeconds;

  factory PaymentOrderResult.fromJson(Map<String, dynamic> json) {
    final params = json['paymentParams'];
    return PaymentOrderResult(
      orderId: json['orderId']?.toString() ?? '',
      externalOrderId: json['externalOrderId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      channel: json['channel']?.toString() ?? 'mock',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency']?.toString() ?? 'CNY',
      paymentParams: params is Map<String, dynamic>
          ? params
          : params is Map
              ? params.map((key, value) => MapEntry(key.toString(), value))
              : const <String, dynamic>{},
      pollAfterSeconds: (json['pollAfterSeconds'] as num?)?.toInt() ?? 3,
    );
  }
}

class PaymentOrderStatusResult {
  const PaymentOrderStatusResult({
    required this.orderId,
    required this.externalOrderId,
    required this.productId,
    required this.status,
    required this.channel,
    required this.amount,
    required this.paidAt,
    required this.canRefreshMembership,
    required this.pollAfterSeconds,
  });

  final String orderId;
  final String externalOrderId;
  final String productId;
  final String status;
  final String channel;
  final double amount;
  final String? paidAt;
  final bool canRefreshMembership;
  final int pollAfterSeconds;

  factory PaymentOrderStatusResult.fromJson(Map<String, dynamic> json) {
    return PaymentOrderStatusResult(
      orderId: json['orderId']?.toString() ?? '',
      externalOrderId: json['externalOrderId']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      channel: json['channel']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paidAt: json['paidAt']?.toString(),
      canRefreshMembership: json['canRefreshMembership'] == true,
      pollAfterSeconds: (json['pollAfterSeconds'] as num?)?.toInt() ?? 3,
    );
  }
}

class PaymentApiClient {
  PaymentApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.pocketBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;

  // 首发版本暂未在 UI 主流程中启用真实支付；这里保留客户端边界，供后续升级接入。
  Future<PaymentOrderResult> createOrder({
    required AuthState current,
    required String productId,
    required double amount,
    String channel = 'mock',
    String currency = 'CNY',
  }) async {
    _ensureConfigured();
    final token = current.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('当前账号缺少登录态，无法创建会员订单');
    }

    try {
      final response = await _dio.post(
        '/api/custom/payment/create',
        data: {
          'productId': productId,
          'amount': amount,
          'channel': channel,
          'currency': currency,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return PaymentOrderResult.fromJson(_ensureMap(response.data));
    } on DioException catch (error) {
      throw _mapError(error, fallback: '会员订单创建失败');
    }
  }

  Future<PaymentOrderStatusResult> getOrderStatus({
    required AuthState current,
    String? orderId,
    String? externalOrderId,
  }) async {
    _ensureConfigured();
    final token = current.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('当前账号缺少登录态，无法查询会员订单状态');
    }

    final normalizedOrderId = orderId?.trim() ?? '';
    final normalizedExternalOrderId = externalOrderId?.trim() ?? '';
    if (normalizedOrderId.isEmpty && normalizedExternalOrderId.isEmpty) {
      throw const AuthException('请至少提供一个订单标识用于查询状态');
    }

    try {
      final response = await _dio.get(
        '/api/custom/payment/order-status',
        queryParameters: {
          if (normalizedOrderId.isNotEmpty) 'orderId': normalizedOrderId,
          if (normalizedExternalOrderId.isNotEmpty)
            'externalOrderId': normalizedExternalOrderId,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return PaymentOrderStatusResult.fromJson(_ensureMap(response.data));
    } on DioException catch (error) {
      throw _mapError(error, fallback: '会员订单状态查询失败');
    }
  }

  void _ensureConfigured() {
    if (!AppConfig.isConfiguredPocketBaseUrl(_dio.options.baseUrl)) {
      throw const AuthException(AppConfig.pocketBaseUnavailableMessage);
    }
  }

  Map<String, dynamic> _ensureMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const AuthException('接口返回格式不正确，无法解析订单结果');
  }

  AuthException _mapError(DioException error, {required String fallback}) {
    final data = error.response?.data;
    String? message;

    if (data is Map<String, dynamic>) {
      message = data['message']?.toString().trim();
    } else if (data is Map) {
      message = data['message']?.toString().trim();
    }

    return AuthException(
        message != null && message.isNotEmpty ? message : fallback);
  }
}
