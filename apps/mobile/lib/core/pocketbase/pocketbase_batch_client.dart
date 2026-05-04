import 'package:dio/dio.dart';

import '../config/app_config.dart';

enum PocketBaseBatchMethod { post, patch, put, delete }

class PocketBaseBatchException implements Exception {
  const PocketBaseBatchException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PocketBaseBatchRequest {
  const PocketBaseBatchRequest({
    required this.url,
    required this.method,
    this.body,
    this.headers,
  });

  final String url;
  final PocketBaseBatchMethod method;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? headers;

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'method': method.name.toUpperCase(),
      if (headers != null && headers!.isNotEmpty) 'headers': headers,
      if (body != null) 'body': body,
    };
  }
}

class PocketBaseBatchResultItem {
  const PocketBaseBatchResultItem({
    required this.status,
    required this.body,
  });

  final int status;
  final Map<String, dynamic> body;

  factory PocketBaseBatchResultItem.fromJson(Map<String, dynamic> json) {
    final rawBody = json['body'];
    final body = rawBody is Map<String, dynamic>
        ? rawBody
        : rawBody is Map
            ? rawBody.map((key, value) => MapEntry(key.toString(), value))
            : <String, dynamic>{};

    return PocketBaseBatchResultItem(
      status: (json['status'] as num?)?.toInt() ?? 0,
      body: body,
    );
  }
}

class PocketBaseBatchClient {
  PocketBaseBatchClient({Dio? dio, String? collectionName})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.pocketBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ),
        collectionName = collectionName ?? AppConfig.pocketBaseTicketCollection;

  final Dio _dio;
  final String collectionName;

  PocketBaseBatchRequest create(Map<String, dynamic> body) {
    return PocketBaseBatchRequest(
      url: '/api/collections/$collectionName/records',
      method: PocketBaseBatchMethod.post,
      body: body,
    );
  }

  PocketBaseBatchRequest update(String recordId, Map<String, dynamic> body) {
    return PocketBaseBatchRequest(
      url: '/api/collections/$collectionName/records/$recordId',
      method: PocketBaseBatchMethod.patch,
      body: body,
    );
  }

  PocketBaseBatchRequest delete(String recordId) {
    return PocketBaseBatchRequest(
      url: '/api/collections/$collectionName/records/$recordId',
      method: PocketBaseBatchMethod.delete,
    );
  }

  PocketBaseBatchRequest upsert(Map<String, dynamic> body) {
    final recordId = body['id']?.toString().trim();
    if (recordId == null || recordId.isEmpty) {
      throw const PocketBaseBatchException('upsert 请求必须包含 id 字段');
    }

    return PocketBaseBatchRequest(
      url: '/api/collections/$collectionName/records',
      method: PocketBaseBatchMethod.put,
      body: body,
    );
  }

  Future<List<PocketBaseBatchResultItem>> send(
    List<PocketBaseBatchRequest> requests, {
    String? authToken,
  }) async {
    if (!AppConfig.isConfiguredPocketBaseUrl(_dio.options.baseUrl)) {
      throw const PocketBaseBatchException(
        AppConfig.pocketBaseUnavailableMessage,
      );
    }
    if (requests.isEmpty) {
      return const <PocketBaseBatchResultItem>[];
    }

    final response = await _dio.post(
      '/api/batch',
      data: {
        'requests':
            requests.map((item) => item.toJson()).toList(growable: false),
      },
      options: Options(
        headers: {
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ),
    );

    final data = response.data;
    if (data is! List) {
      throw const PocketBaseBatchException('批量接口返回格式不正确');
    }

    return data
        .whereType<Map>()
        .map(
            (item) => item.map((key, value) => MapEntry(key.toString(), value)))
        .map(PocketBaseBatchResultItem.fromJson)
        .toList(growable: false);
  }
}
