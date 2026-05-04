import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import 'auth_state.dart';

class SmsSendResult {
  const SmsSendResult({
    required this.success,
    this.requestId,
    this.bizId,
    this.expireSeconds,
    this.intervalSeconds,
  });

  final bool success;
  final String? requestId;
  final String? bizId;
  final int? expireSeconds;
  final int? intervalSeconds;

  factory SmsSendResult.fromJson(Map<String, dynamic> json) {
    return SmsSendResult(
      success: json['success'] == true,
      requestId: json['requestId']?.toString(),
      bizId: json['bizId']?.toString(),
      expireSeconds: (json['expireSeconds'] as num?)?.toInt(),
      intervalSeconds: (json['intervalSeconds'] as num?)?.toInt(),
    );
  }
}

class AuthException implements Exception {
  const AuthException(
    this.message, {
    this.kind = AuthExceptionKind.unknown,
  });

  final String message;
  final AuthExceptionKind kind;

  bool get isInvalidSession => kind == AuthExceptionKind.invalidSession;

  bool get isNetworkError => kind == AuthExceptionKind.network;

  @override
  String toString() => message;
}

enum AuthExceptionKind { unknown, network, invalidSession }

class AuthApiClient {
  AuthApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.pocketBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;

  Future<SmsSendResult> sendSmsCode({required String phone}) async {
    _ensureConfigured();
    try {
      final response = await _dio.post(
        '/api/custom/sms/send',
        data: {'phone': phone},
      );
      final payload = _ensureMap(response.data);
      final result = SmsSendResult.fromJson(payload);
      if (!result.success || result.bizId == null || result.bizId!.isEmpty) {
        throw AuthException(_extractMessage(payload) ?? '短信验证码发送失败');
      }
      return result;
    } on DioException catch (error) {
      throw _mapError(error, fallback: '短信验证码发送失败');
    }
  }

  Future<AuthState> verifySmsCode({
    required String phone,
    required String code,
    String? bizId,
  }) async {
    _ensureConfigured();
    try {
      final response = await _dio.post(
        '/api/custom/sms/verify',
        data: {
          'phone': phone,
          'code': code,
          if (bizId != null && bizId.isNotEmpty) 'bizId': bizId,
        },
      );
      final session = AuthState.fromPocketBasePayload(
        _ensureMap(response.data),
        fallbackPhone: phone,
      );
      final token = session.token?.trim();
      final userId = session.userId?.trim();
      if (session.isGuest ||
          token == null ||
          token.isEmpty ||
          userId == null ||
          userId.isEmpty) {
        throw const AuthException('登录结果无效，请重新获取验证码后再试');
      }
      return session;
    } on DioException catch (error) {
      throw _mapError(error, fallback: '验证码校验失败');
    }
  }

  Future<AuthState> refreshAuth({required AuthState current}) async {
    _ensureConfigured();
    final token = current.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('当前账号缺少登录态，无法刷新会员状态');
    }

    try {
      final response = await _dio.post(
        '/api/collections/users/auth-refresh',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final refreshed = AuthState.fromPocketBasePayload(
        _ensureMap(response.data),
        fallbackPhone: current.phone,
        fallbackToken: token,
      );
      return _preserveTrialState(previous: current, next: refreshed);
    } on DioException catch (error) {
      throw _mapError(error, fallback: '会员状态刷新失败');
    }
  }

  Future<AuthState> renewTrialMembership({required AuthState current}) async {
    _ensureConfigured();
    final token = current.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('当前账号缺少登录态，无法续期试用会员');
    }

    try {
      final response = await _dio.post(
        '/api/custom/member/trial/renew',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final refreshed = AuthState.fromPocketBasePayload(
        _ensureMap(response.data),
        fallbackPhone: current.phone,
      );
      return _preserveTrialState(
        previous: current,
        next: refreshed,
        assumeFreshRenewal: true,
      );
    } on DioException catch (error) {
      throw _mapError(error, fallback: '试用续期失败');
    }
  }

  void _ensureConfigured() {
    if (!AppConfig.isConfiguredPocketBaseUrl(_dio.options.baseUrl)) {
      throw const AuthException('当前版本暂未连接云端登录服务，请稍后再试');
    }
  }

  AuthState _preserveTrialState({
    required AuthState previous,
    required AuthState next,
    bool assumeFreshRenewal = false,
  }) {
    if (next.isGuest ||
        next.isSuperAdmin ||
        next.isMember ||
        next.hasActiveTrial) {
      return next;
    }

    final normalizedStatus = next.memberStatus?.trim().toLowerCase();
    final looksLikeTrial =
        normalizedStatus == 'trial' || normalizedStatus == 'trial_active';
    if (!looksLikeTrial) {
      return next;
    }

    final fallbackTrialEndsAt = assumeFreshRenewal
        ? DateTime.now().toUtc().add(AppConfig.trialMemberDuration)
        : previous.trialEndsAt;
    if (fallbackTrialEndsAt == null) {
      return next;
    }

    return AuthState.fromJson(<String, dynamic>{
      ...next.toJson(),
      'memberStatus': next.memberStatus ?? 'trial',
      'trialEndsAt': fallbackTrialEndsAt.toIso8601String(),
    });
  }

  Map<String, dynamic> _ensureMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const AuthException('接口返回格式不正确，无法解析登录结果');
  }

  AuthException _mapError(DioException error, {required String fallback}) {
    final data = error.response?.data;
    final message = _extractMessage(data) ?? fallback;
    final statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return AuthException(
        message,
        kind: AuthExceptionKind.invalidSession,
      );
    }

    if (_isNetworkError(error)) {
      return AuthException(
        message,
        kind: AuthExceptionKind.network,
      );
    }

    return AuthException(message);
  }

  String? _extractMessage(Object? data) {
    if (data is Map<String, dynamic>) {
      final message = data['message']?.toString().trim();
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    if (data is Map) {
      final message = data['message']?.toString().trim();
      if (message != null && message.isNotEmpty) {
        return message;
      }
    }

    return null;
  }

  bool _isNetworkError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.unknown:
        return error.response == null;
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.cancel:
        return false;
    }
  }
}
