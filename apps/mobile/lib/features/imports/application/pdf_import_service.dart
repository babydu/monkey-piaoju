class ImportedPdfPage {
  const ImportedPdfPage({
    required this.ticketId,
    required this.pageNumber,
    required this.totalPages,
    required this.imagePath,
    required this.sourcePdfPath,
  });

  final String ticketId;
  final int pageNumber;
  final int totalPages;
  final String imagePath;
  final String sourcePdfPath;
}

abstract class PdfImportService {
  Future<List<ImportedPdfPage>> importPdf({
    required String batchId,
    required String Function() nextTicketId,
  });
}
