import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'app_database_service.dart';
import 'database_models.dart';

const _noDeletedAtChange = Object();

class AppDatabaseWeb implements AppDatabaseService {
  final _uuid = const Uuid();
  final Map<String, _WebTicket> _tickets = <String, _WebTicket>{};
  final Map<String, _WebTag> _tags = <String, _WebTag>{};
  final Map<String, _WebCollection> _collections = <String, _WebCollection>{};
  final Map<String, SyncTaskRecord> _syncTasks = <String, SyncTaskRecord>{};

  @override
  String newTicketId() => _uuid.v4();

  @override
  Future<void> seedDemoDataIfEmpty() async {
    if (_tickets.isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    _tags
      ..clear()
      ..addAll({
        'tag-business': _WebTag(
          id: 'tag-business',
          userId: null,
          name: '差旅',
          color: '#0D9488',
          createdAt: _iso(now.subtract(const Duration(days: 8))),
        ),
        'tag-reimburse': _WebTag(
          id: 'tag-reimburse',
          userId: null,
          name: '报销',
          color: '#F97316',
          createdAt: _iso(now.subtract(const Duration(days: 7))),
        ),
        'tag-family': _WebTag(
          id: 'tag-family',
          userId: null,
          name: '家庭',
          color: '#14B8A6',
          createdAt: _iso(now.subtract(const Duration(days: 6))),
        ),
      });
    _collections
      ..clear()
      ..addAll({
        'collection-business': _WebCollection(
          id: 'collection-business',
          userId: null,
          name: '差旅',
          createdAt: _iso(now.subtract(const Duration(days: 8))),
        ),
        'collection-home': _WebCollection(
          id: 'collection-home',
          userId: null,
          name: '家庭',
          createdAt: _iso(now.subtract(const Duration(days: 7))),
        ),
        'collection-work': _WebCollection(
          id: 'collection-work',
          userId: null,
          name: '工作',
          createdAt: _iso(now.subtract(const Duration(days: 6))),
        ),
      });

    final demoTickets = <_WebTicket>[
      _WebTicket(
        id: newTicketId(),
        title: '上海出差电子行程单',
        type: '机票',
        ticketDate: '2026-04-18',
        ocrRawText: '上海虹桥到深圳宝安，票号已识别。',
        ocrEditedText: '上海虹桥到深圳宝安，票号已识别。',
        aiSummary: '包含去程航班、票号与报销所需金额信息。',
        remark: '导入来源：演示数据',
        tagIds: const ['tag-business', 'tag-reimburse'],
        collectionId: 'collection-business',
        createdAt: _iso(now.subtract(const Duration(days: 2))),
        updatedAt: _iso(now.subtract(const Duration(hours: 3))),
      ),
      _WebTicket(
        id: newTicketId(),
        title: '门诊收费票据',
        type: '医疗票据',
        ticketDate: '2026-04-16',
        ocrRawText: '门诊收费金额与科室信息已识别。',
        ocrEditedText: '门诊收费金额与科室信息已识别。',
        aiSummary: '隐私票据，包含就诊科室与支付金额。',
        remark: '导入来源：演示数据',
        tagIds: const ['tag-family'],
        collectionId: 'collection-home',
        isPrivate: true,
        createdAt: _iso(now.subtract(const Duration(days: 4))),
        updatedAt: _iso(now.subtract(const Duration(days: 1))),
      ),
      _WebTicket(
        id: newTicketId(),
        title: '酒店住宿发票',
        type: '发票',
        ticketDate: '2026-04-12',
        ocrRawText: '住宿费、税额和开票信息已识别。',
        ocrEditedText: '住宿费、税额和开票信息已识别。',
        aiSummary: '住宿费与税额已自动识别，可继续做 AI 整理。',
        remark: '导入来源：演示数据',
        tagIds: const ['tag-business'],
        collectionId: 'collection-business',
        createdAt: _iso(now.subtract(const Duration(days: 8))),
        updatedAt: _iso(now.subtract(const Duration(days: 3))),
      ),
    ];

    for (final ticket in demoTickets) {
      _tickets[ticket.id] = ticket;
    }
  }

  @override
  Future<List<AppTag>> getAllTags({String? userId}) async =>
      List<AppTag>.unmodifiable(_tags.values
          .where((tag) => _matchesUserScope(tag.userId, userId))
          .map((tag) => AppTag(id: tag.id, name: tag.name, color: tag.color))
          .toList(growable: false));

  @override
  Future<List<TicketCollection>> getAllCollections({String? userId}) async =>
      List<TicketCollection>.unmodifiable(_collections.values
          .where((collection) => _matchesUserScope(collection.userId, userId))
          .map((collection) =>
              TicketCollection(id: collection.id, name: collection.name))
          .toList(growable: false));

  @override
  Future<List<TicketCardRecord>> getHomeTickets({String? userId}) async {
    final collectionMap = {
      for (final item in _collections.values
          .where((collection) => _matchesUserScope(collection.userId, userId)))
        item.id: item.name,
    };
    final tagMap = {
      for (final item
          in _tags.values.where((tag) => _matchesUserScope(tag.userId, userId)))
        item.id: item.name,
    };
    final items = _tickets.values
        .where((ticket) => !ticket.isDeleted)
        .where((ticket) => _matchesUserScope(ticket.userId, userId))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return items
        .map((ticket) => _mapTicketCardRecord(ticket, tagMap, collectionMap))
        .toList(growable: false);
  }

  @override
  Future<List<SyncTicketRecord>> exportSyncTickets({
    required String userId,
    String? updatedAfter,
  }) async {
    final items = _tickets.values
        .where((ticket) => ticket.userId == userId)
        .where(
          (ticket) =>
              updatedAfter == null ||
              updatedAfter.isEmpty ||
              ticket.updatedAt.compareTo(updatedAfter) > 0,
        )
        .toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items
        .map(
          (ticket) => SyncTicketRecord(
            id: ticket.id,
            userId: (ticket.userId == null || ticket.userId!.isEmpty)
                ? userId
                : ticket.userId,
            title: ticket.title,
            type: ticket.type,
            ticketDate: ticket.ticketDate,
            expireDate: ticket.expireDate,
            ocrRawText: ticket.ocrRawText,
            ocrEditedText: ticket.ocrEditedText,
            aiSummary: ticket.aiSummary,
            remark: ticket.remark,
            tagIds: List<String>.from(ticket.tagIds),
            collectionId: ticket.collectionId,
            isPrivate: ticket.isPrivate,
            isDeleted: ticket.isDeleted,
            deletedAt: ticket.deletedAt,
            createdAt: ticket.createdAt,
            updatedAt: ticket.updatedAt,
            imageOriginalPath: ticket.imageOriginalPath,
            imageOriginalRemoteObjectKey: ticket.imageOriginalRemoteObjectKey,
            imageOriginalRemoteDownloadUrl:
                ticket.imageOriginalRemoteDownloadUrl,
            imageOriginalUploadedAt: ticket.imageOriginalUploadedAt,
            imageOriginalByteSize: null,
            imageCorrectedPath: null,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<SyncTaskRecord>> getSyncTasks({String? type}) async {
    final items = _syncTasks.values
        .where((task) => type == null || type.isEmpty || task.type == type)
        .toList(growable: false)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  @override
  Future<bool> hasPendingCloudSyncChanges({required String userId}) async {
    final scopedSyncTasks = _syncTasks.values
        .where(
          (task) =>
              _syncTaskUserId(task) == userId &&
              (task.type == 'metadata_push' ||
                  task.type == 'ticket_image_upload'),
        )
        .toList(growable: false);
    final pendingTask =
        scopedSyncTasks.any((task) => task.status != 'succeeded');
    if (pendingTask) {
      return true;
    }

    final latestSuccessfulMetadataTask = scopedSyncTasks
        .where(
          (task) => task.type == 'metadata_push' && task.status == 'succeeded',
        )
        .toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final scopedTickets = _tickets.values
        .where((ticket) => ticket.userId == userId)
        .toList(growable: false);
    final scopedTags = _tags.values
        .where((tag) => tag.userId == userId)
        .toList(growable: false);
    final scopedCollections = _collections.values
        .where((collection) => collection.userId == userId)
        .toList(growable: false);

    if (latestSuccessfulMetadataTask.isEmpty) {
      return scopedTickets.isNotEmpty ||
          scopedTags.isNotEmpty ||
          scopedCollections.isNotEmpty;
    }

    final lastSyncedAt = latestSuccessfulMetadataTask.first.updatedAt;
    final hasChangedTicket = scopedTickets
        .any((ticket) => ticket.updatedAt.compareTo(lastSyncedAt) > 0);
    if (hasChangedTicket) {
      return true;
    }

    final hasChangedTag =
        scopedTags.any((tag) => tag.createdAt.compareTo(lastSyncedAt) > 0);
    if (hasChangedTag) {
      return true;
    }

    final hasChangedCollection = scopedCollections.any(
      (collection) => collection.createdAt.compareTo(lastSyncedAt) > 0,
    );
    if (hasChangedCollection) {
      return true;
    }

    return scopedTickets.any(
      (ticket) =>
          ticket.imageOriginalPath != null &&
          ticket.imageOriginalPath!.trim().isNotEmpty &&
          (ticket.imageOriginalUploadedAt == null ||
              ticket.imageOriginalUploadedAt!.trim().isEmpty),
    );
  }

  @override
  Future<List<SyncTagRecord>> exportSyncTags({
    required String userId,
    String? updatedAfter,
  }) async {
    final items = _tags.values
        .where((tag) => tag.userId == userId)
        .where(
          (tag) =>
              updatedAfter == null ||
              updatedAfter.isEmpty ||
              tag.createdAt.compareTo(updatedAfter) > 0,
        )
        .toList(growable: false)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items
        .map(
          (tag) => SyncTagRecord(
            id: tag.id,
            userId: (tag.userId == null || tag.userId!.isEmpty)
                ? userId
                : tag.userId,
            name: tag.name,
            color: tag.color,
            createdAt: tag.createdAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<SyncCollectionRecord>> exportSyncCollections(
      {required String userId, String? updatedAfter}) async {
    final items = _collections.values
        .where((collection) => collection.userId == userId)
        .where(
          (collection) =>
              updatedAfter == null ||
              updatedAfter.isEmpty ||
              collection.createdAt.compareTo(updatedAfter) > 0,
        )
        .toList(growable: false)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items
        .map(
          (collection) => SyncCollectionRecord(
            id: collection.id,
            userId: (collection.userId == null || collection.userId!.isEmpty)
                ? userId
                : collection.userId,
            name: collection.name,
            coverImage: null,
            createdAt: collection.createdAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<String> enqueueSyncTask(
      {required String type, String? payload}) async {
    final now = _iso(DateTime.now());
    final task = SyncTaskRecord(
      id: _uuid.v4(),
      type: type,
      status: 'pending',
      attemptCount: 0,
      payload: payload,
      lastError: null,
      nextRetryAt: null,
      createdAt: now,
      updatedAt: now,
    );
    _syncTasks[task.id] = task;
    return task.id;
  }

  @override
  Future<List<SyncTaskRecord>> getRunnableSyncTasks({
    required DateTime beforeOrAt,
    String? type,
    int limit = 10,
  }) async {
    final threshold = _iso(beforeOrAt);
    final items = _syncTasks.values.where((task) {
      final typeMatches = type == null || type.isEmpty || task.type == type;
      final isRunnable = task.status == 'pending' ||
          (task.status == 'failed' &&
              (task.nextRetryAt == null ||
                  task.nextRetryAt!.compareTo(threshold) <= 0));
      return typeMatches && isRunnable;
    }).toList(growable: false)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (items.length <= limit) {
      return items;
    }
    return items.sublist(0, limit);
  }

  @override
  Future<void> markSyncTaskRunning({required String taskId}) async {
    final task = _syncTasks[taskId];
    if (task == null) {
      return;
    }
    _syncTasks[taskId] = SyncTaskRecord(
      id: task.id,
      type: task.type,
      status: 'running',
      attemptCount: task.attemptCount + 1,
      payload: task.payload,
      lastError: null,
      nextRetryAt: null,
      createdAt: task.createdAt,
      updatedAt: _iso(DateTime.now()),
    );
  }

  @override
  Future<void> markSyncTaskSucceeded(
      {required String taskId, String? payload}) async {
    final task = _syncTasks[taskId];
    if (task == null) {
      return;
    }
    _syncTasks[taskId] = SyncTaskRecord(
      id: task.id,
      type: task.type,
      status: 'succeeded',
      attemptCount: task.attemptCount,
      payload: payload,
      lastError: null,
      nextRetryAt: null,
      createdAt: task.createdAt,
      updatedAt: _iso(DateTime.now()),
    );
  }

  @override
  Future<void> markSyncTaskFailed({
    required String taskId,
    required String errorMessage,
    required DateTime nextRetryAt,
  }) async {
    final task = _syncTasks[taskId];
    if (task == null) {
      return;
    }
    _syncTasks[taskId] = SyncTaskRecord(
      id: task.id,
      type: task.type,
      status: 'failed',
      attemptCount: task.attemptCount,
      payload: task.payload,
      lastError: errorMessage,
      nextRetryAt: _iso(nextRetryAt),
      createdAt: task.createdAt,
      updatedAt: _iso(DateTime.now()),
    );
  }

  @override
  Future<bool> markTicketImageUploaded({
    required String ticketId,
    required String objectKey,
    required String downloadUrl,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null) {
      return false;
    }

    _tickets[ticketId] = ticket.copyWith(
      imageOriginalRemoteObjectKey: objectKey,
      imageOriginalRemoteDownloadUrl: downloadUrl,
      imageOriginalUploadedAt: _iso(DateTime.now()),
      updatedAt: _iso(DateTime.now()),
    );
    return true;
  }

  @override
  Future<bool> restoreMissingSyncTicket({
    required RestorableTicketRecord ticket,
  }) async {
    if (_tickets.containsKey(ticket.id)) {
      return false;
    }

    _tickets[ticket.id] = _WebTicket(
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
      tagIds: List<String>.from(ticket.tagIds),
      collectionId: ticket.collectionId,
      imageOriginalPath: ticket.imageOriginalPath,
      imageOriginalRemoteDownloadUrl: ticket.imageOriginalRemoteDownloadUrl,
      imageOriginalUploadedAt: ticket.imageOriginalUploadedAt,
      isPrivate: ticket.isPrivate,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
    );
    return true;
  }

  @override
  Future<List<TicketCardRecord>> searchTickets({
    required String query,
    String? userId,
  }) async {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return getHomeTickets(userId: userId);
    }

    final collectionMap = {
      for (final item in _collections.values
          .where((collection) => _matchesUserScope(collection.userId, userId)))
        item.id: item.name,
    };
    final tagMap = {
      for (final item
          in _tags.values.where((tag) => _matchesUserScope(tag.userId, userId)))
        item.id: item.name,
    };
    final items = _tickets.values
        .where((ticket) => !ticket.isDeleted)
        .where((ticket) => _matchesUserScope(ticket.userId, userId))
        .where((ticket) => _matchesSearch(ticket, normalizedQuery, tagMap))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return items
        .map((ticket) => _mapTicketCardRecord(ticket, tagMap, collectionMap))
        .toList(growable: false);
  }

  @override
  Future<List<TrashTicketRecord>> getDeletedTickets({String? userId}) async {
    final items = _tickets.values
        .where((ticket) => ticket.isDeleted)
        .where((ticket) => _matchesUserScope(ticket.userId, userId))
        .toList()
      ..sort((a, b) =>
          (b.deletedAt ?? b.updatedAt).compareTo(a.deletedAt ?? a.updatedAt));

    return items
        .map(
          (ticket) => TrashTicketRecord(
            id: ticket.id,
            title: ticket.title,
            type: ticket.type,
            deletedAt: ticket.deletedAt ?? ticket.updatedAt,
            summary: _buildSummary(ticket),
            isPrivate: ticket.isPrivate,
            imageOriginalPath: ticket.imageOriginalPath,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<String> createDraftTicket({
    required String sourceLabel,
    String? userId,
  }) {
    return createDraftTicketWithImage(
      sourceLabel: sourceLabel,
      imageOriginalPath: null,
      userId: userId,
    );
  }

  @override
  Future<String> createDraftTicketWithImage({
    String? ticketId,
    required String sourceLabel,
    required String? imageOriginalPath,
    String? userId,
  }) async {
    final now = DateTime.now();
    final draftTicketId = ticketId ?? newTicketId();
    _tickets[draftTicketId] = _WebTicket(
      id: draftTicketId,
      userId: userId,
      title: '$sourceLabel导入票据草稿',
      type: '待整理',
      ticketDate: null,
      ocrRawText: '$sourceLabel导入完成，等待本地 OCR 识别。',
      ocrEditedText: '',
      aiSummary: '刚导入的票据草稿，可继续补充标题、备注和 OCR 内容。',
      remark: '导入来源：$sourceLabel',
      tagIds: const <String>[],
      collectionId: null,
      imageOriginalPath: imageOriginalPath,
      createdAt: _iso(now),
      updatedAt: _iso(now),
    );
    return draftTicketId;
  }

  @override
  Future<TicketDetailRecord?> getTicketDetail(
    String ticketId, {
    String? userId,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null ||
        ticket.isDeleted ||
        !_matchesUserScope(ticket.userId, userId)) {
      return null;
    }

    final collectionMap = {
      for (final item in _collections.values
          .where((collection) => _matchesUserScope(collection.userId, userId)))
        item.id: item.name,
    };
    final tagMap = {
      for (final item
          in _tags.values.where((tag) => _matchesUserScope(tag.userId, userId)))
        item.id: item.name,
    };

    return TicketDetailRecord(
      id: ticket.id,
      title: ticket.title,
      type: ticket.type,
      ticketDate: ticket.ticketDate,
      expireDate: ticket.expireDate,
      summary: ticket.aiSummary,
      ocrRawText: ticket.ocrRawText,
      ocrEditedText: ticket.ocrEditedText,
      remark: ticket.remark,
      isPrivate: ticket.isPrivate,
      tagNames: ticket.tagIds
          .map((tagId) => tagMap[tagId] ?? tagId)
          .toList(growable: false),
      collectionName: ticket.collectionId == null
          ? null
          : collectionMap[ticket.collectionId!],
      imageOriginalPath: ticket.imageOriginalPath,
      imageOriginalRemoteDownloadUrl: ticket.imageOriginalRemoteDownloadUrl,
      imageOriginalUploadedAt: ticket.imageOriginalUploadedAt,
      updatedAt: ticket.updatedAt,
    );
  }

  @override
  Future<bool> updateTicketDraft({
    required String ticketId,
    String? userId,
    required String title,
    required String ocrEditedText,
    required String remark,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null || !_matchesUserScope(ticket.userId, userId)) {
      return false;
    }

    _tickets[ticketId] = ticket.copyWith(
      title: title,
      ocrEditedText: ocrEditedText,
      remark: remark,
      updatedAt: _iso(DateTime.now()),
    );
    return true;
  }

  @override
  Future<bool> updateTicketOcrRawText({
    required String ticketId,
    String? userId,
    required String ocrRawText,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null || !_matchesUserScope(ticket.userId, userId)) {
      return false;
    }

    _tickets[ticketId] = ticket.copyWith(
      ocrRawText: ocrRawText,
      updatedAt: _iso(DateTime.now()),
    );
    return true;
  }

  @override
  Future<bool> updateTicketAiSummary({
    required String ticketId,
    String? userId,
    required String aiSummary,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null || !_matchesUserScope(ticket.userId, userId)) {
      return false;
    }

    _tickets[ticketId] = ticket.copyWith(
      aiSummary: aiSummary,
      updatedAt: _iso(DateTime.now()),
    );
    return true;
  }

  @override
  Future<bool> softDeleteTicket({
    required String ticketId,
    String? userId,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null ||
        ticket.isDeleted ||
        !_matchesUserScope(ticket.userId, userId)) {
      return false;
    }

    _tickets[ticketId] = ticket.copyWith(
      isDeleted: true,
      deletedAt: _iso(DateTime.now()),
      updatedAt: _iso(DateTime.now()),
    );
    return true;
  }

  @override
  Future<bool> restoreTicket({
    required String ticketId,
    String? userId,
  }) async {
    final ticket = _tickets[ticketId];
    if (ticket == null ||
        !ticket.isDeleted ||
        !_matchesUserScope(ticket.userId, userId)) {
      return false;
    }

    _tickets[ticketId] = ticket.copyWith(
      isDeleted: false,
      deletedAt: null,
      updatedAt: _iso(DateTime.now()),
    );
    return true;
  }

  @override
  Future<void> bindGuestDataToUser({required String userId}) async {
    // 暂停全量游客数据绑定，避免同设备多账号之间继续串库。
    return;
  }

  String? _syncTaskUserId(SyncTaskRecord task) {
    final payload = task.payload;
    if (payload == null || payload.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded['userId']?.toString().trim();
      }
      if (decoded is Map) {
        return decoded['userId']?.toString().trim();
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  bool _matchesUserScope(String? recordUserId, String? userId) {
    final normalizedScope = userId?.trim();
    final normalizedRecordUserId = recordUserId?.trim();
    if (normalizedScope == null || normalizedScope.isEmpty) {
      return normalizedRecordUserId == null || normalizedRecordUserId.isEmpty;
    }
    return normalizedRecordUserId == normalizedScope;
  }

  @override
  Future<void> close() async {}

  TicketCardRecord _mapTicketCardRecord(
    _WebTicket ticket,
    Map<String, String> tagMap,
    Map<String, String> collectionMap,
  ) {
    return TicketCardRecord(
      id: ticket.id,
      title: ticket.title,
      type: ticket.type,
      date: ticket.ticketDate ?? ticket.createdAt.substring(0, 10),
      summary: _buildSummary(ticket),
      isPrivate: ticket.isPrivate,
      tagIds: List<String>.unmodifiable(ticket.tagIds),
      tagNames: ticket.tagIds
          .map((tagId) => tagMap[tagId] ?? tagId)
          .toList(growable: false),
      collectionId: ticket.collectionId,
      collectionName: ticket.collectionId == null
          ? null
          : collectionMap[ticket.collectionId!],
      imageOriginalPath: ticket.imageOriginalPath,
    );
  }

  bool _matchesSearch(
    _WebTicket ticket,
    String query,
    Map<String, String> tagMap,
  ) {
    final haystack = <String>[
      ticket.title,
      ticket.type,
      ticket.ocrRawText,
      ticket.ocrEditedText,
      ticket.aiSummary,
      ticket.remark,
      ...ticket.tagIds.map((id) => tagMap[id] ?? id),
    ].join('\n').toLowerCase();

    return haystack.contains(query);
  }

  String _buildSummary(_WebTicket ticket) {
    if (ticket.aiSummary.isNotEmpty) {
      return ticket.aiSummary;
    }
    if (ticket.ocrEditedText.isNotEmpty) {
      return ticket.ocrEditedText;
    }
    return ticket.ocrRawText;
  }

  String _iso(DateTime value) => value.toIso8601String();
}

class _WebTicket {
  const _WebTicket({
    required this.id,
    this.userId,
    required this.title,
    required this.type,
    required this.ticketDate,
    this.expireDate,
    required this.ocrRawText,
    required this.ocrEditedText,
    required this.aiSummary,
    required this.remark,
    required this.tagIds,
    required this.collectionId,
    this.imageOriginalPath,
    this.imageOriginalRemoteObjectKey,
    this.imageOriginalRemoteDownloadUrl,
    this.imageOriginalUploadedAt,
    this.isPrivate = false,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? userId;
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
  final String? imageOriginalPath;
  final String? imageOriginalRemoteObjectKey;
  final String? imageOriginalRemoteDownloadUrl;
  final String? imageOriginalUploadedAt;
  final bool isPrivate;
  final bool isDeleted;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;

  _WebTicket copyWith({
    String? userId,
    String? title,
    String? ocrRawText,
    String? ocrEditedText,
    String? aiSummary,
    String? remark,
    String? imageOriginalRemoteObjectKey,
    String? imageOriginalRemoteDownloadUrl,
    String? imageOriginalUploadedAt,
    bool? isDeleted,
    Object? deletedAt = _noDeletedAtChange,
    String? updatedAt,
  }) {
    return _WebTicket(
      id: id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      type: type,
      ticketDate: ticketDate,
      expireDate: expireDate,
      ocrRawText: ocrRawText ?? this.ocrRawText,
      ocrEditedText: ocrEditedText ?? this.ocrEditedText,
      aiSummary: aiSummary ?? this.aiSummary,
      remark: remark ?? this.remark,
      tagIds: List<String>.from(tagIds),
      collectionId: collectionId,
      imageOriginalPath: imageOriginalPath,
      imageOriginalRemoteObjectKey:
          imageOriginalRemoteObjectKey ?? this.imageOriginalRemoteObjectKey,
      imageOriginalRemoteDownloadUrl:
          imageOriginalRemoteDownloadUrl ?? this.imageOriginalRemoteDownloadUrl,
      imageOriginalUploadedAt:
          imageOriginalUploadedAt ?? this.imageOriginalUploadedAt,
      isPrivate: isPrivate,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: identical(deletedAt, _noDeletedAtChange)
          ? this.deletedAt
          : deletedAt as String?,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class _WebTag {
  const _WebTag({
    required this.id,
    required this.userId,
    required this.name,
    required this.color,
    required this.createdAt,
  });

  final String id;
  final String? userId;
  final String name;
  final String color;
  final String createdAt;
}

class _WebCollection {
  const _WebCollection({
    required this.id,
    required this.userId,
    required this.name,
    required this.createdAt,
  });

  final String id;
  final String? userId;
  final String name;
  final String createdAt;
}
