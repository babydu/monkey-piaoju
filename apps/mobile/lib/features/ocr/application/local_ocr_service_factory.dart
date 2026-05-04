import 'local_ocr_service.dart';
import 'local_ocr_service_native.dart'
    if (dart.library.js_interop) 'local_ocr_service_web.dart';

LocalOcrService createLocalOcrService() => createPlatformLocalOcrService();
