import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/features/imports/application/import_file_namer.dart';
import 'package:ticket_manager_app/features/imports/application/import_flow_state.dart';

void main() {
  group('import file namer', () {
    test('builds original image file name with normalized extension', () {
      expect(
        buildOriginalImageFileName('ticket-1', 'JPG'),
        'ticket-1_original.jpg',
      );
      expect(
        buildOriginalImageFileName('ticket-1', '.png'),
        'ticket-1_original.png',
      );
      expect(
        buildOriginalImageFileName('ticket-1', ''),
        'ticket-1_original.jpg',
      );
    });

    test('builds pdf source and page image file names', () {
      expect(buildPdfSourceFileName('batch-1', ''), 'batch-1_source.pdf');
      expect(
        buildPdfPageImageFileName('ticket-2', 7),
        'ticket-2_page_007.png',
      );
    });
  });

  group('import flow machine', () {
    test('transitions from selection to completed state', () {
      const idle = ImportFlowMachine.idle();

      final selecting = idle.begin(ImportSourceType.pdf);
      expect(selecting.state.step, ImportFlowStep.selectingInput);
      expect(selecting.state.isBusy, isTrue);
      expect(selecting.state.source, ImportSourceType.pdf);

      final persisted = selecting.filesPersisted(itemCount: 3);
      expect(persisted.state.step, ImportFlowStep.persistingFiles);
      expect(persisted.state.generatedDraftCount, 3);

      final creating = persisted.creatingDrafts(fileCount: 3);
      expect(creating.state.step, ImportFlowStep.creatingDrafts);
      expect(creating.state.isBusy, isTrue);

      final completed = creating.draftsCreated(draftCount: 3);
      expect(completed.state.step, ImportFlowStep.completed);
      expect(completed.state.generatedDraftCount, 3);
      expect(completed.state.isBusy, isFalse);
    });

    test('captures failure and can reset', () {
      final failed = const ImportFlowMachine.idle()
          .begin(ImportSourceType.camera)
          .fail('camera failed');

      expect(failed.state.step, ImportFlowStep.failed);
      expect(failed.state.errorMessage, 'camera failed');
      expect(failed.state.isBusy, isFalse);

      final reset = failed.reset();
      expect(reset.state.step, ImportFlowStep.idle);
      expect(reset.state.generatedDraftCount, 0);
      expect(reset.state.source, isNull);
    });
  });
}
