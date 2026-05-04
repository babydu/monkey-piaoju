import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../core/config/app_config.dart';
import '../../../core/database/database_models.dart';
import '../../../core/platform/local_sync_file.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_state.dart';
import '../../auth/application/member_access.dart';

class CloudApiTarget {
  const CloudApiTarget.pocketBaseProxy()
      : url = null,
        headers = const <String, String>{},
        sendAuthToken = true;

  const CloudApiTarget.custom({
    required this.url,
    this.headers = const <String, String>{},
    this.sendAuthToken = false,
  });

  final String? url;
  final Map<String, String> headers;
  final bool sendAuthToken;

  bool get usesPocketBaseProxy => url == null;
}

class CloudOcrResult {
  const CloudOcrResult({
    required this.text,
    required this.provider,
    required this.message,
  });

  final String text;
  final String provider;
  final String message;

  factory CloudOcrResult.fromJson(Map<String, dynamic> json) {
    final text = _readNestedString(
      json,
      keys: const ['text', 'ocrText', 'content'],
      nestedKeys: const ['result', 'data'],
    );
    if (text.isEmpty) {
      throw const AuthException('云端 OCR 返回结果缺少文本字段');
    }

    return CloudOcrResult(
      text: text,
      provider: _readNestedString(
        json,
        keys: const ['provider', 'engine', 'model'],
        nestedKeys: const ['result', 'data'],
      ).isEmpty
          ? 'cloud-ocr'
          : _readNestedString(
              json,
              keys: const ['provider', 'engine', 'model'],
              nestedKeys: const ['result', 'data'],
            ),
      message: _readNestedString(
        json,
        keys: const ['message'],
        nestedKeys: const ['result', 'data'],
      ).isEmpty
          ? '云端 OCR 已完成'
          : _readNestedString(
              json,
              keys: const ['message'],
              nestedKeys: const ['result', 'data'],
            ),
    );
  }
}

class CloudAiSummaryResult {
  const CloudAiSummaryResult({
    required this.summary,
    required this.provider,
    required this.message,
  });

  final String summary;
  final String provider;
  final String message;

  factory CloudAiSummaryResult.fromJson(Map<String, dynamic> json) {
    final summary = _readNestedString(
      json,
      keys: const ['summary', 'text', 'content'],
      nestedKeys: const ['result', 'data'],
    );
    if (summary.isEmpty) {
      throw const AuthException('AI 整理返回结果缺少摘要字段');
    }

    return CloudAiSummaryResult(
      summary: summary,
      provider: _readNestedString(
        json,
        keys: const ['provider', 'engine', 'model'],
        nestedKeys: const ['result', 'data'],
      ).isEmpty
          ? 'ai-summary'
          : _readNestedString(
              json,
              keys: const ['provider', 'engine', 'model'],
              nestedKeys: const ['result', 'data'],
            ),
      message: _readNestedString(
        json,
        keys: const ['message'],
        nestedKeys: const ['result', 'data'],
      ).isEmpty
          ? 'AI 整理已完成'
          : _readNestedString(
              json,
              keys: const ['message'],
              nestedKeys: const ['result', 'data'],
            ),
    );
  }
}

class CloudVisionApiClient {
  CloudVisionApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.pocketBaseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );

  final Dio _dio;

  Future<CloudOcrResult> runCloudOcr({
    required AuthState current,
    required Map<String, dynamic> payload,
    CloudApiTarget target = const CloudApiTarget.pocketBaseProxy(),
  }) async {
    final json = await _postJson(
      current: current,
      payload: payload,
      pocketBasePath: '/api/custom/ocr',
      target: target,
      fallback: '云端 OCR 执行失败',
    );
    return CloudOcrResult.fromJson(json);
  }

  Future<CloudAiSummaryResult> generateAiSummary({
    required AuthState current,
    required Map<String, dynamic> payload,
    CloudApiTarget target = const CloudApiTarget.pocketBaseProxy(),
  }) async {
    final json = await _postJson(
      current: current,
      payload: payload,
      pocketBasePath: '/api/custom/ai/summarize',
      target: target,
      fallback: 'AI 整理执行失败',
    );
    return CloudAiSummaryResult.fromJson(json);
  }

  Future<Map<String, dynamic>> _postJson({
    required AuthState current,
    required Map<String, dynamic> payload,
    required String pocketBasePath,
    required CloudApiTarget target,
    required String fallback,
  }) async {
    _ensureConfigured(target);

    final headers = <String, String>{...target.headers};
    if (target.sendAuthToken) {
      final token = current.token;
      if (token == null || token.isEmpty) {
        throw const AuthException('当前账号缺少登录态，无法访问云端能力');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      final response = await _dio.post(
        target.usesPocketBaseProxy ? pocketBasePath : target.url!,
        data: payload,
        options: Options(headers: headers),
      );
      return _ensureMap(response.data);
    } on DioException catch (error) {
      throw _mapError(error, fallback: fallback);
    }
  }

  void _ensureConfigured(CloudApiTarget target) {
    if (target.usesPocketBaseProxy) {
      if (!AppConfig.isConfiguredPocketBaseUrl(_dio.options.baseUrl)) {
        throw const AuthException(AppConfig.pocketBaseUnavailableMessage);
      }
      return;
    }

    final url = target.url?.trim() ?? '';
    if (url.isEmpty) {
      throw const AuthException('当前未配置自定义云端接口地址');
    }
  }

  Map<String, dynamic> _ensureMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const AuthException('接口返回格式不正确，无法解析云端处理结果');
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
      message != null && message.isNotEmpty ? message : fallback,
    );
  }
}

abstract class CloudVisionFileAccess {
  const CloudVisionFileAccess();

  Future<bool> exists(String path);

  Future<Uint8List> readAsBytes(String path);

  String basename(String path);
}

class LocalCloudVisionFileAccess extends CloudVisionFileAccess {
  const LocalCloudVisionFileAccess();

  @override
  Future<bool> exists(String path) => localSyncFileExists(path);

  @override
  Future<Uint8List> readAsBytes(String path) => readLocalSyncFileBytes(path);

  @override
  String basename(String path) => p.basename(path);
}

class CloudVisionService {
  const CloudVisionService({
    required this.apiClient,
    this.fileAccess = const LocalCloudVisionFileAccess(),
  });

  final CloudVisionApiClient apiClient;
  final CloudVisionFileAccess fileAccess;

  Future<CloudOcrResult> runCloudOcr({
    required AuthState current,
    required TicketDetailRecord ticket,
    CloudApiTarget target = const CloudApiTarget.pocketBaseProxy(),
  }) async {
    final memberAccess = MemberAccess(current);
    if (!memberAccess.canAccess(MemberCapability.cloudOcr)) {
      throw AuthException(memberAccess.lockMessage(MemberCapability.cloudOcr));
    }

    final imagePath = ticket.imageOriginalPath?.trim() ?? '';
    final remoteUrl = ticket.imageOriginalRemoteDownloadUrl?.trim() ?? '';
    if (imagePath.isEmpty && remoteUrl.isEmpty) {
      throw const AuthException('当前票据还没有可用图片，无法执行云端 OCR');
    }

    String? imageBase64;
    String? fileName;
    String? mimeType;
    if (imagePath.isNotEmpty && await fileAccess.exists(imagePath)) {
      final bytes = await fileAccess.readAsBytes(imagePath);
      imageBase64 = base64Encode(bytes);
      fileName = fileAccess.basename(imagePath);
      mimeType = _guessMimeType(fileName);
    }

    if ((imageBase64 == null || imageBase64.isEmpty) && remoteUrl.isEmpty) {
      throw const AuthException('当前票据原图不可读，无法执行云端 OCR');
    }

    return apiClient.runCloudOcr(
      current: current,
      target: target,
      payload: {
        'ticketId': ticket.id,
        'ticketType': ticket.type,
        'ocrTextHint': ticket.ocrEditedText.isNotEmpty
            ? ticket.ocrEditedText
            : ticket.ocrRawText,
        if (imageBase64 != null && imageBase64.isNotEmpty)
          'imageBase64': imageBase64,
        if (fileName != null && fileName.isNotEmpty) 'fileName': fileName,
        if (mimeType != null && mimeType.isNotEmpty) 'mimeType': mimeType,
        if (remoteUrl.isNotEmpty) 'imageUrl': remoteUrl,
      },
    );
  }

  Future<CloudAiSummaryResult> generateAiSummary({
    required AuthState current,
    required TicketDetailRecord ticket,
    String? draftOcrEditedText,
    CloudApiTarget target = const CloudApiTarget.pocketBaseProxy(),
  }) async {
    final memberAccess = MemberAccess(current);
    if (!memberAccess.canAccess(MemberCapability.aiSummary)) {
      throw AuthException(memberAccess.lockMessage(MemberCapability.aiSummary));
    }

    final effectiveText = (draftOcrEditedText?.trim().isNotEmpty ?? false)
        ? draftOcrEditedText!.trim()
        : ticket.ocrEditedText.trim().isNotEmpty
            ? ticket.ocrEditedText.trim()
            : ticket.ocrRawText.trim();
    if (effectiveText.isEmpty) {
      throw const AuthException('请先完成 OCR 识别或手动补充文本后再执行 AI 整理');
    }

    return apiClient.generateAiSummary(
      current: current,
      target: target,
      payload: {
        'ticketId': ticket.id,
        'ticketType': ticket.type,
        'title': ticket.title,
        'remark': ticket.remark,
        'ocrText': effectiveText,
      },
    );
  }
}

String _readNestedString(
  Map<String, dynamic> json, {
  required List<String> keys,
  required List<String> nestedKeys,
}) {
  for (final key in keys) {
    final value = json[key]?.toString().trim();
    if (value != null && value.isNotEmpty) {
      return value;
    }
  }

  for (final nestedKey in nestedKeys) {
    final nested = json[nestedKey];
    if (nested is Map<String, dynamic>) {
      final value = _readNestedString(
        nested,
        keys: keys,
        nestedKeys: const <String>[],
      );
      if (value.isNotEmpty) {
        return value;
      }
    } else if (nested is Map) {
      final value = _readNestedString(
        nested.map((key, value) => MapEntry(key.toString(), value)),
        keys: keys,
        nestedKeys: const <String>[],
      );
      if (value.isNotEmpty) {
        return value;
      }
    }
  }

  return '';
}

String _guessMimeType(String fileName) {
  final extension = p.extension(fileName).toLowerCase();
  switch (extension) {
    case '.jpg':
    case '.jpeg':
      return 'image/jpeg';
    case '.webp':
      return 'image/webp';
    case '.heic':
      return 'image/heic';
    case '.bmp':
      return 'image/bmp';
    case '.gif':
      return 'image/gif';
    case '.png':
    default:
      return 'image/png';
  }
}
