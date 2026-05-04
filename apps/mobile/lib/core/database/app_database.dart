import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'app_database_service.dart';
import 'database_models.dart';

part 'app_database.g.dart';

class Tickets extends Table {
  TextColumn get id => text()();

  TextColumn get userId => text().nullable()();

  TextColumn get title => text()();

  TextColumn get type => text()();

  TextColumn get ticketDate => text().nullable()();

  TextColumn get expireDate => text().nullable()();

  TextColumn get ocrRawText => text().withDefault(const Constant(''))();

  TextColumn get ocrEditedText => text().withDefault(const Constant(''))();

  TextColumn get aiSummary => text().withDefault(const Constant(''))();

  TextColumn get remark => text().withDefault(const Constant(''))();

  TextColumn get tags => text().withDefault(const Constant('[]'))();

  TextColumn get collectionId => text().nullable()();

  RealColumn get locationLat => real().nullable()();

  RealColumn get locationLng => real().nullable()();

  BoolColumn get isPrivate => boolean().withDefault(const Constant(false))();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  TextColumn get deletedAt => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  TextColumn get imageOriginal => text().nullable()();

  TextColumn get imageOriginalRemoteObjectKey => text().nullable()();

  TextColumn get imageOriginalRemoteDownloadUrl => text().nullable()();

  TextColumn get imageOriginalUploadedAt => text().nullable()();

  TextColumn get imageCorrected => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Tags extends Table {
  TextColumn get id => text()();

  TextColumn get userId => text().nullable()();

  TextColumn get name => text()();

  TextColumn get color => text().withDefault(const Constant('#0D9488'))();

  TextColumn get createdAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Collections extends Table {
  TextColumn get id => text()();

  TextColumn get userId => text().nullable()();

  TextColumn get name => text()();

  TextColumn get coverImage => text().nullable()();

  TextColumn get createdAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncTasks extends Table {
  TextColumn get id => text()();

  TextColumn get type => text()();

  TextColumn get status => text().withDefault(const Constant('pending'))();

  IntColumn get attemptCount => integer().withDefault(const Constant(0))();

  TextColumn get payload => text().nullable()();

  TextColumn get lastError => text().nullable()();

  TextColumn get nextRetryAt => text().nullable()();

  TextColumn get createdAt => text()();

  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Tickets, Tags, Collections, SyncTasks])
class AppDatabase extends _$AppDatabase implements AppDatabaseService {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  final _uuid = const Uuid();

  @override
  String newTicketId() => _uuid.v4();

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async => migrator.createAll(),
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.createTable(syncTasks);
          }
          if (from < 3) {
            await migrator.addColumn(
              tickets,
              tickets.imageOriginalRemoteObjectKey,
            );
            await migrator.addColumn(
              tickets,
              tickets.imageOriginalRemoteDownloadUrl,
            );
            await migrator.addColumn(
              tickets,
              tickets.imageOriginalUploadedAt,
            );
          }
        },
      );

  @override
  Future<void> seedDemoDataIfEmpty() async {
    final existingCount = selectOnly(tickets)..addColumns([tickets.id.count()]);
    final row = await existingCount.getSingle();
    final count = row.read(tickets.id.count()) ?? 0;
    if (count > 0) {
      return;
    }

    final now = DateTime.now();
    final tagRows = [
      ('tag-business', '差旅', '#0D9488'),
      ('tag-reimburse', '报销', '#F97316'),
      ('tag-family', '家庭', '#14B8A6'),
    ];
    final collectionRows = [
      ('collection-business', '差旅'),
      ('collection-home', '家庭'),
      ('collection-work', '工作'),
    ];

    await batch((batch) {
      batch.insertAll(
        tags,
        tagRows
            .map(
              (item) => TagsCompanion.insert(
                id: item.$1,
                name: item.$2,
                color: Value(item.$3),
                createdAt: _iso(now),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        collections,
        collectionRows
            .map(
              (item) => CollectionsCompanion.insert(
                id: item.$1,
                name: item.$2,
                createdAt: _iso(now),
              ),
            )
            .toList(),
      );
      batch.insertAll(
        tickets,
        [
          TicketsCompanion.insert(
            id: _uuid.v4(),
            title: '上海出差电子行程单',
            type: '机票',
            ticketDate: const Value('2026-04-18'),
            ocrRawText: const Value('上海虹桥到深圳宝安，票号已识别。'),
            ocrEditedText: const Value('上海虹桥到深圳宝安，票号已识别。'),
            aiSummary: const Value('包含去程航班、票号与报销所需金额信息。'),
            tags: Value(jsonEncode(['tag-business', 'tag-reimburse'])),
            collectionId: const Value('collection-business'),
            createdAt: _iso(now.subtract(const Duration(days: 2))),
            updatedAt: _iso(now.subtract(const Duration(hours: 3))),
          ),
          TicketsCompanion.insert(
            id: _uuid.v4(),
            title: '门诊收费票据',
            type: '医疗票据',
            ticketDate: const Value('2026-04-16'),
            ocrRawText: const Value('门诊收费金额与科室信息已识别。'),
            ocrEditedText: const Value('门诊收费金额与科室信息已识别。'),
            aiSummary: const Value('隐私票据，包含就诊科室与支付金额。'),
            tags: Value(jsonEncode(['tag-family'])),
            collectionId: const Value('collection-home'),
            isPrivate: const Value(true),
            createdAt: _iso(now.subtract(const Duration(days: 4))),
            updatedAt: _iso(now.subtract(const Duration(days: 1))),
          ),
          TicketsCompanion.insert(
            id: _uuid.v4(),
            title: '酒店住宿发票',
            type: '发票',
            ticketDate: const Value('2026-04-12'),
            ocrRawText: const Value('住宿费、税额和开票信息已识别。'),
            ocrEditedText: const Value('住宿费、税额和开票信息已识别。'),
            aiSummary: const Value('住宿费与税额已自动识别，可继续做 AI 整理。'),
            tags: Value(jsonEncode(['tag-business'])),
            collectionId: const Value('collection-business'),
            createdAt: _iso(now.subtract(const Duration(days: 8))),
            updatedAt: _iso(now.subtract(const Duration(days: 3))),
          ),
        ],
      );
    });
  }

  @override
  Future<List<AppTag>> getAllTags({String? userId}) async {
    final rows = await (select(tags)
          ..where((tbl) => _tagScope(tbl, userId))
          ..orderBy([(t) => OrderingTerm.asc(tags.createdAt)]))
        .get();
    return rows
        .map((row) => AppTag(id: row.id, name: row.name, color: row.color))
        .toList(growable: false);
  }

  @override
  Future<List<TicketCollection>> getAllCollections({String? userId}) async {
    final rows = await (select(collections)
          ..where((tbl) => _collectionScope(tbl, userId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return rows
        .map((row) => TicketCollection(id: row.id, name: row.name))
        .toList(growable: false);
  }

  @override
  Future<List<TicketCardRecord>> getHomeTickets({String? userId}) async {
    final ticketRows = await (select(tickets)
          ..where(
            (tbl) => tbl.isDeleted.equals(false) & _ticketScope(tbl, userId),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    final tagMap = {
      for (final row
          in await (select(tags)..where((tbl) => _tagScope(tbl, userId))).get())
        row.id: row.name,
    };
    final collectionMap = {
      for (final row in await (select(collections)
            ..where((tbl) => _collectionScope(tbl, userId)))
          .get())
        row.id: row.name,
    };

    return ticketRows
        .map((row) => _mapTicketCardRecord(row, tagMap, collectionMap))
        .toList(growable: false);
  }

  @override
  Future<List<SyncTicketRecord>> exportSyncTickets({
    required String userId,
    String? updatedAfter,
  }) async {
    final rows = await (select(tickets)
          ..where(
            (tbl) {
              final scoped = tbl.userId.equals(userId);
              if (updatedAfter == null || updatedAfter.isEmpty) {
                return scoped;
              }
              return scoped & tbl.updatedAt.isBiggerThanValue(updatedAfter);
            },
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    return rows
        .map(
          (row) => SyncTicketRecord(
            id: row.id,
            userId: (row.userId == null || row.userId!.isEmpty)
                ? userId
                : row.userId,
            title: row.title,
            type: row.type,
            ticketDate: row.ticketDate,
            expireDate: row.expireDate,
            ocrRawText: row.ocrRawText,
            ocrEditedText: row.ocrEditedText,
            aiSummary: row.aiSummary,
            remark: row.remark,
            tagIds: (jsonDecode(row.tags) as List<dynamic>)
                .map((item) => item.toString())
                .toList(growable: false),
            collectionId: row.collectionId,
            isPrivate: row.isPrivate,
            isDeleted: row.isDeleted,
            deletedAt: row.deletedAt,
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
            imageOriginalPath: row.imageOriginal,
            imageOriginalRemoteObjectKey: row.imageOriginalRemoteObjectKey,
            imageOriginalRemoteDownloadUrl: row.imageOriginalRemoteDownloadUrl,
            imageOriginalUploadedAt: row.imageOriginalUploadedAt,
            imageOriginalByteSize: null,
            imageCorrectedPath: row.imageCorrected,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<SyncTaskRecord>> getSyncTasks({String? type}) async {
    final rows = await (select(syncTasks)
          ..where(
            (tbl) => type == null || type.isEmpty
                ? const Constant(true)
                : tbl.type.equals(type),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return rows.map(_mapSyncTaskRecord).toList(growable: false);
  }

  @override
  Future<bool> hasPendingCloudSyncChanges({required String userId}) async {
    final scopedSyncTasks = await (select(syncTasks)
          ..where(
            (tbl) =>
                tbl.type.equals('metadata_push') |
                tbl.type.equals('ticket_image_upload'),
          ))
        .get();
    final matchingTasks = scopedSyncTasks
        .map(_mapSyncTaskRecord)
        .where((task) => _syncTaskUserId(task) == userId)
        .toList(growable: false);
    final pendingTask =
        matchingTasks.where((task) => task.status != 'succeeded');
    if (pendingTask.isNotEmpty) {
      return true;
    }

    final latestSuccessfulMetadataTask = matchingTasks
        .where((task) =>
            task.type == 'metadata_push' && task.status == 'succeeded')
        .toList(growable: false)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final scopedTickets = tickets.userId.equals(userId);
    final scopedTags = tags.userId.equals(userId);
    final scopedCollections = collections.userId.equals(userId);

    if (latestSuccessfulMetadataTask.isEmpty) {
      final existingTicket = await (select(tickets)
            ..where((tbl) => scopedTickets)
            ..limit(1))
          .getSingleOrNull();
      if (existingTicket != null) {
        return true;
      }

      final existingTag = await (select(tags)
            ..where((tbl) => scopedTags)
            ..limit(1))
          .getSingleOrNull();
      if (existingTag != null) {
        return true;
      }

      final existingCollection = await (select(collections)
            ..where((tbl) => scopedCollections)
            ..limit(1))
          .getSingleOrNull();
      return existingCollection != null;
    }

    final lastSyncedAt = latestSuccessfulMetadataTask.first.updatedAt;

    final changedTicket = await (select(tickets)
          ..where(
            (tbl) =>
                scopedTickets & tbl.updatedAt.isBiggerThanValue(lastSyncedAt),
          )
          ..limit(1))
        .getSingleOrNull();
    if (changedTicket != null) {
      return true;
    }

    final changedTag = await (select(tags)
          ..where(
            (tbl) => scopedTags & tbl.createdAt.isBiggerThanValue(lastSyncedAt),
          )
          ..limit(1))
        .getSingleOrNull();
    if (changedTag != null) {
      return true;
    }

    final changedCollection = await (select(collections)
          ..where(
            (tbl) =>
                scopedCollections &
                tbl.createdAt.isBiggerThanValue(lastSyncedAt),
          )
          ..limit(1))
        .getSingleOrNull();
    if (changedCollection != null) {
      return true;
    }

    final pendingImageUpload = await (select(tickets)
          ..where(
            (tbl) =>
                scopedTickets &
                tbl.imageOriginal.isNotNull() &
                tbl.imageOriginalUploadedAt.isNull(),
          )
          ..limit(1))
        .getSingleOrNull();
    return pendingImageUpload != null;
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

  @override
  Future<List<SyncTagRecord>> exportSyncTags({
    required String userId,
    String? updatedAfter,
  }) async {
    final rows = await (select(tags)
          ..where(
            (tbl) {
              final scoped = tbl.userId.equals(userId);
              if (updatedAfter == null || updatedAfter.isEmpty) {
                return scoped;
              }
              return scoped & tbl.createdAt.isBiggerThanValue(updatedAfter);
            },
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return rows
        .map(
          (row) => SyncTagRecord(
            id: row.id,
            userId: (row.userId == null || row.userId!.isEmpty)
                ? userId
                : row.userId,
            name: row.name,
            color: row.color,
            createdAt: row.createdAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<SyncCollectionRecord>> exportSyncCollections(
      {required String userId, String? updatedAfter}) async {
    final rows = await (select(collections)
          ..where(
            (tbl) {
              final scoped = tbl.userId.equals(userId);
              if (updatedAfter == null || updatedAfter.isEmpty) {
                return scoped;
              }
              return scoped & tbl.createdAt.isBiggerThanValue(updatedAfter);
            },
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return rows
        .map(
          (row) => SyncCollectionRecord(
            id: row.id,
            userId: (row.userId == null || row.userId!.isEmpty)
                ? userId
                : row.userId,
            name: row.name,
            coverImage: row.coverImage,
            createdAt: row.createdAt,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<String> enqueueSyncTask(
      {required String type, String? payload}) async {
    final now = _iso(DateTime.now());
    final taskId = _uuid.v4();
    await into(syncTasks).insert(
      SyncTasksCompanion.insert(
        id: taskId,
        type: type,
        payload: Value(payload),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return taskId;
  }

  @override
  Future<List<SyncTaskRecord>> getRunnableSyncTasks({
    required DateTime beforeOrAt,
    String? type,
    int limit = 10,
  }) async {
    final threshold = _iso(beforeOrAt);
    final rows = await (select(syncTasks)
          ..where(
            (tbl) {
              final runnable = tbl.status.equals('pending') |
                  (tbl.status.equals('failed') &
                      (tbl.nextRetryAt.isNull() |
                          tbl.nextRetryAt.isSmallerOrEqualValue(threshold)));
              if (type == null || type.isEmpty) {
                return runnable;
              }
              return runnable & tbl.type.equals(type);
            },
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit))
        .get();

    return rows.map(_mapSyncTaskRecord).toList(growable: false);
  }

  @override
  Future<void> markSyncTaskRunning({required String taskId}) async {
    final now = _iso(DateTime.now());
    final row = await (select(syncTasks)..where((tbl) => tbl.id.equals(taskId)))
        .getSingleOrNull();
    if (row == null) {
      return;
    }

    await (update(syncTasks)..where((tbl) => tbl.id.equals(taskId))).write(
      SyncTasksCompanion(
        status: const Value('running'),
        attemptCount: Value(row.attemptCount + 1),
        lastError: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> markSyncTaskSucceeded(
      {required String taskId, String? payload}) async {
    final now = _iso(DateTime.now());
    await (update(syncTasks)..where((tbl) => tbl.id.equals(taskId))).write(
      SyncTasksCompanion(
        status: const Value('succeeded'),
        payload: Value(payload),
        lastError: const Value(null),
        nextRetryAt: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> markSyncTaskFailed({
    required String taskId,
    required String errorMessage,
    required DateTime nextRetryAt,
  }) async {
    final now = _iso(DateTime.now());
    await (update(syncTasks)..where((tbl) => tbl.id.equals(taskId))).write(
      SyncTasksCompanion(
        status: const Value('failed'),
        lastError: Value(errorMessage),
        nextRetryAt: Value(_iso(nextRetryAt)),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<bool> markTicketImageUploaded({
    required String ticketId,
    required String objectKey,
    required String downloadUrl,
  }) async {
    final now = _iso(DateTime.now());
    final affectedRows =
        await (update(tickets)..where((tbl) => tbl.id.equals(ticketId))).write(
      TicketsCompanion(
        imageOriginalRemoteObjectKey: Value(objectKey),
        imageOriginalRemoteDownloadUrl: Value(downloadUrl),
        imageOriginalUploadedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    return affectedRows > 0;
  }

  @override
  Future<bool> restoreMissingSyncTicket({
    required RestorableTicketRecord ticket,
  }) async {
    final existing = await (select(tickets)
          ..where((tbl) => tbl.id.equals(ticket.id)))
        .getSingleOrNull();
    if (existing != null) {
      return false;
    }

    await into(tickets).insert(
      TicketsCompanion.insert(
        id: ticket.id,
        userId: Value(ticket.userId),
        title: ticket.title,
        type: ticket.type,
        ticketDate: Value(ticket.ticketDate),
        expireDate: Value(ticket.expireDate),
        ocrRawText: Value(ticket.ocrRawText),
        ocrEditedText: Value(ticket.ocrEditedText),
        aiSummary: Value(ticket.aiSummary),
        remark: Value(ticket.remark),
        tags: Value(jsonEncode(ticket.tagIds)),
        collectionId: Value(ticket.collectionId),
        isPrivate: Value(ticket.isPrivate),
        createdAt: ticket.createdAt,
        updatedAt: ticket.updatedAt,
        imageOriginal: Value(ticket.imageOriginalPath),
        imageOriginalRemoteDownloadUrl:
            Value(ticket.imageOriginalRemoteDownloadUrl),
        imageOriginalUploadedAt: Value(ticket.imageOriginalUploadedAt),
      ),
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

    final ticketRows = await (select(tickets)
          ..where(
            (tbl) => tbl.isDeleted.equals(false) & _ticketScope(tbl, userId),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    final tagMap = {
      for (final row
          in await (select(tags)..where((tbl) => _tagScope(tbl, userId))).get())
        row.id: row.name,
    };
    final collectionMap = {
      for (final row in await (select(collections)
            ..where((tbl) => _collectionScope(tbl, userId)))
          .get())
        row.id: row.name,
    };

    return ticketRows
        .where((row) => _matchesSearch(row, normalizedQuery, tagMap))
        .map((row) => _mapTicketCardRecord(row, tagMap, collectionMap))
        .toList(growable: false);
  }

  @override
  Future<List<TrashTicketRecord>> getDeletedTickets({String? userId}) async {
    final ticketRows = await (select(tickets)
          ..where(
            (tbl) => tbl.isDeleted.equals(true) & _ticketScope(tbl, userId),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
        .get();

    return ticketRows
        .map(
          (row) => TrashTicketRecord(
            id: row.id,
            title: row.title,
            type: row.type,
            deletedAt: row.deletedAt ?? row.updatedAt,
            summary: _buildSummary(row),
            isPrivate: row.isPrivate,
            imageOriginalPath: row.imageOriginal,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<String> createDraftTicket({
    required String sourceLabel,
    String? userId,
  }) async {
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

    await into(tickets).insert(
      TicketsCompanion.insert(
        id: draftTicketId,
        userId: Value(userId),
        title: '$sourceLabel导入票据草稿',
        type: '待整理',
        ocrRawText: Value('$sourceLabel导入完成，等待本地 OCR 识别。'),
        ocrEditedText: const Value(''),
        aiSummary: const Value('刚导入的票据草稿，可继续补充标题、备注和 OCR 内容。'),
        remark: Value('导入来源：$sourceLabel'),
        tags: Value(jsonEncode(const <String>[])),
        imageOriginal: Value(imageOriginalPath),
        createdAt: _iso(now),
        updatedAt: _iso(now),
      ),
    );

    return draftTicketId;
  }

  @override
  Future<TicketDetailRecord?> getTicketDetail(
    String ticketId, {
    String? userId,
  }) async {
    final row = await (select(tickets)
          ..where(
            (tbl) =>
                tbl.id.equals(ticketId) &
                tbl.isDeleted.equals(false) &
                _ticketScope(tbl, userId),
          ))
        .getSingleOrNull();
    if (row == null) {
      return null;
    }

    final tagMap = {
      for (final tag
          in await (select(tags)..where((tbl) => _tagScope(tbl, userId))).get())
        tag.id: tag.name,
    };
    final collectionMap = {
      for (final collection in await (select(collections)
            ..where((tbl) => _collectionScope(tbl, userId)))
          .get())
        collection.id: collection.name,
    };
    final tagIds = (jsonDecode(row.tags) as List<dynamic>)
        .map((id) => id.toString())
        .toList(growable: false);

    return TicketDetailRecord(
      id: row.id,
      title: row.title,
      type: row.type,
      ticketDate: row.ticketDate,
      expireDate: row.expireDate,
      summary: row.aiSummary,
      ocrRawText: row.ocrRawText,
      ocrEditedText: row.ocrEditedText,
      remark: row.remark,
      isPrivate: row.isPrivate,
      tagNames: tagIds.map((id) => tagMap[id] ?? id).toList(growable: false),
      collectionName:
          row.collectionId == null ? null : collectionMap[row.collectionId!],
      imageOriginalPath: row.imageOriginal,
      imageOriginalRemoteDownloadUrl: row.imageOriginalRemoteDownloadUrl,
      imageOriginalUploadedAt: row.imageOriginalUploadedAt,
      updatedAt: row.updatedAt,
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
    final affectedRows = await (update(tickets)
          ..where((tbl) => tbl.id.equals(ticketId) & _ticketScope(tbl, userId)))
        .write(
      TicketsCompanion(
        title: Value(title),
        ocrEditedText: Value(ocrEditedText),
        remark: Value(remark),
        updatedAt: Value(_iso(DateTime.now())),
      ),
    );

    return affectedRows > 0;
  }

  @override
  Future<bool> updateTicketOcrRawText({
    required String ticketId,
    String? userId,
    required String ocrRawText,
  }) async {
    final affectedRows = await (update(tickets)
          ..where((tbl) => tbl.id.equals(ticketId) & _ticketScope(tbl, userId)))
        .write(
      TicketsCompanion(
        ocrRawText: Value(ocrRawText),
        updatedAt: Value(_iso(DateTime.now())),
      ),
    );

    return affectedRows > 0;
  }

  @override
  Future<bool> updateTicketAiSummary({
    required String ticketId,
    String? userId,
    required String aiSummary,
  }) async {
    final affectedRows = await (update(tickets)
          ..where((tbl) => tbl.id.equals(ticketId) & _ticketScope(tbl, userId)))
        .write(
      TicketsCompanion(
        aiSummary: Value(aiSummary),
        updatedAt: Value(_iso(DateTime.now())),
      ),
    );

    return affectedRows > 0;
  }

  @override
  Future<bool> softDeleteTicket({
    required String ticketId,
    String? userId,
  }) async {
    final now = _iso(DateTime.now());
    final affectedRows = await (update(tickets)
          ..where(
            (tbl) =>
                tbl.id.equals(ticketId) &
                tbl.isDeleted.equals(false) &
                _ticketScope(tbl, userId),
          ))
        .write(
      TicketsCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );

    return affectedRows > 0;
  }

  @override
  Future<bool> restoreTicket({
    required String ticketId,
    String? userId,
  }) async {
    final now = _iso(DateTime.now());
    final affectedRows = await (update(tickets)
          ..where(
            (tbl) =>
                tbl.id.equals(ticketId) &
                tbl.isDeleted.equals(true) &
                _ticketScope(tbl, userId),
          ))
        .write(
      TicketsCompanion(
        isDeleted: const Value(false),
        deletedAt: const Value(null),
        updatedAt: Value(now),
      ),
    );

    return affectedRows > 0;
  }

  @override
  Future<void> bindGuestDataToUser({required String userId}) async {
    // 暂停全量游客数据绑定，避免同设备多账号之间继续串库。
    return;
  }

  Expression<bool> _ticketScope(Tickets tbl, String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      return tbl.userId.isNull();
    }
    return tbl.userId.equals(userId.trim());
  }

  Expression<bool> _tagScope(Tags tbl, String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      return tbl.userId.isNull();
    }
    return tbl.userId.equals(userId.trim());
  }

  Expression<bool> _collectionScope(Collections tbl, String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      return tbl.userId.isNull();
    }
    return tbl.userId.equals(userId.trim());
  }

  SyncTaskRecord _mapSyncTaskRecord(SyncTask row) {
    return SyncTaskRecord(
      id: row.id,
      type: row.type,
      status: row.status,
      attemptCount: row.attemptCount,
      payload: row.payload,
      lastError: row.lastError,
      nextRetryAt: row.nextRetryAt,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  TicketCardRecord _mapTicketCardRecord(
    Ticket row,
    Map<String, String> tagMap,
    Map<String, String> collectionMap,
  ) {
    final tagIds = (jsonDecode(row.tags) as List<dynamic>)
        .map((id) => id.toString())
        .toList(growable: false);

    return TicketCardRecord(
      id: row.id,
      title: row.title,
      type: row.type,
      date: row.ticketDate ?? row.createdAt.substring(0, 10),
      summary: _buildSummary(row),
      isPrivate: row.isPrivate,
      tagIds: tagIds,
      tagNames: tagIds.map((id) => tagMap[id] ?? id).toList(growable: false),
      collectionId: row.collectionId,
      collectionName:
          row.collectionId == null ? null : collectionMap[row.collectionId!],
      imageOriginalPath: row.imageOriginal,
    );
  }

  bool _matchesSearch(
    Ticket row,
    String query,
    Map<String, String> tagMap,
  ) {
    final tagIds = (jsonDecode(row.tags) as List<dynamic>)
        .map((id) => id.toString())
        .toList(growable: false);
    final haystack = <String>[
      row.title,
      row.type,
      row.ocrRawText,
      row.ocrEditedText,
      row.aiSummary,
      row.remark,
      ...tagIds.map((id) => tagMap[id] ?? id),
    ].join('\n').toLowerCase();

    return haystack.contains(query);
  }

  String _buildSummary(Ticket row) {
    if (row.aiSummary.isNotEmpty) {
      return row.aiSummary;
    }
    if (row.ocrEditedText.isNotEmpty) {
      return row.ocrEditedText;
    }
    return row.ocrRawText;
  }

  String _iso(DateTime value) => value.toIso8601String();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = p.join(directory.path, 'ticket_manager.sqlite');
    return NativeDatabase.createInBackground(
      File(file),
      logStatements: kDebugMode,
    );
  });
}
