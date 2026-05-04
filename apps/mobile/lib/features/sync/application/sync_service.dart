import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/database/app_database_service.dart';
import '../../../core/database/database_models.dart';
import '../../../core/platform/local_sync_file.dart';
import '../../auth/application/auth_api_client.dart';
import '../../auth/application/auth_state.dart';
import '../../auth/application/member_access.dart';
import 'sync_api_client.dart';

const _metadataPushTaskType = 'metadata_push';
const _ticketImageUploadTaskType = 'ticket_image_upload';

class SyncRunResult {
  const SyncRunResult({
    required this.metadata,
    required this.ticketImages,
  });

  final SyncPushResult metadata;
  final TicketImageSyncResult ticketImages;
}

class TicketImageSyncResult {
  const TicketImageSyncResult({
    required this.totalCandidates,
    required this.uploadedCount,
    required this.failedCount,
    required this.warnings,
  });

  const TicketImageSyncResult.empty()
      : totalCandidates = 0,
        uploadedCount = 0,
        failedCount = 0,
        warnings = const <String>[];

  final int totalCandidates;
  final int uploadedCount;
  final int failedCount;
  final List<String> warnings;
}

class CloudSaveSummary {
  const CloudSaveSummary({
    required this.syncedAt,
    required this.syncMode,
    required this.metadataStage,
    required this.acceptedTickets,
    required this.totalTickets,
    required this.acceptedTags,
    required this.totalTags,
    required this.acceptedCollections,
    required this.totalCollections,
    required this.uploadedImages,
    required this.failedImages,
    required this.warningCount,
    required this.message,
  });

  final String syncedAt;
  final String syncMode;
  final String metadataStage;
  final int acceptedTickets;
  final int totalTickets;
  final int acceptedTags;
  final int totalTags;
  final int acceptedCollections;
  final int totalCollections;
  final int uploadedImages;
  final int failedImages;
  final int warningCount;
  final String message;

  bool get hasUploadedImages => uploadedImages > 0;

  bool get hasMetadataChanges =>
      totalTickets > 0 || totalTags > 0 || totalCollections > 0;

  factory CloudSaveSummary.fromJson(Map<String, dynamic> json) {
    return CloudSaveSummary(
      syncedAt: json['syncedAt']?.toString() ?? '',
      syncMode: json['syncMode']?.toString() ?? 'full',
      metadataStage:
          json['metadataStage']?.toString() ?? 'metadata_snapshot_skipped',
      acceptedTickets: (json['acceptedTickets'] as num?)?.toInt() ?? 0,
      totalTickets: (json['totalTickets'] as num?)?.toInt() ?? 0,
      acceptedTags: (json['acceptedTags'] as num?)?.toInt() ?? 0,
      totalTags: (json['totalTags'] as num?)?.toInt() ?? 0,
      acceptedCollections: (json['acceptedCollections'] as num?)?.toInt() ?? 0,
      totalCollections: (json['totalCollections'] as num?)?.toInt() ?? 0,
      uploadedImages: (json['uploadedImages'] as num?)?.toInt() ?? 0,
      failedImages: (json['failedImages'] as num?)?.toInt() ?? 0,
      warningCount: (json['warningCount'] as num?)?.toInt() ?? 0,
      message: json['message']?.toString() ?? '最近一次云端保存已完成',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'syncedAt': syncedAt,
      'syncMode': syncMode,
      'metadataStage': metadataStage,
      'acceptedTickets': acceptedTickets,
      'totalTickets': totalTickets,
      'acceptedTags': acceptedTags,
      'totalTags': totalTags,
      'acceptedCollections': acceptedCollections,
      'totalCollections': totalCollections,
      'uploadedImages': uploadedImages,
      'failedImages': failedImages,
      'warningCount': warningCount,
      'message': message,
    };
  }
}

class CloudRestorePreparation {
  const CloudRestorePreparation({
    required this.latestSummary,
    required this.hasPendingLocalChanges,
    required this.pendingImageUploads,
  });

  final CloudSaveSummary? latestSummary;
  final bool hasPendingLocalChanges;
  final int pendingImageUploads;

  bool get hasCloudSnapshot => latestSummary != null;

  bool get hasBlockingIssues =>
      !hasCloudSnapshot ||
      hasPendingLocalChanges ||
      pendingImageUploads > 0 ||
      (latestSummary?.failedImages ?? 0) > 0;

  String get latestSyncedAt => latestSummary?.syncedAt ?? '';
}

class CloudRestoreImageCandidate {
  const CloudRestoreImageCandidate({
    required this.ticketId,
    required this.downloadUrl,
    required this.updatedAt,
    required this.snapshot,
  });

  final String ticketId;
  final String downloadUrl;
  final String updatedAt;
  final SyncTicketRecord snapshot;
}

class CloudRestoreDownloadResult {
  const CloudRestoreDownloadResult({
    required this.totalCandidates,
    required this.downloadedCount,
    required this.failedCount,
    required this.downloadedBytes,
    required this.warnings,
  });

  const CloudRestoreDownloadResult.empty()
      : totalCandidates = 0,
        downloadedCount = 0,
        failedCount = 0,
        downloadedBytes = 0,
        warnings = const <String>[];

  final int totalCandidates;
  final int downloadedCount;
  final int failedCount;
  final int downloadedBytes;
  final List<String> warnings;
}

class CloudRestoreDownloadedImage {
  const CloudRestoreDownloadedImage({
    required this.ticketId,
    required this.localPath,
    required this.byteLength,
  });

  final String ticketId;
  final String localPath;
  final int byteLength;
}

class CloudRestoreCacheResult {
  const CloudRestoreCacheResult({
    required this.cacheDirectory,
    required this.totalCandidates,
    required this.downloaded,
    required this.failedCount,
    required this.warnings,
  });

  const CloudRestoreCacheResult.empty({required this.cacheDirectory})
      : totalCandidates = 0,
        downloaded = const <CloudRestoreDownloadedImage>[],
        failedCount = 0,
        warnings = const <String>[];

  final String cacheDirectory;
  final int totalCandidates;
  final List<CloudRestoreDownloadedImage> downloaded;
  final int failedCount;
  final List<String> warnings;
}

class CloudRestoreTicketInput {
  const CloudRestoreTicketInput({
    required this.ticketId,
    required this.title,
    required this.type,
    required this.ticketDate,
    required this.expireDate,
    required this.ocrRawText,
    required this.ocrEditedText,
    required this.aiSummary,
    required this.remark,
    required this.tagIds,
    required this.collectionId,
    required this.isPrivate,
    required this.createdAt,
    required this.updatedAt,
    required this.remoteDownloadUrl,
    required this.cachedImagePath,
  });

  final String ticketId;
  final String title;
  final String type;
  final String? ticketDate;
  final String? expireDate;
  final String ocrRawText;
  final String ocrEditedText;
  final String aiSummary;
  final String remark;
  final List<String> tagIds;
  final String? collectionId;
  final bool isPrivate;
  final String createdAt;
  final String updatedAt;
  final String? remoteDownloadUrl;
  final String? cachedImagePath;
}

class CloudRestoreInputSnapshot {
  const CloudRestoreInputSnapshot({
    required this.syncedAt,
    required this.tickets,
    required this.cachedImageCount,
    required this.failedImageCount,
    required this.warnings,
  });

  final String syncedAt;
  final List<CloudRestoreTicketInput> tickets;
  final int cachedImageCount;
  final int failedImageCount;
  final List<String> warnings;
}

class CloudRestoreApplyResult {
  const CloudRestoreApplyResult({
    required this.totalTickets,
    required this.restoredCount,
    required this.skippedExistingCount,
    required this.warnings,
  });

  final int totalTickets;
  final int restoredCount;
  final int skippedExistingCount;
  final List<String> warnings;
}

abstract class SyncFileAccess {
  const SyncFileAccess();

  Future<bool> exists(String path);

  Future<Uint8List> readAsBytes(String path);

  Future<void> writeAsBytes(String path, Uint8List bytes);

  Future<String> restoreCacheDirectoryPath();

  String basename(String path);
}

class LocalSyncFileAccess extends SyncFileAccess {
  const LocalSyncFileAccess();

  @override
  Future<bool> exists(String path) => localSyncFileExists(path);

  @override
  Future<Uint8List> readAsBytes(String path) => readLocalSyncFileBytes(path);

  @override
  Future<void> writeAsBytes(String path, Uint8List bytes) =>
      writeLocalSyncFileBytes(path, bytes);

  @override
  Future<String> restoreCacheDirectoryPath() =>
      localSyncRestoreCacheDirectoryPath();

  @override
  String basename(String path) => p.basename(path);
}

class SyncService {
  const SyncService({
    required this.database,
    required this.apiClient,
    this.fileAccess = const LocalSyncFileAccess(),
  });

  final AppDatabaseService database;
  final SyncApiClient apiClient;
  final SyncFileAccess fileAccess;

  Future<String?> latestSuccessfulMetadataSyncAt(
      {required String userId}) async {
    final succeededTasks = await _metadataTasksForUser(
      userId: userId,
      status: 'succeeded',
    );
    if (succeededTasks.isEmpty) {
      return null;
    }
    final latestSummary = _resolveCloudSaveSummary(succeededTasks.first);
    final latestSyncedAt = latestSummary?.syncedAt.trim() ?? '';
    return latestSyncedAt.isEmpty
        ? succeededTasks.first.updatedAt
        : latestSyncedAt;
  }

  Future<CloudSaveSummary?> latestSuccessfulCloudSaveSummary({
    required String userId,
  }) async {
    final succeededTasks = await _metadataTasksForUser(
      userId: userId,
      status: 'succeeded',
    );
    for (final task in succeededTasks) {
      final summary = _resolveCloudSaveSummary(task);
      if (summary != null) {
        return summary;
      }
    }
    return null;
  }

  Future<int> pendingTicketImageUploadCount({required String userId}) async {
    final tasks = await _ticketImageTasksForUser(userId: userId);
    return tasks.where((task) => task.status != 'succeeded').length;
  }

  Future<bool> hasPendingCloudSyncChanges({required String userId}) async {
    final pendingMetadataTasks = await _metadataTasksForUser(
      userId: userId,
      excludeStatus: 'succeeded',
    );
    if (pendingMetadataTasks.isNotEmpty) {
      return true;
    }

    final pendingImageTasks = await _ticketImageTasksForUser(
      userId: userId,
      excludeStatus: 'succeeded',
    );
    if (pendingImageTasks.isNotEmpty) {
      return true;
    }

    final latestSuccessfulMetadataTasks = await _metadataTasksForUser(
      userId: userId,
      status: 'succeeded',
    );
    final latestSuccessfulMetadataTask = latestSuccessfulMetadataTasks.isEmpty
        ? null
        : latestSuccessfulMetadataTasks.first;

    final latestSummary = latestSuccessfulMetadataTask == null
        ? null
        : _resolveCloudSaveSummary(latestSuccessfulMetadataTask);

    final lastSyncedAt = latestSummary?.syncedAt.trim().isNotEmpty == true
        ? latestSummary!.syncedAt.trim()
        : latestSuccessfulMetadataTask?.updatedAt;

    final tickets = await database.exportSyncTickets(
      userId: userId,
      updatedAfter: lastSyncedAt,
    );
    final tags = await database.exportSyncTags(
      userId: userId,
      updatedAfter: lastSyncedAt,
    );
    final collections = await database.exportSyncCollections(
      userId: userId,
      updatedAfter: lastSyncedAt,
    );

    return tickets.isNotEmpty || tags.isNotEmpty || collections.isNotEmpty;
  }

  Future<CloudRestorePreparation> buildCloudRestorePreparation({
    required AuthState current,
  }) async {
    final userId = current.userId?.trim();
    if (current.isGuest || userId == null || userId.isEmpty) {
      return const CloudRestorePreparation(
        latestSummary: null,
        hasPendingLocalChanges: false,
        pendingImageUploads: 0,
      );
    }

    final latestSummary =
        await latestSuccessfulCloudSaveSummary(userId: userId);
    final hasPendingLocalChanges =
        await hasPendingCloudSyncChanges(userId: userId);
    final pendingImageUploads =
        await pendingTicketImageUploadCount(userId: userId);

    return CloudRestorePreparation(
      latestSummary: latestSummary,
      hasPendingLocalChanges: hasPendingLocalChanges,
      pendingImageUploads: pendingImageUploads,
    );
  }

  Future<List<CloudRestoreImageCandidate>> collectRestoreImageCandidates({
    required AuthState current,
  }) async {
    final userId = current.userId?.trim();
    if (current.isGuest || userId == null || userId.isEmpty) {
      return const <CloudRestoreImageCandidate>[];
    }

    final snapshot =
        await apiClient.fetchLatestMetadataSnapshot(current: current);
    final candidates = snapshot.tickets
        .where(
          (ticket) =>
              !ticket.isDeleted &&
              (ticket.imageOriginalRemoteDownloadUrl?.trim().isNotEmpty ??
                  false),
        )
        .map(
          (ticket) => CloudRestoreImageCandidate(
            ticketId: ticket.id,
            downloadUrl: ticket.imageOriginalRemoteDownloadUrl!.trim(),
            updatedAt: ticket.updatedAt,
            snapshot: ticket,
          ),
        )
        .toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return candidates;
  }

  Future<CloudRestoreDownloadResult> downloadRestoreImagesPreview({
    required AuthState current,
  }) async {
    final userId = current.userId?.trim();
    if (current.isGuest || userId == null || userId.isEmpty) {
      throw const AuthException('当前仍是游客模式，无法从云端恢复图片');
    }

    final candidates = await collectRestoreImageCandidates(current: current);
    if (candidates.isEmpty) {
      return const CloudRestoreDownloadResult.empty();
    }

    var downloadedCount = 0;
    var failedCount = 0;
    var downloadedBytes = 0;
    final warnings = <String>[];

    for (final candidate in candidates) {
      try {
        final bytes = await apiClient.downloadTicketImage(
          current: current,
          downloadUrl: candidate.downloadUrl,
        );
        downloadedCount += 1;
        downloadedBytes += bytes.length;
      } on Object catch (error) {
        failedCount += 1;
        warnings.add('ticket ${candidate.ticketId}: $error');
      }
    }

    return CloudRestoreDownloadResult(
      totalCandidates: candidates.length,
      downloadedCount: downloadedCount,
      failedCount: failedCount,
      downloadedBytes: downloadedBytes,
      warnings: List<String>.unmodifiable(warnings),
    );
  }

  Future<CloudRestoreCacheResult> cacheRestoreImagesLocally({
    required AuthState current,
  }) async {
    final userId = current.userId?.trim();
    if (current.isGuest || userId == null || userId.isEmpty) {
      throw const AuthException('当前仍是游客模式，无法从云端恢复图片');
    }

    final cacheRoot = await fileAccess.restoreCacheDirectoryPath();
    final cacheDirectory = p.join(cacheRoot, userId);
    final candidates = await collectRestoreImageCandidates(current: current);
    if (candidates.isEmpty) {
      return CloudRestoreCacheResult.empty(cacheDirectory: cacheDirectory);
    }

    final downloaded = <CloudRestoreDownloadedImage>[];
    var failedCount = 0;
    final warnings = <String>[];

    for (final candidate in candidates) {
      try {
        final bytes = await apiClient.downloadTicketImage(
          current: current,
          downloadUrl: candidate.downloadUrl,
        );
        final localPath = p.join(
          cacheDirectory,
          '${candidate.ticketId}_original.bin',
        );
        await fileAccess.writeAsBytes(localPath, bytes);
        downloaded.add(
          CloudRestoreDownloadedImage(
            ticketId: candidate.ticketId,
            localPath: localPath,
            byteLength: bytes.length,
          ),
        );
      } on Object catch (error) {
        failedCount += 1;
        warnings.add('ticket ${candidate.ticketId}: $error');
      }
    }

    return CloudRestoreCacheResult(
      cacheDirectory: cacheDirectory,
      totalCandidates: candidates.length,
      downloaded: List<CloudRestoreDownloadedImage>.unmodifiable(downloaded),
      failedCount: failedCount,
      warnings: List<String>.unmodifiable(warnings),
    );
  }

  Future<CloudRestoreInputSnapshot> buildRestoreInputSnapshot({
    required AuthState current,
  }) async {
    final userId = current.userId?.trim();
    if (current.isGuest || userId == null || userId.isEmpty) {
      throw const AuthException('当前仍是游客模式，无法整理恢复输入快照');
    }

    final latestSummary =
        await latestSuccessfulCloudSaveSummary(userId: userId);
    final snapshot =
        await apiClient.fetchLatestMetadataSnapshot(current: current);
    final cacheResult = await cacheRestoreImagesLocally(current: current);
    final cachedImageMap = {
      for (final item in cacheResult.downloaded) item.ticketId: item.localPath,
    };

    final restorableTickets = snapshot.tickets
        .where((ticket) => !ticket.isDeleted)
        .map(
          (ticket) => CloudRestoreTicketInput(
            ticketId: ticket.id,
            title: ticket.title,
            type: ticket.type,
            ticketDate: ticket.ticketDate,
            expireDate: ticket.expireDate,
            ocrRawText: ticket.ocrRawText,
            ocrEditedText: ticket.ocrEditedText,
            aiSummary: ticket.aiSummary,
            remark: ticket.remark,
            tagIds: List<String>.unmodifiable(ticket.tagIds),
            collectionId: ticket.collectionId,
            isPrivate: ticket.isPrivate,
            createdAt: ticket.createdAt,
            updatedAt: ticket.updatedAt,
            remoteDownloadUrl: ticket.imageOriginalRemoteDownloadUrl,
            cachedImagePath: cachedImageMap[ticket.id],
          ),
        )
        .toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return CloudRestoreInputSnapshot(
      syncedAt: snapshot.syncedAt.trim().isNotEmpty
          ? snapshot.syncedAt
          : (latestSummary?.syncedAt ?? ''),
      tickets: List<CloudRestoreTicketInput>.unmodifiable(restorableTickets),
      cachedImageCount: cacheResult.downloaded.length,
      failedImageCount: cacheResult.failedCount,
      warnings: List<String>.unmodifiable(cacheResult.warnings),
    );
  }

  Future<CloudRestoreApplyResult> restoreMissingTicketsFromSnapshot({
    required AuthState current,
  }) async {
    final userId = current.userId?.trim();
    if (current.isGuest || userId == null || userId.isEmpty) {
      throw const AuthException('当前仍是游客模式，无法执行云端恢复');
    }

    final snapshot = await buildRestoreInputSnapshot(current: current);
    var restoredCount = 0;
    var skippedExistingCount = 0;
    final warnings = <String>[...snapshot.warnings];

    for (final ticket in snapshot.tickets) {
      final restored = await database.restoreMissingSyncTicket(
        ticket: RestorableTicketRecord(
          id: ticket.ticketId,
          userId: userId,
          title: ticket.title,
          type: ticket.type,
          ticketDate: ticket.ticketDate,
          expireDate: ticket.expireDate,
          ocrRawText: ticket.ocrRawText,
          ocrEditedText: ticket.ocrEditedText,
          aiSummary: ticket.aiSummary,
          remark: ticket.remark,
          tagIds: ticket.tagIds,
          collectionId: ticket.collectionId,
          isPrivate: ticket.isPrivate,
          createdAt: ticket.createdAt,
          updatedAt: ticket.updatedAt,
          imageOriginalPath: ticket.cachedImagePath,
          imageOriginalRemoteDownloadUrl: ticket.remoteDownloadUrl,
          imageOriginalUploadedAt:
              snapshot.syncedAt.trim().isEmpty ? null : snapshot.syncedAt,
        ),
      );
      if (restored) {
        restoredCount += 1;
      } else {
        skippedExistingCount += 1;
      }
    }

    return CloudRestoreApplyResult(
      totalTickets: snapshot.tickets.length,
      restoredCount: restoredCount,
      skippedExistingCount: skippedExistingCount,
      warnings: List<String>.unmodifiable(warnings),
    );
  }

  Future<bool> shouldPushMetadataSnapshot({required AuthState current}) async {
    final memberAccess = MemberAccess(current);
    if (!memberAccess.canAccess(MemberCapability.cloudSync)) {
      return false;
    }

    final userId = current.userId?.trim();
    if (userId == null || userId.isEmpty) {
      return false;
    }

    return database.hasPendingCloudSyncChanges(userId: userId);
  }

  Future<SyncRunResult> pushMetadataSnapshot(
      {required AuthState current}) async {
    final memberAccess = MemberAccess(current);
    if (!memberAccess.canAccess(MemberCapability.cloudSync)) {
      throw AuthException(memberAccess.lockMessage(MemberCapability.cloudSync));
    }

    final userId = current.userId?.trim();
    if (userId == null || userId.isEmpty) {
      throw const AuthException('当前账号缺少用户标识，无法更新云端内容');
    }

    await database.enqueueSyncTask(
      type: _metadataPushTaskType,
      payload: jsonEncode({'userId': userId}),
    );

    final runnableTasks = await database.getRunnableSyncTasks(
      beforeOrAt: DateTime.now(),
      type: _metadataPushTaskType,
      limit: 20,
    );
    if (runnableTasks.isEmpty) {
      throw const AuthException('当前没有可执行的同步任务');
    }

    final task = runnableTasks.firstWhere(
      (task) =>
          _resolveTaskUserId(task: task, fallbackUserId: userId) == userId,
      orElse: () => throw const AuthException('当前没有属于当前账号的可执行同步任务，请重新登录后重试'),
    );
    final taskUserId = _resolveTaskUserId(task: task, fallbackUserId: userId);
    if (taskUserId != userId) {
      throw const AuthException('当前登录账号与待同步任务归属不一致，请重新登录后重试');
    }

    await database.markSyncTaskRunning(taskId: task.id);

    try {
      final initialDelta = await _buildMetadataDelta(userId: taskUserId);
      var result = initialDelta.hasChanges
          ? await _pushCurrentMetadataSnapshot(
              current: current,
              delta: initialDelta,
            )
          : const SyncPushResult(
              success: true,
              stage: 'metadata_snapshot_skipped',
              syncedAt: '',
              acceptedTickets: 0,
              acceptedTags: 0,
              acceptedCollections: 0,
              totalTickets: 0,
              totalTags: 0,
              totalCollections: 0,
              warnings: <String>[],
              message: '当前没有新的内容需要保存到云端',
            );
      final latestSyncedAtForRun = result.syncedAt.trim().isEmpty
          ? initialDelta.baseSyncedAt
          : result.syncedAt.trim();
      final ticketImages = await _pushTicketImages(
        current: current,
        userId: taskUserId,
      );
      if (ticketImages.uploadedCount > 0) {
        final uploadedDelta = await _buildMetadataDelta(
          userId: taskUserId,
          baseSyncedAtOverride: latestSyncedAtForRun,
        );
        if (uploadedDelta.hasChanges) {
          result = await _pushCurrentMetadataSnapshot(
            current: current,
            delta: uploadedDelta,
          );
        }
      }
      await database.markSyncTaskSucceeded(
        taskId: task.id,
        payload: _buildMetadataTaskPayload(
          userId: taskUserId,
          summary: _buildCloudSaveSummary(
            result: result,
            ticketImages: ticketImages,
            baseSyncedAt: initialDelta.baseSyncedAt,
          ),
        ),
      );
      return SyncRunResult(metadata: result, ticketImages: ticketImages);
    } on Object catch (error) {
      await database.markSyncTaskFailed(
        taskId: task.id,
        errorMessage: error.toString(),
        nextRetryAt: _nextRetryAt(task.attemptCount + 1),
      );
      rethrow;
    }
  }

  Future<TicketImageSyncResult> _pushTicketImages({
    required AuthState current,
    required String userId,
  }) async {
    final tickets = await database.exportSyncTickets(userId: userId);
    final existingTasks =
        await database.getSyncTasks(type: _ticketImageUploadTaskType);
    final pendingKeys = existingTasks
        .where((task) => task.status != 'succeeded')
        .map(_resolveTicketImageTask)
        .whereType<_TicketImageTaskPayload>()
        .map((task) => '${task.ticketId}|${task.filePath}')
        .toSet();
    final candidates = tickets
        .where((ticket) =>
            ticket.imageOriginalPath != null &&
            ticket.imageOriginalPath!.trim().isNotEmpty &&
            (ticket.imageOriginalUploadedAt == null ||
                ticket.imageOriginalUploadedAt!.trim().isEmpty))
        .toList(growable: false);
    if (candidates.isEmpty) {
      return const TicketImageSyncResult.empty();
    }

    for (final ticket in candidates) {
      final filePath = ticket.imageOriginalPath!.trim();
      final dedupeKey = '${ticket.id}|$filePath';
      if (pendingKeys.contains(dedupeKey)) {
        continue;
      }
      await database.enqueueSyncTask(
        type: _ticketImageUploadTaskType,
        payload: jsonEncode({
          'userId': userId,
          'ticketId': ticket.id,
          'filePath': filePath,
        }),
      );
      pendingKeys.add(dedupeKey);
    }

    final tasks = await database.getRunnableSyncTasks(
      beforeOrAt: DateTime.now(),
      type: _ticketImageUploadTaskType,
      limit: candidates.length,
    );
    var uploadedCount = 0;
    var failedCount = 0;
    final warnings = <String>[];

    for (final task in tasks) {
      final payload = _resolveTicketImageTask(task);
      if (payload == null) {
        failedCount += 1;
        const message = '票据图片同步任务缺少有效载荷，已跳过';
        warnings.add(message);
        await database.markSyncTaskFailed(
          taskId: task.id,
          errorMessage: message,
          nextRetryAt: _nextRetryAt(task.attemptCount + 1),
        );
        continue;
      }

      await database.markSyncTaskRunning(taskId: task.id);
      try {
        if (payload.userId != userId) {
          throw const AuthException('票据图片同步任务归属与当前账号不一致');
        }
        if (!await fileAccess.exists(payload.filePath)) {
          throw AuthException('本地票据图片不存在：${payload.filePath}');
        }

        final bytes = await fileAccess.readAsBytes(payload.filePath);
        final fileName = fileAccess.basename(payload.filePath);
        if (fileName.trim().isEmpty) {
          throw AuthException('本地票据图片文件名无效：${payload.filePath}');
        }

        final upload = await apiClient.uploadTicketImage(
          current: current,
          ticketId: payload.ticketId,
          filePath: payload.filePath,
          bytes: bytes,
        );
        final marked = await database.markTicketImageUploaded(
          ticketId: payload.ticketId,
          objectKey: upload.objectKey,
          downloadUrl: upload.downloadUrl,
        );
        if (!marked) {
          throw const AuthException('票据图片上传成功，但本地状态写回失败');
        }
        await database.markSyncTaskSucceeded(
          taskId: task.id,
          payload: task.payload,
        );
        uploadedCount += 1;
      } on Object catch (error) {
        failedCount += 1;
        warnings.add(error.toString());
        await database.markSyncTaskFailed(
          taskId: task.id,
          errorMessage: error.toString(),
          nextRetryAt: _nextRetryAt(task.attemptCount + 1),
        );
      }
    }

    return TicketImageSyncResult(
      totalCandidates: candidates.length,
      uploadedCount: uploadedCount,
      failedCount: failedCount,
      warnings: List<String>.unmodifiable(warnings),
    );
  }

  Future<_MetadataDelta> _buildMetadataDelta({
    required String userId,
    String? baseSyncedAtOverride,
  }) async {
    final lastSyncedAt = baseSyncedAtOverride ??
        await latestSuccessfulMetadataSyncAt(userId: userId);
    final exportedTickets = await database.exportSyncTickets(
      userId: userId,
      updatedAfter: lastSyncedAt,
    );
    final tickets = await _withImageByteSizes(exportedTickets);
    final tags = await database.exportSyncTags(
      userId: userId,
      updatedAfter: lastSyncedAt,
    );
    final collections = await database.exportSyncCollections(
      userId: userId,
      updatedAfter: lastSyncedAt,
    );

    return _MetadataDelta(
      tickets: tickets,
      tags: tags,
      collections: collections,
      baseSyncedAt: lastSyncedAt,
    );
  }

  Future<List<SyncTicketRecord>> _withImageByteSizes(
    List<SyncTicketRecord> tickets,
  ) async {
    final enriched = <SyncTicketRecord>[];
    for (final ticket in tickets) {
      enriched.add(
        SyncTicketRecord(
          id: ticket.id,
          userId: ticket.userId,
          title: ticket.title,
          type: ticket.type,
          ticketDate: ticket.ticketDate,
          expireDate: ticket.expireDate,
          ocrRawText: ticket.ocrRawText,
          ocrEditedText: ticket.ocrEditedText,
          aiSummary: ticket.aiSummary,
          remark: ticket.remark,
          tagIds: ticket.tagIds,
          collectionId: ticket.collectionId,
          isPrivate: ticket.isPrivate,
          isDeleted: ticket.isDeleted,
          deletedAt: ticket.deletedAt,
          createdAt: ticket.createdAt,
          updatedAt: ticket.updatedAt,
          imageOriginalPath: ticket.imageOriginalPath,
          imageOriginalRemoteObjectKey: ticket.imageOriginalRemoteObjectKey,
          imageOriginalRemoteDownloadUrl: ticket.imageOriginalRemoteDownloadUrl,
          imageOriginalUploadedAt: ticket.imageOriginalUploadedAt,
          imageOriginalByteSize: await _resolveImageByteSize(ticket),
          imageCorrectedPath: ticket.imageCorrectedPath,
        ),
      );
    }
    return List<SyncTicketRecord>.unmodifiable(enriched);
  }

  Future<int?> _resolveImageByteSize(SyncTicketRecord ticket) async {
    final imagePath = ticket.imageOriginalPath?.trim();
    if (imagePath == null || imagePath.isEmpty) {
      return ticket.imageOriginalByteSize;
    }
    if (!await fileAccess.exists(imagePath)) {
      return ticket.imageOriginalByteSize;
    }
    final bytes = await fileAccess.readAsBytes(imagePath);
    return bytes.lengthInBytes;
  }

  Future<SyncPushResult> _pushCurrentMetadataSnapshot({
    required AuthState current,
    required _MetadataDelta delta,
  }) async {
    final syncMode = delta.baseSyncedAt == null ? 'full' : 'incremental';

    return apiClient.pushMetadataSnapshot(
      current: current,
      tickets: delta.tickets,
      tags: delta.tags,
      collections: delta.collections,
      syncMode: syncMode,
      baseSyncedAt: delta.baseSyncedAt,
    );
  }

  String _resolveTaskUserId({
    required SyncTaskRecord task,
    required String fallbackUserId,
  }) {
    final payload = task.payload;
    if (payload == null || payload.isEmpty) {
      return fallbackUserId;
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        final userId = decoded['userId']?.toString().trim();
        if (userId != null && userId.isNotEmpty) {
          return userId;
        }
      } else if (decoded is Map) {
        final userId = decoded['userId']?.toString().trim();
        if (userId != null && userId.isNotEmpty) {
          return userId;
        }
      }
    } catch (_) {
      return fallbackUserId;
    }

    return fallbackUserId;
  }

  String _buildMetadataTaskPayload({
    required String userId,
    CloudSaveSummary? summary,
  }) {
    return jsonEncode({
      'userId': userId,
      if (summary != null) 'summary': summary.toJson(),
    });
  }

  CloudSaveSummary _buildCloudSaveSummary({
    required SyncPushResult result,
    required TicketImageSyncResult ticketImages,
    required String? baseSyncedAt,
  }) {
    return CloudSaveSummary(
      syncedAt: result.syncedAt.trim().isEmpty
          ? (baseSyncedAt ?? '')
          : result.syncedAt.trim(),
      syncMode: baseSyncedAt == null ? 'full' : 'incremental',
      metadataStage: result.stage,
      acceptedTickets: result.acceptedTickets,
      totalTickets: result.totalTickets,
      acceptedTags: result.acceptedTags,
      totalTags: result.totalTags,
      acceptedCollections: result.acceptedCollections,
      totalCollections: result.totalCollections,
      uploadedImages: ticketImages.uploadedCount,
      failedImages: ticketImages.failedCount,
      warningCount: result.warnings.length + ticketImages.warnings.length,
      message: result.message,
    );
  }

  CloudSaveSummary? _resolveCloudSaveSummary(SyncTaskRecord task) {
    final payload = task.payload;
    if (payload == null || payload.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        final summary = decoded['summary'];
        if (summary is Map<String, dynamic>) {
          return CloudSaveSummary.fromJson(summary);
        }
        if (summary is Map) {
          return CloudSaveSummary.fromJson(
            summary.map((key, value) => MapEntry(key.toString(), value)),
          );
        }
      } else if (decoded is Map) {
        final summary = decoded['summary'];
        if (summary is Map) {
          return CloudSaveSummary.fromJson(
            summary.map((key, value) => MapEntry(key.toString(), value)),
          );
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  DateTime _nextRetryAt(int attemptCount) {
    final minutes = switch (attemptCount) {
      <= 1 => 1,
      2 => 2,
      3 => 5,
      4 => 10,
      _ => 15,
    };
    return DateTime.now().add(Duration(minutes: minutes));
  }

  Future<List<SyncTaskRecord>> _metadataTasksForUser({
    required String userId,
    String? status,
    String? excludeStatus,
  }) async {
    final tasks = await database.getSyncTasks(type: _metadataPushTaskType);
    return _scopeTasksByUser(
      tasks: tasks,
      userId: userId,
      status: status,
      excludeStatus: excludeStatus,
    );
  }

  Future<List<SyncTaskRecord>> _ticketImageTasksForUser({
    required String userId,
    String? status,
    String? excludeStatus,
  }) async {
    final tasks = await database.getSyncTasks(type: _ticketImageUploadTaskType);
    return _scopeTasksByUser(
      tasks: tasks,
      userId: userId,
      status: status,
      excludeStatus: excludeStatus,
    );
  }

  List<SyncTaskRecord> _scopeTasksByUser({
    required List<SyncTaskRecord> tasks,
    required String userId,
    String? status,
    String? excludeStatus,
  }) {
    final filtered = tasks.where((task) {
      if (_resolveTaskUserId(task: task, fallbackUserId: userId) != userId) {
        return false;
      }
      if (status != null && task.status != status) {
        return false;
      }
      if (excludeStatus != null && task.status == excludeStatus) {
        return false;
      }
      return true;
    }).toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered;
  }
}

class _MetadataDelta {
  const _MetadataDelta({
    required this.tickets,
    required this.tags,
    required this.collections,
    required this.baseSyncedAt,
  });

  final List<SyncTicketRecord> tickets;
  final List<SyncTagRecord> tags;
  final List<SyncCollectionRecord> collections;
  final String? baseSyncedAt;

  bool get hasChanges =>
      tickets.isNotEmpty || tags.isNotEmpty || collections.isNotEmpty;
}

class _TicketImageTaskPayload {
  const _TicketImageTaskPayload({
    required this.userId,
    required this.ticketId,
    required this.filePath,
  });

  final String userId;
  final String ticketId;
  final String filePath;
}

_TicketImageTaskPayload? _resolveTicketImageTask(SyncTaskRecord task) {
  final payload = task.payload;
  if (payload == null || payload.isEmpty) {
    return null;
  }

  try {
    final decoded = jsonDecode(payload);
    final map = decoded is Map<String, dynamic>
        ? decoded
        : decoded is Map
            ? decoded.map(
                (key, value) => MapEntry(key.toString(), value),
              )
            : null;
    if (map == null) {
      return null;
    }
    final userId = map['userId']?.toString().trim() ?? '';
    final ticketId = map['ticketId']?.toString().trim() ?? '';
    final filePath = map['filePath']?.toString().trim() ?? '';
    if (userId.isEmpty || ticketId.isEmpty || filePath.isEmpty) {
      return null;
    }
    return _TicketImageTaskPayload(
      userId: userId,
      ticketId: ticketId,
      filePath: filePath,
    );
  } catch (_) {
    return null;
  }
}
