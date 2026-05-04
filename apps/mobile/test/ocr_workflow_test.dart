import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/database/app_database_web.dart';
import 'package:ticket_manager_app/features/ocr/application/local_ocr_service.dart';
import 'package:ticket_manager_app/features/ocr/application/local_ocr_service_web.dart';

void main() {
  test('web database persists OCR raw text updates', () async {
    final database = AppDatabaseWeb();
    final ticketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-ocr',
      sourceLabel: '相册',
      imageOriginalPath: '/tmp/example.png',
    );

    final didUpdate = await database.updateTicketOcrRawText(
      ticketId: ticketId,
      ocrRawText: '识别出的 OCR 原始文本',
    );

    expect(didUpdate, isTrue);

    final ticket = await database.getTicketDetail(ticketId);
    expect(ticket, isNotNull);
    expect(ticket!.ocrRawText, '识别出的 OCR 原始文本');
  });

  test('web local OCR service throws unsupported exception', () async {
    final service = WebPaddleOcrService();

    expect(
      () => service.recognizeText(imagePath: '/tmp/example.png'),
      throwsA(
        isA<LocalOcrException>().having(
          (error) => error.message,
          'message',
          contains('Web 预览暂不支持本地 PaddleOCR'),
        ),
      ),
    );
  });
}
