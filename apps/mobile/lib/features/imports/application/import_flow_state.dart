enum ImportSourceType { camera, gallery, pdf }

enum ImportFlowStep {
  idle,
  selectingInput,
  persistingFiles,
  creatingDrafts,
  completed,
  failed,
}

class ImportFlowState {
  const ImportFlowState({
    required this.step,
    this.source,
    this.generatedDraftCount = 0,
    this.errorMessage,
  });

  const ImportFlowState.idle() : this(step: ImportFlowStep.idle);

  final ImportFlowStep step;
  final ImportSourceType? source;
  final int generatedDraftCount;
  final String? errorMessage;

  bool get isBusy =>
      step == ImportFlowStep.selectingInput ||
      step == ImportFlowStep.persistingFiles ||
      step == ImportFlowStep.creatingDrafts;
}

class ImportFlowMachine {
  const ImportFlowMachine(this.state);

  const ImportFlowMachine.idle() : state = const ImportFlowState.idle();

  final ImportFlowState state;

  ImportFlowMachine begin(ImportSourceType source) {
    return ImportFlowMachine(
      ImportFlowState(step: ImportFlowStep.selectingInput, source: source),
    );
  }

  ImportFlowMachine filesPersisted({required int itemCount}) {
    return ImportFlowMachine(
      ImportFlowState(
        step: ImportFlowStep.persistingFiles,
        source: state.source,
        generatedDraftCount: itemCount,
      ),
    );
  }

  ImportFlowMachine creatingDrafts({required int fileCount}) {
    return ImportFlowMachine(
      ImportFlowState(
        step: ImportFlowStep.creatingDrafts,
        source: state.source,
        generatedDraftCount: fileCount,
      ),
    );
  }

  ImportFlowMachine draftsCreated({required int draftCount}) {
    return ImportFlowMachine(
      ImportFlowState(
        step: ImportFlowStep.completed,
        source: state.source,
        generatedDraftCount: draftCount,
      ),
    );
  }

  ImportFlowMachine fail(String message) {
    return ImportFlowMachine(
      ImportFlowState(
        step: ImportFlowStep.failed,
        source: state.source,
        generatedDraftCount: state.generatedDraftCount,
        errorMessage: message,
      ),
    );
  }

  ImportFlowMachine reset() => const ImportFlowMachine.idle();
}
