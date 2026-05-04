import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

import 'import_file_namer.dart';
import 'pdf_import_service.dart';

class NativePdfImportService implements PdfImportService {
  @override
  Future<List<ImportedPdfPage>> importPdf({
    required String batchId,
    required String Function() nextTicketId,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (result == null || result.files.isEmpty) {
      return const <ImportedPdfPage>[];
    }

    final pickedPath = result.files.single.path;
    if (pickedPath == null || pickedPath.isEmpty) {
      return const <ImportedPdfPage>[];
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final pdfDirectory = Directory(
      p.join(documentsDirectory.path, 'ticket_pdfs'),
    );
    final imageDirectory = Directory(
      p.join(documentsDirectory.path, 'ticket_images'),
    );
    if (!pdfDirectory.existsSync()) {
      await pdfDirectory.create(recursive: true);
    }
    if (!imageDirectory.existsSync()) {
      await imageDirectory.create(recursive: true);
    }

    final sourceExtension = p.extension(pickedPath).toLowerCase();
    final storedPdfPath = p.join(
      pdfDirectory.path,
      buildPdfSourceFileName(batchId, sourceExtension),
    );
    await File(pickedPath).copy(storedPdfPath);

    final document = await PdfDocument.openFile(storedPdfPath);
    final importedPages = <ImportedPdfPage>[];

    try {
      for (var pageNumber = 1;
          pageNumber <= document.pagesCount;
          pageNumber++) {
        final ticketId = nextTicketId();
        final page = await document.getPage(pageNumber);
        try {
          final renderedPage = await page.render(
            width: page.width * 2,
            height: page.height * 2,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );
          if (renderedPage == null) {
            continue;
          }

          final pageImagePath = p.join(
            imageDirectory.path,
            buildPdfPageImageFileName(ticketId, pageNumber),
          );
          await File(pageImagePath)
              .writeAsBytes(renderedPage.bytes, flush: true);

          importedPages.add(
            ImportedPdfPage(
              ticketId: ticketId,
              pageNumber: pageNumber,
              totalPages: document.pagesCount,
              imagePath: pageImagePath,
              sourcePdfPath: storedPdfPath,
            ),
          );
        } finally {
          await page.close();
        }
      }
    } finally {
      await document.close();
    }

    return importedPages;
  }
}

PdfImportService createPlatformPdfImportService() => NativePdfImportService();
