import 'image_import_service.dart';
import 'image_import_service_native.dart'
    if (dart.library.js_interop) 'image_import_service_web.dart';

ImageImportService createImageImportService() =>
    createPlatformImageImportService();
