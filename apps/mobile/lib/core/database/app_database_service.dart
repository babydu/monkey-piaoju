import 'database_models.dart';

abstract class AppDatabaseService {
  String newTicketId();

  Future<void> seedDemoDataIfEmpty();

  Future<List<AppTag>> getAllTags({String? userId});

  Future<List<TicketCollection>> getAllCollections({String? userId});

  Future<List<TicketCardRecord>> getHomeTickets({String? userId});

  Future<List<SyncTicketRecord>> exportSyncTickets({
    required String userId,
    String? updatedAfter,
  });

  Future<List<SyncTagRecord>> exportSyncTags({
    required String userId,
    String? updatedAfter,
  });

  Future<List<SyncCollectionRecord>> exportSyncCollections(
      {required String userId, String? updatedAfter});

  Future<List<SyncTaskRecord>> getSyncTasks({String? type});

  Future<bool> hasPendingCloudSyncChanges({required String userId});

  Future<String> enqueueSyncTask({required String type, String? payload});

  Future<List<SyncTaskRecord>> getRunnableSyncTasks({
    required DateTime beforeOrAt,
    String? type,
    int limit = 10,
  });

  Future<void> markSyncTaskRunning({required String taskId});

  Future<void> markSyncTaskSucceeded({required String taskId, String? payload});

  Future<void> markSyncTaskFailed({
    required String taskId,
    required String errorMessage,
    required DateTime nextRetryAt,
  });

  Future<bool> markTicketImageUploaded({
    required String ticketId,
    required String objectKey,
    required String downloadUrl,
  });

  Future<bool> restoreMissingSyncTicket({
    required RestorableTicketRecord ticket,
  });

  Future<List<TicketCardRecord>> searchTickets({
    required String query,
    String? userId,
  });

  Future<List<TrashTicketRecord>> getDeletedTickets({String? userId});

  Future<String> createDraftTicket({
    required String sourceLabel,
    String? userId,
  });

  Future<String> createDraftTicketWithImage({
    String? ticketId,
    required String sourceLabel,
    required String? imageOriginalPath,
    String? userId,
  });

  Future<TicketDetailRecord?> getTicketDetail(
    String ticketId, {
    String? userId,
  });

  Future<bool> updateTicketDraft({
    required String ticketId,
    String? userId,
    required String title,
    required String ocrEditedText,
    required String remark,
  });

  Future<bool> updateTicketOcrRawText({
    required String ticketId,
    String? userId,
    required String ocrRawText,
  });

  Future<bool> updateTicketAiSummary({
    required String ticketId,
    String? userId,
    required String aiSummary,
  });

  Future<bool> softDeleteTicket({
    required String ticketId,
    String? userId,
  });

  Future<bool> restoreTicket({
    required String ticketId,
    String? userId,
  });

  Future<void> bindGuestDataToUser({required String userId});

  Future<void> close();
}
