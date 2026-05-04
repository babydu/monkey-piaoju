import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'image_import_service.dart';
import 'image_import_service_factory.dart';
import 'pdf_import_service.dart';
import 'pdf_import_service_factory.dart';

final imageImportServiceProvider = Provider<ImageImportService>((ref) {
  return createImageImportService();
});

final pdfImportServiceProvider = Provider<PdfImportService>((ref) {
  return createPdfImportService();
});
