import 'pdf_import_service.dart';
import 'pdf_import_service_native.dart'
    if (dart.library.js_interop) 'pdf_import_service_web.dart';

PdfImportService createPdfImportService() => createPlatformPdfImportService();
