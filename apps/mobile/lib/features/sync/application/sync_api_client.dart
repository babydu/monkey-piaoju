import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../core/config/app_config.dart';
import '../../../core/database/database_models.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_state.dart';

class SyncPushResult {
  const SyncPushResult({
    required this.success,
    required this.stage,
    required this.syncedAt,
    required this.acceptedTickets,
    required this.acceptedTags,
    required this.acceptedCollections,
    required this.totalTickets,
    required this.totalTags,
    required this.totalCollections,
    required this.warnings,
    required this.message,
  });

  final bool success;
  final String stage;
  final String syncedAt;
  final int acceptedTickets;
  final int acceptedTags;
  final int acceptedCollections;
  final int totalTickets;
  final int totalTags;
  final int totalCollections;
  final List<String> warnings;
  final String message;

  factory SyncPushResult.fromJson(Map<String, dynamic> json) {
    final warnings = json['warnings'];
    return SyncPushResult(
      success: json['success'] == true,
      stage: json['stage']?.toString() ?? 'metadata_push_stub',
      syncedAt: json['syncedAt']?.toString() ?? '',
      acceptedTickets: (json['acceptedTickets'] as num?)?.toInt() ?? 0,
      acceptedTags: (json['acceptedTags'] as num?)?.toInt() ?? 0,
      acceptedCollections: (json['acceptedCollections'] as num?)?.toInt() ?? 0,
      totalTickets: (json['totalTickets'] as num?)?.toInt() ?? 0,
      totalTags: (json['totalTags'] as num?)?.toInt() ?? 0,
      totalCollections: (json['totalCollections'] as num?)?.toInt() ?? 0,
      warnings: warnings is List
          ? warnings.map((item) => item.toString()).toList(growable: false)
          : const <String>[],
      message: json['message']?.toString() ?? '同步结果已返回',
    );
  }
}

class SyncApiClient {
  SyncApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.pocketBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;

  Future<TicketImageUploadResponse> uploadTicketImage({
    required AuthState current,
    required String ticketId,
    required String filePath,
    required Uint8List bytes,
  }) async {
    _ensureConfigured();
    final token = _requireAuthToken(current);
    final userId = current.userId?.trim();
    if (userId == null || userId.isEmpty) {
      throw const AuthException('当前账号缺少用户标识，无法上传票据图片');
    }
    final fileName = p.basename(filePath);
    if (fileName.trim().isEmpty) {
      throw const AuthException('票据图片文件名无效，无法上传');
    }

    try {
      final existingRecord = await _findTicketImageRecord(
        authToken: token,
        ticketId: ticketId,
        userId: userId,
      );
      const imageField = AppConfig.pocketBaseTicketImageField;
      final payload = FormData.fromMap({
        if (existingRecord == null) 'ticketId': ticketId,
        if (existingRecord == null) 'user': userId,
        imageField: MultipartFile.fromBytes(bytes, filename: fileName),
      });
      final response = await _dio.request(
        existingRecord == null
            ? '/api/collections/${AppConfig.pocketBaseTicketImageCollection}/records'
            : '/api/collections/${AppConfig.pocketBaseTicketImageCollection}/records/${existingRecord.id}',
        data: payload,
        options: Options(
          method: existingRecord == null ? 'POST' : 'PATCH',
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return TicketImageUploadResponse.fromRecordJson(
        collectionName: AppConfig.pocketBaseTicketImageCollection,
        imageField: imageField,
        json: _ensureMap(response.data),
      );
    } on DioException catch (error) {
      throw _mapError(error, fallback: '上传票据图片失败');
    }
  }

  Future<Uint8List> downloadTicketImage({
    required AuthState current,
    required String downloadUrl,
  }) async {
    _ensureConfigured();
    final token = _requireAuthToken(current);
    final normalizedUrl = downloadUrl.trim();
    if (normalizedUrl.isEmpty) {
      throw const AuthException('票据图片下载地址无效，无法从云端恢复');
    }

    try {
      final response = await _dio.get<List<int>>(
        normalizedUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const AuthException('云端返回的票据图片内容为空');
      }
      return Uint8List.fromList(bytes);
    } on DioException catch (error) {
      throw _mapError(error, fallback: '下载票据图片失败');
    }
  }

  Future<_PocketBaseTicketImageRecord?> _findTicketImageRecord({
    required String authToken,
    required String ticketId,
    required String userId,
  }) async {
    final response = await _dio.get(
      '/api/collections/${AppConfig.pocketBaseTicketImageCollection}/records',
      queryParameters: {
        'filter':
            'ticketId = ${_pbStringLiteral(ticketId)} && user = ${_pbStringLiteral(userId)}',
        'perPage': 1,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $authToken'},
      ),
    );
    final body = _ensureMap(response.data);
    final items = body['items'];
    if (items is! List || items.isEmpty) {
      return null;
    }
    final first = items.first;
    if (first is! Map) {
      return null;
    }
    final item = first.map((key, value) => MapEntry(key.toString(), value));
    final recordId = item['id']?.toString().trim();
    if (recordId == null || recordId.isEmpty) {
      return null;
    }
    return _PocketBaseTicketImageRecord(id: recordId);
  }

  String _pbStringLiteral(String value) {
    return '"${value.replaceAll('\\', r'\\').replaceAll('"', r'\"')}"';
  }

  Future<SyncPushResult> pushMetadataSnapshot({
    required AuthState current,
    required List<SyncTicketRecord> tickets,
    required List<SyncTagRecord> tags,
    required List<SyncCollectionRecord> collections,
    String? syncMode,
    String? baseSyncedAt,
  }) async {
    _ensureConfigured();
    final token = _requireAuthToken(current);

    try {
      final response = await _dio.post(
        '/api/custom/sync/metadata/push',
        data: {
          'syncMode': syncMode ?? 'full',
          'baseSyncedAt': baseSyncedAt,
          'tickets':
              tickets.map((item) => item.toJson()).toList(growable: false),
          'tags': tags.map((item) => item.toJson()).toList(growable: false),
          'collections':
              collections.map((item) => item.toJson()).toList(growable: false),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return SyncPushResult.fromJson(_ensureMap(response.data));
    } on DioException catch (error) {
      throw _mapError(error, fallback: '更新云端内容失败');
    }
  }

  Future<SyncMetadataSnapshot> fetchLatestMetadataSnapshot({
    required AuthState current,
  }) async {
    _ensureConfigured();
    final token = _requireAuthToken(current);

    try {
      final response = await _dio.get(
        '/api/custom/sync/metadata/latest',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return SyncMetadataSnapshot.fromJson(_ensureMap(response.data));
    } on DioException catch (error) {
      throw _mapError(error, fallback: '读取云端恢复快照失败');
    }
  }

  void _ensureConfigured() {
    if (!AppConfig.isConfiguredPocketBaseUrl(_dio.options.baseUrl)) {
      throw const AuthException(AppConfig.pocketBaseUnavailableMessage);
    }
  }

  String _requireAuthToken(AuthState current) {
    final token = current.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('当前账号缺少登录态，无法保存到云端');
    }
    return token;
  }

  Map<String, dynamic> _ensureMap(Object? data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    throw const AuthException('接口返回格式不正确，无法解析同步结果');
  }

  static List<SyncTicketRecord> _parseSyncTickets(Object? value) {
    final items = _ensureMapList(value);
    return items
        .map(
          (item) => SyncTicketRecord(
            id: item['id']?.toString() ?? '',
            userId: item['userId']?.toString(),
            title: item['title']?.toString() ?? '',
            type: item['type']?.toString() ?? '',
            ticketDate: item['ticketDate']?.toString(),
            expireDate: item['expireDate']?.toString(),
            ocrRawText: item['ocrRawText']?.toString() ?? '',
            ocrEditedText: item['ocrEditedText']?.toString() ?? '',
            aiSummary: item['aiSummary']?.toString() ?? '',
            remark: item['remark']?.toString() ?? '',
            tagIds: _parseStringList(item['tagIds']),
            collectionId: item['collectionId']?.toString(),
            isPrivate: item['isPrivate'] == true,
            isDeleted: item['isDeleted'] == true,
            deletedAt: item['deletedAt']?.toString(),
            createdAt: item['createdAt']?.toString() ?? '',
            updatedAt: item['updatedAt']?.toString() ?? '',
            imageOriginalPath: item['imageOriginalPath']?.toString(),
            imageOriginalRemoteObjectKey:
                item['imageOriginalRemoteObjectKey']?.toString(),
            imageOriginalRemoteDownloadUrl:
                item['imageOriginalRemoteDownloadUrl']?.toString(),
            imageOriginalUploadedAt:
                item['imageOriginalUploadedAt']?.toString(),
            imageOriginalByteSize: item['imageOriginalByteSize'] is num
                ? (item['imageOriginalByteSize'] as num).toInt()
                : int.tryParse(item['imageOriginalByteSize']?.toString() ?? ''),
            imageCorrectedPath: item['imageCorrectedPath']?.toString(),
          ),
        )
        .where((item) => item.id.trim().isNotEmpty)
        .toList(growable: false);
  }

  static List<SyncTagRecord> _parseSyncTags(Object? value) {
    final items = _ensureMapList(value);
    return items
        .map(
          (item) => SyncTagRecord(
            id: item['id']?.toString() ?? '',
            userId: item['userId']?.toString(),
            name: item['name']?.toString() ?? '',
            color: item['color']?.toString() ?? '#0D9488',
            createdAt: item['createdAt']?.toString() ?? '',
          ),
        )
        .where((item) => item.id.trim().isNotEmpty)
        .toList(growable: false);
  }

  static List<SyncCollectionRecord> _parseSyncCollections(Object? value) {
    final items = _ensureMapList(value);
    return items
        .map(
          (item) => SyncCollectionRecord(
            id: item['id']?.toString() ?? '',
            userId: item['userId']?.toString(),
            name: item['name']?.toString() ?? '',
            coverImage: item['coverImage']?.toString(),
            createdAt: item['createdAt']?.toString() ?? '',
          ),
        )
        .where((item) => item.id.trim().isNotEmpty)
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> _ensureMapList(Object? value) {
    if (value is! List) {
      return const <Map<String, dynamic>>[];
    }
    return value
        .whereType<Object>()
        .map((item) {
          if (item is Map<String, dynamic>) {
            return item;
          }
          if (item is Map) {
            return item.map((key, value) => MapEntry(key.toString(), value));
          }
          return <String, dynamic>{};
        })
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  static List<String> _parseStringList(Object? value) {
    if (value is! List) {
      return const <String>[];
    }
    return value.map((item) => item.toString()).toList(growable: false);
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

class TicketImageUploadResponse {
  const TicketImageUploadResponse({
    required this.success,
    required this.objectKey,
    required this.fileName,
    required this.downloadUrl,
  });

  final bool success;
  final String objectKey;
  final String fileName;
  final String downloadUrl;

  factory TicketImageUploadResponse.fromRecordJson({
    required String collectionName,
    required String imageField,
    required Map<String, dynamic> json,
  }) {
    final recordId = json['id']?.toString() ?? '';
    final fileName = _extractPocketBaseFileName(json[imageField]);
    if (recordId.trim().isEmpty) {
      throw const AuthException('PocketBase 未返回票据图片记录 id');
    }
    return TicketImageUploadResponse(
      success: true,
      objectKey: recordId,
      fileName: fileName,
      downloadUrl: '/api/files/$collectionName/$recordId/$fileName',
    );
  }

  static String _extractPocketBaseFileName(Object? value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value is List && value.isNotEmpty) {
      final first = value.first?.toString().trim();
      if (first != null && first.isNotEmpty) {
        return first;
      }
    }
    throw const AuthException('PocketBase 未返回已上传的票据图片文件名');
  }
}

class _PocketBaseTicketImageRecord {
  const _PocketBaseTicketImageRecord({required this.id});

  final String id;
}

class SyncMetadataSnapshot {
  const SyncMetadataSnapshot({
    required this.syncedAt,
    required this.tickets,
    required this.tags,
    required this.collections,
    required this.message,
  });

  final String syncedAt;
  final List<SyncTicketRecord> tickets;
  final List<SyncTagRecord> tags;
  final List<SyncCollectionRecord> collections;
  final String message;

  factory SyncMetadataSnapshot.fromJson(Map<String, dynamic> json) {
    final ticketsJson = json['tickets'];
    final tagsJson = json['tags'];
    final collectionsJson = json['collections'];
    return SyncMetadataSnapshot(
      syncedAt: json['syncedAt']?.toString() ?? '',
      tickets: SyncApiClient._parseSyncTickets(ticketsJson),
      tags: SyncApiClient._parseSyncTags(tagsJson),
      collections: SyncApiClient._parseSyncCollections(collectionsJson),
      message: json['message']?.toString() ?? '',
    );
  }
}
