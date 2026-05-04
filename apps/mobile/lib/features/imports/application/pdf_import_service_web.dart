import 'pdf_import_service.dart';

class WebPdfImportService implements PdfImportService {
  @override
  Future<List<ImportedPdfPage>> importPdf({
    required String batchId,
    required String Function() nextTicketId,
  }) async {
    return const <ImportedPdfPage>[];
  }
}

PdfImportService createPlatformPdfImportService() => WebPdfImportService();
