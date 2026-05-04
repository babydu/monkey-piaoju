import 'package:flutter/services.dart';
import 'package:paddle_ocr_flutter/paddle_ocr_flutter.dart';

import 'local_ocr_service.dart';

class NativePaddleOcrService implements LocalOcrService {
  NativePaddleOcrService({PaddleOcrFlutter? client})
      : _client = client ?? PaddleOcrFlutter();

  final PaddleOcrFlutter _client;
  Future<void>? _initializing;
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    final initializing = _initializing;
    if (initializing != null) {
      await initializing;
      return;
    }

    final future = _client.init();
    _initializing = future;
    try {
      await future;
      _isInitialized = true;
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  @override
  Future<LocalOcrResult> recognizeText({required String imagePath}) async {
    try {
      await _ensureInitialized();
      final results = await _client.recognize(imagePath);
      final lines = results
          .map((result) => result.text.trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);
      final text = lines.join('\n').trim();
      if (text.isEmpty) {
        throw const LocalOcrException('PaddleOCR 未返回可用文本，请重试或手动输入');
      }

      return LocalOcrResult(
        text: text,
        engine: 'PaddleOCR',
      );
    } on PlatformException catch (error) {
      throw LocalOcrException(
        error.message ?? 'PaddleOCR 本地识别失败，请稍后重试',
      );
    } on MissingPluginException {
      throw const LocalOcrException('当前平台尚未加载本地 PaddleOCR 插件，请在 Android 端重试');
    }
  }
}

LocalOcrService createPlatformLocalOcrService() => NativePaddleOcrService();
