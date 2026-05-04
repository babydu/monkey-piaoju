import 'local_ocr_service.dart';

class WebPaddleOcrService implements LocalOcrService {
  @override
  Future<LocalOcrResult> recognizeText({required String imagePath}) async {
    throw const LocalOcrException('Web 预览暂不支持本地 PaddleOCR，请在 Android 端体验');
  }
}

LocalOcrService createPlatformLocalOcrService() => WebPaddleOcrService();
