// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TicketsTable extends Tickets with TableInfo<$TicketsTable, Ticket> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TicketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ticketDateMeta =
      const VerificationMeta('ticketDate');
  @override
  late final GeneratedColumn<String> ticketDate = GeneratedColumn<String>(
      'ticket_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _expireDateMeta =
      const VerificationMeta('expireDate');
  @override
  late final GeneratedColumn<String> expireDate = GeneratedColumn<String>(
      'expire_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ocrRawTextMeta =
      const VerificationMeta('ocrRawText');
  @override
  late final GeneratedColumn<String> ocrRawText = GeneratedColumn<String>(
      'ocr_raw_text', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _ocrEditedTextMeta =
      const VerificationMeta('ocrEditedText');
  @override
  late final GeneratedColumn<String> ocrEditedText = GeneratedColumn<String>(
      'ocr_edited_text', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _aiSummaryMeta =
      const VerificationMeta('aiSummary');
  @override
  late final GeneratedColumn<String> aiSummary = GeneratedColumn<String>(
      'ai_summary', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _remarkMeta = const VerificationMeta('remark');
  @override
  late final GeneratedColumn<String> remark = GeneratedColumn<String>(
      'remark', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
      'tags', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _collectionIdMeta =
      const VerificationMeta('collectionId');
  @override
  late final GeneratedColumn<String> collectionId = GeneratedColumn<String>(
      'collection_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _locationLatMeta =
      const VerificationMeta('locationLat');
  @override
  late final GeneratedColumn<double> locationLat = GeneratedColumn<double>(
      'location_lat', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _locationLngMeta =
      const VerificationMeta('locationLng');
  @override
  late final GeneratedColumn<double> locationLng = GeneratedColumn<double>(
      'location_lng', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _isPrivateMeta =
      const VerificationMeta('isPrivate');
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
      'is_private', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_private" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _imageOriginalMeta =
      const VerificationMeta('imageOriginal');
  @override
  late final GeneratedColumn<String> imageOriginal = GeneratedColumn<String>(
      'image_original', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageOriginalRemoteObjectKeyMeta =
      const VerificationMeta('imageOriginalRemoteObjectKey');
  @override
  late final GeneratedColumn<String> imageOriginalRemoteObjectKey =
      GeneratedColumn<String>(
          'image_original_remote_object_key', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageOriginalRemoteDownloadUrlMeta =
      const VerificationMeta('imageOriginalRemoteDownloadUrl');
  @override
  late final GeneratedColumn<String> imageOriginalRemoteDownloadUrl =
      GeneratedColumn<String>(
          'image_original_remote_download_url', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageOriginalUploadedAtMeta =
      const VerificationMeta('imageOriginalUploadedAt');
  @override
  late final GeneratedColumn<String> imageOriginalUploadedAt =
      GeneratedColumn<String>('image_original_uploaded_at', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageCorrectedMeta =
      const VerificationMeta('imageCorrected');
  @override
  late final GeneratedColumn<String> imageCorrected = GeneratedColumn<String>(
      'image_corrected', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        title,
        type,
        ticketDate,
        expireDate,
        ocrRawText,
        ocrEditedText,
        aiSummary,
        remark,
        tags,
        collectionId,
        locationLat,
        locationLng,
        isPrivate,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        imageOriginal,
        imageOriginalRemoteObjectKey,
        imageOriginalRemoteDownloadUrl,
        imageOriginalUploadedAt,
        imageCorrected
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tickets';
  @override
  VerificationContext validateIntegrity(Insertable<Ticket> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('ticket_date')) {
      context.handle(
          _ticketDateMeta,
          ticketDate.isAcceptableOrUnknown(
              data['ticket_date']!, _ticketDateMeta));
    }
    if (data.containsKey('expire_date')) {
      context.handle(
          _expireDateMeta,
          expireDate.isAcceptableOrUnknown(
              data['expire_date']!, _expireDateMeta));
    }
    if (data.containsKey('ocr_raw_text')) {
      context.handle(
          _ocrRawTextMeta,
          ocrRawText.isAcceptableOrUnknown(
              data['ocr_raw_text']!, _ocrRawTextMeta));
    }
    if (data.containsKey('ocr_edited_text')) {
      context.handle(
          _ocrEditedTextMeta,
          ocrEditedText.isAcceptableOrUnknown(
              data['ocr_edited_text']!, _ocrEditedTextMeta));
    }
    if (data.containsKey('ai_summary')) {
      context.handle(_aiSummaryMeta,
          aiSummary.isAcceptableOrUnknown(data['ai_summary']!, _aiSummaryMeta));
    }
    if (data.containsKey('remark')) {
      context.handle(_remarkMeta,
          remark.isAcceptableOrUnknown(data['remark']!, _remarkMeta));
    }
    if (data.containsKey('tags')) {
      context.handle(
          _tagsMeta, tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta));
    }
    if (data.containsKey('collection_id')) {
      context.handle(
          _collectionIdMeta,
          collectionId.isAcceptableOrUnknown(
              data['collection_id']!, _collectionIdMeta));
    }
    if (data.containsKey('location_lat')) {
      context.handle(
          _locationLatMeta,
          locationLat.isAcceptableOrUnknown(
              data['location_lat']!, _locationLatMeta));
    }
    if (data.containsKey('location_lng')) {
      context.handle(
          _locationLngMeta,
          locationLng.isAcceptableOrUnknown(
              data['location_lng']!, _locationLngMeta));
    }
    if (data.containsKey('is_private')) {
      context.handle(_isPrivateMeta,
          isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('image_original')) {
      context.handle(
          _imageOriginalMeta,
          imageOriginal.isAcceptableOrUnknown(
              data['image_original']!, _imageOriginalMeta));
    }
    if (data.containsKey('image_original_remote_object_key')) {
      context.handle(
          _imageOriginalRemoteObjectKeyMeta,
          imageOriginalRemoteObjectKey.isAcceptableOrUnknown(
              data['image_original_remote_object_key']!,
              _imageOriginalRemoteObjectKeyMeta));
    }
    if (data.containsKey('image_original_remote_download_url')) {
      context.handle(
          _imageOriginalRemoteDownloadUrlMeta,
          imageOriginalRemoteDownloadUrl.isAcceptableOrUnknown(
              data['image_original_remote_download_url']!,
              _imageOriginalRemoteDownloadUrlMeta));
    }
    if (data.containsKey('image_original_uploaded_at')) {
      context.handle(
          _imageOriginalUploadedAtMeta,
          imageOriginalUploadedAt.isAcceptableOrUnknown(
              data['image_original_uploaded_at']!,
              _imageOriginalUploadedAtMeta));
    }
    if (data.containsKey('image_corrected')) {
      context.handle(
          _imageCorrectedMeta,
          imageCorrected.isAcceptableOrUnknown(
              data['image_corrected']!, _imageCorrectedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ticket map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ticket(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      ticketDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ticket_date']),
      expireDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expire_date']),
      ocrRawText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ocr_raw_text'])!,
      ocrEditedText: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}ocr_edited_text'])!,
      aiSummary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ai_summary'])!,
      remark: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remark'])!,
      tags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!,
      collectionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}collection_id']),
      locationLat: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}location_lat']),
      locationLng: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}location_lng']),
      isPrivate: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_private'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}deleted_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      imageOriginal: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_original']),
      imageOriginalRemoteObjectKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}image_original_remote_object_key']),
      imageOriginalRemoteDownloadUrl: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}image_original_remote_download_url']),
      imageOriginalUploadedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}image_original_uploaded_at']),
      imageCorrected: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_corrected']),
    );
  }

  @override
  $TicketsTable createAlias(String alias) {
    return $TicketsTable(attachedDatabase, alias);
  }
}

class Ticket extends DataClass implements Insertable<Ticket> {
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
  final String tags;
  final String? collectionId;
  final double? locationLat;
  final double? locationLng;
  final bool isPrivate;
  final bool isDeleted;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;
  final String? imageOriginal;
  final String? imageOriginalRemoteObjectKey;
  final String? imageOriginalRemoteDownloadUrl;
  final String? imageOriginalUploadedAt;
  final String? imageCorrected;
  const Ticket(
      {required this.id,
      this.userId,
      required this.title,
      required this.type,
      this.ticketDate,
      this.expireDate,
      required this.ocrRawText,
      required this.ocrEditedText,
      required this.aiSummary,
      required this.remark,
      required this.tags,
      this.collectionId,
      this.locationLat,
      this.locationLng,
      required this.isPrivate,
      required this.isDeleted,
      this.deletedAt,
      required this.createdAt,
      required this.updatedAt,
      this.imageOriginal,
      this.imageOriginalRemoteObjectKey,
      this.imageOriginalRemoteDownloadUrl,
      this.imageOriginalUploadedAt,
      this.imageCorrected});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || ticketDate != null) {
      map['ticket_date'] = Variable<String>(ticketDate);
    }
    if (!nullToAbsent || expireDate != null) {
      map['expire_date'] = Variable<String>(expireDate);
    }
    map['ocr_raw_text'] = Variable<String>(ocrRawText);
    map['ocr_edited_text'] = Variable<String>(ocrEditedText);
    map['ai_summary'] = Variable<String>(aiSummary);
    map['remark'] = Variable<String>(remark);
    map['tags'] = Variable<String>(tags);
    if (!nullToAbsent || collectionId != null) {
      map['collection_id'] = Variable<String>(collectionId);
    }
    if (!nullToAbsent || locationLat != null) {
      map['location_lat'] = Variable<double>(locationLat);
    }
    if (!nullToAbsent || locationLng != null) {
      map['location_lng'] = Variable<double>(locationLng);
    }
    map['is_private'] = Variable<bool>(isPrivate);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || imageOriginal != null) {
      map['image_original'] = Variable<String>(imageOriginal);
    }
    if (!nullToAbsent || imageOriginalRemoteObjectKey != null) {
      map['image_original_remote_object_key'] =
          Variable<String>(imageOriginalRemoteObjectKey);
    }
    if (!nullToAbsent || imageOriginalRemoteDownloadUrl != null) {
      map['image_original_remote_download_url'] =
          Variable<String>(imageOriginalRemoteDownloadUrl);
    }
    if (!nullToAbsent || imageOriginalUploadedAt != null) {
      map['image_original_uploaded_at'] =
          Variable<String>(imageOriginalUploadedAt);
    }
    if (!nullToAbsent || imageCorrected != null) {
      map['image_corrected'] = Variable<String>(imageCorrected);
    }
    return map;
  }

  TicketsCompanion toCompanion(bool nullToAbsent) {
    return TicketsCompanion(
      id: Value(id),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      title: Value(title),
      type: Value(type),
      ticketDate: ticketDate == null && nullToAbsent
          ? const Value.absent()
          : Value(ticketDate),
      expireDate: expireDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expireDate),
      ocrRawText: Value(ocrRawText),
      ocrEditedText: Value(ocrEditedText),
      aiSummary: Value(aiSummary),
      remark: Value(remark),
      tags: Value(tags),
      collectionId: collectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(collectionId),
      locationLat: locationLat == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLat),
      locationLng: locationLng == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLng),
      isPrivate: Value(isPrivate),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      imageOriginal: imageOriginal == null && nullToAbsent
          ? const Value.absent()
          : Value(imageOriginal),
      imageOriginalRemoteObjectKey:
          imageOriginalRemoteObjectKey == null && nullToAbsent
              ? const Value.absent()
              : Value(imageOriginalRemoteObjectKey),
      imageOriginalRemoteDownloadUrl:
          imageOriginalRemoteDownloadUrl == null && nullToAbsent
              ? const Value.absent()
              : Value(imageOriginalRemoteDownloadUrl),
      imageOriginalUploadedAt: imageOriginalUploadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(imageOriginalUploadedAt),
      imageCorrected: imageCorrected == null && nullToAbsent
          ? const Value.absent()
          : Value(imageCorrected),
    );
  }

  factory Ticket.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ticket(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      ticketDate: serializer.fromJson<String?>(json['ticketDate']),
      expireDate: serializer.fromJson<String?>(json['expireDate']),
      ocrRawText: serializer.fromJson<String>(json['ocrRawText']),
      ocrEditedText: serializer.fromJson<String>(json['ocrEditedText']),
      aiSummary: serializer.fromJson<String>(json['aiSummary']),
      remark: serializer.fromJson<String>(json['remark']),
      tags: serializer.fromJson<String>(json['tags']),
      collectionId: serializer.fromJson<String?>(json['collectionId']),
      locationLat: serializer.fromJson<double?>(json['locationLat']),
      locationLng: serializer.fromJson<double?>(json['locationLng']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      imageOriginal: serializer.fromJson<String?>(json['imageOriginal']),
      imageOriginalRemoteObjectKey:
          serializer.fromJson<String?>(json['imageOriginalRemoteObjectKey']),
      imageOriginalRemoteDownloadUrl:
          serializer.fromJson<String?>(json['imageOriginalRemoteDownloadUrl']),
      imageOriginalUploadedAt:
          serializer.fromJson<String?>(json['imageOriginalUploadedAt']),
      imageCorrected: serializer.fromJson<String?>(json['imageCorrected']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'ticketDate': serializer.toJson<String?>(ticketDate),
      'expireDate': serializer.toJson<String?>(expireDate),
      'ocrRawText': serializer.toJson<String>(ocrRawText),
      'ocrEditedText': serializer.toJson<String>(ocrEditedText),
      'aiSummary': serializer.toJson<String>(aiSummary),
      'remark': serializer.toJson<String>(remark),
      'tags': serializer.toJson<String>(tags),
      'collectionId': serializer.toJson<String?>(collectionId),
      'locationLat': serializer.toJson<double?>(locationLat),
      'locationLng': serializer.toJson<double?>(locationLng),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'imageOriginal': serializer.toJson<String?>(imageOriginal),
      'imageOriginalRemoteObjectKey':
          serializer.toJson<String?>(imageOriginalRemoteObjectKey),
      'imageOriginalRemoteDownloadUrl':
          serializer.toJson<String?>(imageOriginalRemoteDownloadUrl),
      'imageOriginalUploadedAt':
          serializer.toJson<String?>(imageOriginalUploadedAt),
      'imageCorrected': serializer.toJson<String?>(imageCorrected),
    };
  }

  Ticket copyWith(
          {String? id,
          Value<String?> userId = const Value.absent(),
          String? title,
          String? type,
          Value<String?> ticketDate = const Value.absent(),
          Value<String?> expireDate = const Value.absent(),
          String? ocrRawText,
          String? ocrEditedText,
          String? aiSummary,
          String? remark,
          String? tags,
          Value<String?> collectionId = const Value.absent(),
          Value<double?> locationLat = const Value.absent(),
          Value<double?> locationLng = const Value.absent(),
          bool? isPrivate,
          bool? isDeleted,
          Value<String?> deletedAt = const Value.absent(),
          String? createdAt,
          String? updatedAt,
          Value<String?> imageOriginal = const Value.absent(),
          Value<String?> imageOriginalRemoteObjectKey = const Value.absent(),
          Value<String?> imageOriginalRemoteDownloadUrl = const Value.absent(),
          Value<String?> imageOriginalUploadedAt = const Value.absent(),
          Value<String?> imageCorrected = const Value.absent()}) =>
      Ticket(
        id: id ?? this.id,
        userId: userId.present ? userId.value : this.userId,
        title: title ?? this.title,
        type: type ?? this.type,
        ticketDate: ticketDate.present ? ticketDate.value : this.ticketDate,
        expireDate: expireDate.present ? expireDate.value : this.expireDate,
        ocrRawText: ocrRawText ?? this.ocrRawText,
        ocrEditedText: ocrEditedText ?? this.ocrEditedText,
        aiSummary: aiSummary ?? this.aiSummary,
        remark: remark ?? this.remark,
        tags: tags ?? this.tags,
        collectionId:
            collectionId.present ? collectionId.value : this.collectionId,
        locationLat: locationLat.present ? locationLat.value : this.locationLat,
        locationLng: locationLng.present ? locationLng.value : this.locationLng,
        isPrivate: isPrivate ?? this.isPrivate,
        isDeleted: isDeleted ?? this.isDeleted,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        imageOriginal:
            imageOriginal.present ? imageOriginal.value : this.imageOriginal,
        imageOriginalRemoteObjectKey: imageOriginalRemoteObjectKey.present
            ? imageOriginalRemoteObjectKey.value
            : this.imageOriginalRemoteObjectKey,
        imageOriginalRemoteDownloadUrl: imageOriginalRemoteDownloadUrl.present
            ? imageOriginalRemoteDownloadUrl.value
            : this.imageOriginalRemoteDownloadUrl,
        imageOriginalUploadedAt: imageOriginalUploadedAt.present
            ? imageOriginalUploadedAt.value
            : this.imageOriginalUploadedAt,
        imageCorrected:
            imageCorrected.present ? imageCorrected.value : this.imageCorrected,
      );
  Ticket copyWithCompanion(TicketsCompanion data) {
    return Ticket(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      ticketDate:
          data.ticketDate.present ? data.ticketDate.value : this.ticketDate,
      expireDate:
          data.expireDate.present ? data.expireDate.value : this.expireDate,
      ocrRawText:
          data.ocrRawText.present ? data.ocrRawText.value : this.ocrRawText,
      ocrEditedText: data.ocrEditedText.present
          ? data.ocrEditedText.value
          : this.ocrEditedText,
      aiSummary: data.aiSummary.present ? data.aiSummary.value : this.aiSummary,
      remark: data.remark.present ? data.remark.value : this.remark,
      tags: data.tags.present ? data.tags.value : this.tags,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      locationLat:
          data.locationLat.present ? data.locationLat.value : this.locationLat,
      locationLng:
          data.locationLng.present ? data.locationLng.value : this.locationLng,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      imageOriginal: data.imageOriginal.present
          ? data.imageOriginal.value
          : this.imageOriginal,
      imageOriginalRemoteObjectKey: data.imageOriginalRemoteObjectKey.present
          ? data.imageOriginalRemoteObjectKey.value
          : this.imageOriginalRemoteObjectKey,
      imageOriginalRemoteDownloadUrl:
          data.imageOriginalRemoteDownloadUrl.present
              ? data.imageOriginalRemoteDownloadUrl.value
              : this.imageOriginalRemoteDownloadUrl,
      imageOriginalUploadedAt: data.imageOriginalUploadedAt.present
          ? data.imageOriginalUploadedAt.value
          : this.imageOriginalUploadedAt,
      imageCorrected: data.imageCorrected.present
          ? data.imageCorrected.value
          : this.imageCorrected,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ticket(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('ticketDate: $ticketDate, ')
          ..write('expireDate: $expireDate, ')
          ..write('ocrRawText: $ocrRawText, ')
          ..write('ocrEditedText: $ocrEditedText, ')
          ..write('aiSummary: $aiSummary, ')
          ..write('remark: $remark, ')
          ..write('tags: $tags, ')
          ..write('collectionId: $collectionId, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLng: $locationLng, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imageOriginal: $imageOriginal, ')
          ..write(
              'imageOriginalRemoteObjectKey: $imageOriginalRemoteObjectKey, ')
          ..write(
              'imageOriginalRemoteDownloadUrl: $imageOriginalRemoteDownloadUrl, ')
          ..write('imageOriginalUploadedAt: $imageOriginalUploadedAt, ')
          ..write('imageCorrected: $imageCorrected')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        userId,
        title,
        type,
        ticketDate,
        expireDate,
        ocrRawText,
        ocrEditedText,
        aiSummary,
        remark,
        tags,
        collectionId,
        locationLat,
        locationLng,
        isPrivate,
        isDeleted,
        deletedAt,
        createdAt,
        updatedAt,
        imageOriginal,
        imageOriginalRemoteObjectKey,
        imageOriginalRemoteDownloadUrl,
        imageOriginalUploadedAt,
        imageCorrected
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ticket &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.type == this.type &&
          other.ticketDate == this.ticketDate &&
          other.expireDate == this.expireDate &&
          other.ocrRawText == this.ocrRawText &&
          other.ocrEditedText == this.ocrEditedText &&
          other.aiSummary == this.aiSummary &&
          other.remark == this.remark &&
          other.tags == this.tags &&
          other.collectionId == this.collectionId &&
          other.locationLat == this.locationLat &&
          other.locationLng == this.locationLng &&
          other.isPrivate == this.isPrivate &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.imageOriginal == this.imageOriginal &&
          other.imageOriginalRemoteObjectKey ==
              this.imageOriginalRemoteObjectKey &&
          other.imageOriginalRemoteDownloadUrl ==
              this.imageOriginalRemoteDownloadUrl &&
          other.imageOriginalUploadedAt == this.imageOriginalUploadedAt &&
          other.imageCorrected == this.imageCorrected);
}

class TicketsCompanion extends UpdateCompanion<Ticket> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> title;
  final Value<String> type;
  final Value<String?> ticketDate;
  final Value<String?> expireDate;
  final Value<String> ocrRawText;
  final Value<String> ocrEditedText;
  final Value<String> aiSummary;
  final Value<String> remark;
  final Value<String> tags;
  final Value<String?> collectionId;
  final Value<double?> locationLat;
  final Value<double?> locationLng;
  final Value<bool> isPrivate;
  final Value<bool> isDeleted;
  final Value<String?> deletedAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> imageOriginal;
  final Value<String?> imageOriginalRemoteObjectKey;
  final Value<String?> imageOriginalRemoteDownloadUrl;
  final Value<String?> imageOriginalUploadedAt;
  final Value<String?> imageCorrected;
  final Value<int> rowid;
  const TicketsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.ticketDate = const Value.absent(),
    this.expireDate = const Value.absent(),
    this.ocrRawText = const Value.absent(),
    this.ocrEditedText = const Value.absent(),
    this.aiSummary = const Value.absent(),
    this.remark = const Value.absent(),
    this.tags = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.locationLat = const Value.absent(),
    this.locationLng = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.imageOriginal = const Value.absent(),
    this.imageOriginalRemoteObjectKey = const Value.absent(),
    this.imageOriginalRemoteDownloadUrl = const Value.absent(),
    this.imageOriginalUploadedAt = const Value.absent(),
    this.imageCorrected = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TicketsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String title,
    required String type,
    this.ticketDate = const Value.absent(),
    this.expireDate = const Value.absent(),
    this.ocrRawText = const Value.absent(),
    this.ocrEditedText = const Value.absent(),
    this.aiSummary = const Value.absent(),
    this.remark = const Value.absent(),
    this.tags = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.locationLat = const Value.absent(),
    this.locationLng = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.imageOriginal = const Value.absent(),
    this.imageOriginalRemoteObjectKey = const Value.absent(),
    this.imageOriginalRemoteDownloadUrl = const Value.absent(),
    this.imageOriginalUploadedAt = const Value.absent(),
    this.imageCorrected = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        type = Value(type),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Ticket> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? ticketDate,
    Expression<String>? expireDate,
    Expression<String>? ocrRawText,
    Expression<String>? ocrEditedText,
    Expression<String>? aiSummary,
    Expression<String>? remark,
    Expression<String>? tags,
    Expression<String>? collectionId,
    Expression<double>? locationLat,
    Expression<double>? locationLng,
    Expression<bool>? isPrivate,
    Expression<bool>? isDeleted,
    Expression<String>? deletedAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? imageOriginal,
    Expression<String>? imageOriginalRemoteObjectKey,
    Expression<String>? imageOriginalRemoteDownloadUrl,
    Expression<String>? imageOriginalUploadedAt,
    Expression<String>? imageCorrected,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (ticketDate != null) 'ticket_date': ticketDate,
      if (expireDate != null) 'expire_date': expireDate,
      if (ocrRawText != null) 'ocr_raw_text': ocrRawText,
      if (ocrEditedText != null) 'ocr_edited_text': ocrEditedText,
      if (aiSummary != null) 'ai_summary': aiSummary,
      if (remark != null) 'remark': remark,
      if (tags != null) 'tags': tags,
      if (collectionId != null) 'collection_id': collectionId,
      if (locationLat != null) 'location_lat': locationLat,
      if (locationLng != null) 'location_lng': locationLng,
      if (isPrivate != null) 'is_private': isPrivate,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (imageOriginal != null) 'image_original': imageOriginal,
      if (imageOriginalRemoteObjectKey != null)
        'image_original_remote_object_key': imageOriginalRemoteObjectKey,
      if (imageOriginalRemoteDownloadUrl != null)
        'image_original_remote_download_url': imageOriginalRemoteDownloadUrl,
      if (imageOriginalUploadedAt != null)
        'image_original_uploaded_at': imageOriginalUploadedAt,
      if (imageCorrected != null) 'image_corrected': imageCorrected,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TicketsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? userId,
      Value<String>? title,
      Value<String>? type,
      Value<String?>? ticketDate,
      Value<String?>? expireDate,
      Value<String>? ocrRawText,
      Value<String>? ocrEditedText,
      Value<String>? aiSummary,
      Value<String>? remark,
      Value<String>? tags,
      Value<String?>? collectionId,
      Value<double?>? locationLat,
      Value<double?>? locationLng,
      Value<bool>? isPrivate,
      Value<bool>? isDeleted,
      Value<String?>? deletedAt,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? imageOriginal,
      Value<String?>? imageOriginalRemoteObjectKey,
      Value<String?>? imageOriginalRemoteDownloadUrl,
      Value<String?>? imageOriginalUploadedAt,
      Value<String?>? imageCorrected,
      Value<int>? rowid}) {
    return TicketsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      type: type ?? this.type,
      ticketDate: ticketDate ?? this.ticketDate,
      expireDate: expireDate ?? this.expireDate,
      ocrRawText: ocrRawText ?? this.ocrRawText,
      ocrEditedText: ocrEditedText ?? this.ocrEditedText,
      aiSummary: aiSummary ?? this.aiSummary,
      remark: remark ?? this.remark,
      tags: tags ?? this.tags,
      collectionId: collectionId ?? this.collectionId,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      isPrivate: isPrivate ?? this.isPrivate,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageOriginal: imageOriginal ?? this.imageOriginal,
      imageOriginalRemoteObjectKey:
          imageOriginalRemoteObjectKey ?? this.imageOriginalRemoteObjectKey,
      imageOriginalRemoteDownloadUrl:
          imageOriginalRemoteDownloadUrl ?? this.imageOriginalRemoteDownloadUrl,
      imageOriginalUploadedAt:
          imageOriginalUploadedAt ?? this.imageOriginalUploadedAt,
      imageCorrected: imageCorrected ?? this.imageCorrected,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (ticketDate.present) {
      map['ticket_date'] = Variable<String>(ticketDate.value);
    }
    if (expireDate.present) {
      map['expire_date'] = Variable<String>(expireDate.value);
    }
    if (ocrRawText.present) {
      map['ocr_raw_text'] = Variable<String>(ocrRawText.value);
    }
    if (ocrEditedText.present) {
      map['ocr_edited_text'] = Variable<String>(ocrEditedText.value);
    }
    if (aiSummary.present) {
      map['ai_summary'] = Variable<String>(aiSummary.value);
    }
    if (remark.present) {
      map['remark'] = Variable<String>(remark.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<String>(collectionId.value);
    }
    if (locationLat.present) {
      map['location_lat'] = Variable<double>(locationLat.value);
    }
    if (locationLng.present) {
      map['location_lng'] = Variable<double>(locationLng.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (imageOriginal.present) {
      map['image_original'] = Variable<String>(imageOriginal.value);
    }
    if (imageOriginalRemoteObjectKey.present) {
      map['image_original_remote_object_key'] =
          Variable<String>(imageOriginalRemoteObjectKey.value);
    }
    if (imageOriginalRemoteDownloadUrl.present) {
      map['image_original_remote_download_url'] =
          Variable<String>(imageOriginalRemoteDownloadUrl.value);
    }
    if (imageOriginalUploadedAt.present) {
      map['image_original_uploaded_at'] =
          Variable<String>(imageOriginalUploadedAt.value);
    }
    if (imageCorrected.present) {
      map['image_corrected'] = Variable<String>(imageCorrected.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TicketsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('ticketDate: $ticketDate, ')
          ..write('expireDate: $expireDate, ')
          ..write('ocrRawText: $ocrRawText, ')
          ..write('ocrEditedText: $ocrEditedText, ')
          ..write('aiSummary: $aiSummary, ')
          ..write('remark: $remark, ')
          ..write('tags: $tags, ')
          ..write('collectionId: $collectionId, ')
          ..write('locationLat: $locationLat, ')
          ..write('locationLng: $locationLng, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('imageOriginal: $imageOriginal, ')
          ..write(
              'imageOriginalRemoteObjectKey: $imageOriginalRemoteObjectKey, ')
          ..write(
              'imageOriginalRemoteDownloadUrl: $imageOriginalRemoteDownloadUrl, ')
          ..write('imageOriginalUploadedAt: $imageOriginalUploadedAt, ')
          ..write('imageCorrected: $imageCorrected, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('#0D9488'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, userId, name, color, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(Insertable<Tag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final String? userId;
  final String name;
  final String color;
  final String createdAt;
  const Tag(
      {required this.id,
      this.userId,
      required this.name,
      required this.color,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['color'] = Variable<String>(color);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      name: Value(name),
      color: Value(color),
      createdAt: Value(createdAt),
    );
  }

  factory Tag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String>(json['color']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String>(color),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  Tag copyWith(
          {String? id,
          Value<String?> userId = const Value.absent(),
          String? name,
          String? color,
          String? createdAt}) =>
      Tag(
        id: id ?? this.id,
        userId: userId.present ? userId.value : this.userId,
        name: name ?? this.name,
        color: color ?? this.color,
        createdAt: createdAt ?? this.createdAt,
      );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, name, color, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.color == this.color &&
          other.createdAt == this.createdAt);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<String> color;
  final Value<String> createdAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        createdAt = Value(createdAt);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? color,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? userId,
      Value<String>? name,
      Value<String>? color,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return TagsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, Collection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _coverImageMeta =
      const VerificationMeta('coverImage');
  @override
  late final GeneratedColumn<String> coverImage = GeneratedColumn<String>(
      'cover_image', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, name, coverImage, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(Insertable<Collection> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cover_image')) {
      context.handle(
          _coverImageMeta,
          coverImage.isAcceptableOrUnknown(
              data['cover_image']!, _coverImageMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Collection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Collection(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      coverImage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cover_image']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class Collection extends DataClass implements Insertable<Collection> {
  final String id;
  final String? userId;
  final String name;
  final String? coverImage;
  final String createdAt;
  const Collection(
      {required this.id,
      this.userId,
      required this.name,
      this.coverImage,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || coverImage != null) {
      map['cover_image'] = Variable<String>(coverImage);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      name: Value(name),
      coverImage: coverImage == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImage),
      createdAt: Value(createdAt),
    );
  }

  factory Collection.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Collection(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      coverImage: serializer.fromJson<String?>(json['coverImage']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'coverImage': serializer.toJson<String?>(coverImage),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  Collection copyWith(
          {String? id,
          Value<String?> userId = const Value.absent(),
          String? name,
          Value<String?> coverImage = const Value.absent(),
          String? createdAt}) =>
      Collection(
        id: id ?? this.id,
        userId: userId.present ? userId.value : this.userId,
        name: name ?? this.name,
        coverImage: coverImage.present ? coverImage.value : this.coverImage,
        createdAt: createdAt ?? this.createdAt,
      );
  Collection copyWithCompanion(CollectionsCompanion data) {
    return Collection(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      coverImage:
          data.coverImage.present ? data.coverImage.value : this.coverImage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Collection(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('coverImage: $coverImage, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, name, coverImage, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Collection &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.coverImage == this.coverImage &&
          other.createdAt == this.createdAt);
}

class CollectionsCompanion extends UpdateCompanion<Collection> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<String?> coverImage;
  final Value<String> createdAt;
  final Value<int> rowid;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.coverImage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectionsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    this.coverImage = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        createdAt = Value(createdAt);
  static Insertable<Collection> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? coverImage,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (coverImage != null) 'cover_image': coverImage,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectionsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? userId,
      Value<String>? name,
      Value<String?>? coverImage,
      Value<String>? createdAt,
      Value<int>? rowid}) {
    return CollectionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      coverImage: coverImage ?? this.coverImage,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (coverImage.present) {
      map['cover_image'] = Variable<String>(coverImage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('coverImage: $coverImage, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncTasksTable extends SyncTasks
    with TableInfo<$SyncTasksTable, SyncTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _attemptCountMeta =
      const VerificationMeta('attemptCount');
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
      'attempt_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nextRetryAtMeta =
      const VerificationMeta('nextRetryAt');
  @override
  late final GeneratedColumn<String> nextRetryAt = GeneratedColumn<String>(
      'next_retry_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        type,
        status,
        attemptCount,
        payload,
        lastError,
        nextRetryAt,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_tasks';
  @override
  VerificationContext validateIntegrity(Insertable<SyncTask> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
          _attemptCountMeta,
          attemptCount.isAcceptableOrUnknown(
              data['attempt_count']!, _attemptCountMeta));
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
          _nextRetryAtMeta,
          nextRetryAt.isAcceptableOrUnknown(
              data['next_retry_at']!, _nextRetryAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncTask(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      attemptCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempt_count'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      nextRetryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}next_retry_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SyncTasksTable createAlias(String alias) {
    return $SyncTasksTable(attachedDatabase, alias);
  }
}

class SyncTask extends DataClass implements Insertable<SyncTask> {
  final String id;
  final String type;
  final String status;
  final int attemptCount;
  final String? payload;
  final String? lastError;
  final String? nextRetryAt;
  final String createdAt;
  final String updatedAt;
  const SyncTask(
      {required this.id,
      required this.type,
      required this.status,
      required this.attemptCount,
      this.payload,
      this.lastError,
      this.nextRetryAt,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<String>(nextRetryAt);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  SyncTasksCompanion toCompanion(bool nullToAbsent) {
    return SyncTasksCompanion(
      id: Value(id),
      type: Value(type),
      status: Value(status),
      attemptCount: Value(attemptCount),
      payload: payload == null && nullToAbsent
          ? const Value.absent()
          : Value(payload),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncTask.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncTask(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      payload: serializer.fromJson<String?>(json['payload']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      nextRetryAt: serializer.fromJson<String?>(json['nextRetryAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'payload': serializer.toJson<String?>(payload),
      'lastError': serializer.toJson<String?>(lastError),
      'nextRetryAt': serializer.toJson<String?>(nextRetryAt),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  SyncTask copyWith(
          {String? id,
          String? type,
          String? status,
          int? attemptCount,
          Value<String?> payload = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          Value<String?> nextRetryAt = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      SyncTask(
        id: id ?? this.id,
        type: type ?? this.type,
        status: status ?? this.status,
        attemptCount: attemptCount ?? this.attemptCount,
        payload: payload.present ? payload.value : this.payload,
        lastError: lastError.present ? lastError.value : this.lastError,
        nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SyncTask copyWithCompanion(SyncTasksCompanion data) {
    return SyncTask(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      payload: data.payload.present ? data.payload.value : this.payload,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncTask(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('payload: $payload, ')
          ..write('lastError: $lastError, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, status, attemptCount, payload,
      lastError, nextRetryAt, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncTask &&
          other.id == this.id &&
          other.type == this.type &&
          other.status == this.status &&
          other.attemptCount == this.attemptCount &&
          other.payload == this.payload &&
          other.lastError == this.lastError &&
          other.nextRetryAt == this.nextRetryAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SyncTasksCompanion extends UpdateCompanion<SyncTask> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> status;
  final Value<int> attemptCount;
  final Value<String?> payload;
  final Value<String?> lastError;
  final Value<String?> nextRetryAt;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const SyncTasksCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.payload = const Value.absent(),
    this.lastError = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncTasksCompanion.insert({
    required String id,
    required String type,
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.payload = const Value.absent(),
    this.lastError = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        type = Value(type),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SyncTask> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? status,
    Expression<int>? attemptCount,
    Expression<String>? payload,
    Expression<String>? lastError,
    Expression<String>? nextRetryAt,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (payload != null) 'payload': payload,
      if (lastError != null) 'last_error': lastError,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncTasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? type,
      Value<String>? status,
      Value<int>? attemptCount,
      Value<String?>? payload,
      Value<String?>? lastError,
      Value<String?>? nextRetryAt,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return SyncTasksCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      payload: payload ?? this.payload,
      lastError: lastError ?? this.lastError,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<String>(nextRetryAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncTasksCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('payload: $payload, ')
          ..write('lastError: $lastError, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TicketsTable tickets = $TicketsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $SyncTasksTable syncTasks = $SyncTasksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [tickets, tags, collections, syncTasks];
}

typedef $$TicketsTableCreateCompanionBuilder = TicketsCompanion Function({
  required String id,
  Value<String?> userId,
  required String title,
  required String type,
  Value<String?> ticketDate,
  Value<String?> expireDate,
  Value<String> ocrRawText,
  Value<String> ocrEditedText,
  Value<String> aiSummary,
  Value<String> remark,
  Value<String> tags,
  Value<String?> collectionId,
  Value<double?> locationLat,
  Value<double?> locationLng,
  Value<bool> isPrivate,
  Value<bool> isDeleted,
  Value<String?> deletedAt,
  required String createdAt,
  required String updatedAt,
  Value<String?> imageOriginal,
  Value<String?> imageOriginalRemoteObjectKey,
  Value<String?> imageOriginalRemoteDownloadUrl,
  Value<String?> imageOriginalUploadedAt,
  Value<String?> imageCorrected,
  Value<int> rowid,
});
typedef $$TicketsTableUpdateCompanionBuilder = TicketsCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> title,
  Value<String> type,
  Value<String?> ticketDate,
  Value<String?> expireDate,
  Value<String> ocrRawText,
  Value<String> ocrEditedText,
  Value<String> aiSummary,
  Value<String> remark,
  Value<String> tags,
  Value<String?> collectionId,
  Value<double?> locationLat,
  Value<double?> locationLng,
  Value<bool> isPrivate,
  Value<bool> isDeleted,
  Value<String?> deletedAt,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> imageOriginal,
  Value<String?> imageOriginalRemoteObjectKey,
  Value<String?> imageOriginalRemoteDownloadUrl,
  Value<String?> imageOriginalUploadedAt,
  Value<String?> imageCorrected,
  Value<int> rowid,
});

class $$TicketsTableFilterComposer
    extends Composer<_$AppDatabase, $TicketsTable> {
  $$TicketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ticketDate => $composableBuilder(
      column: $table.ticketDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expireDate => $composableBuilder(
      column: $table.expireDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ocrRawText => $composableBuilder(
      column: $table.ocrRawText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ocrEditedText => $composableBuilder(
      column: $table.ocrEditedText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get aiSummary => $composableBuilder(
      column: $table.aiSummary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remark => $composableBuilder(
      column: $table.remark, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get collectionId => $composableBuilder(
      column: $table.collectionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get locationLat => $composableBuilder(
      column: $table.locationLat, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get locationLng => $composableBuilder(
      column: $table.locationLng, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPrivate => $composableBuilder(
      column: $table.isPrivate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageOriginal => $composableBuilder(
      column: $table.imageOriginal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageOriginalRemoteObjectKey => $composableBuilder(
      column: $table.imageOriginalRemoteObjectKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageOriginalRemoteDownloadUrl =>
      $composableBuilder(
          column: $table.imageOriginalRemoteDownloadUrl,
          builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageOriginalUploadedAt => $composableBuilder(
      column: $table.imageOriginalUploadedAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageCorrected => $composableBuilder(
      column: $table.imageCorrected,
      builder: (column) => ColumnFilters(column));
}

class $$TicketsTableOrderingComposer
    extends Composer<_$AppDatabase, $TicketsTable> {
  $$TicketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ticketDate => $composableBuilder(
      column: $table.ticketDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expireDate => $composableBuilder(
      column: $table.expireDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ocrRawText => $composableBuilder(
      column: $table.ocrRawText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ocrEditedText => $composableBuilder(
      column: $table.ocrEditedText,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aiSummary => $composableBuilder(
      column: $table.aiSummary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remark => $composableBuilder(
      column: $table.remark, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get collectionId => $composableBuilder(
      column: $table.collectionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get locationLat => $composableBuilder(
      column: $table.locationLat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get locationLng => $composableBuilder(
      column: $table.locationLng, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
      column: $table.isPrivate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageOriginal => $composableBuilder(
      column: $table.imageOriginal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageOriginalRemoteObjectKey =>
      $composableBuilder(
          column: $table.imageOriginalRemoteObjectKey,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageOriginalRemoteDownloadUrl =>
      $composableBuilder(
          column: $table.imageOriginalRemoteDownloadUrl,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageOriginalUploadedAt => $composableBuilder(
      column: $table.imageOriginalUploadedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageCorrected => $composableBuilder(
      column: $table.imageCorrected,
      builder: (column) => ColumnOrderings(column));
}

class $$TicketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TicketsTable> {
  $$TicketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get ticketDate => $composableBuilder(
      column: $table.ticketDate, builder: (column) => column);

  GeneratedColumn<String> get expireDate => $composableBuilder(
      column: $table.expireDate, builder: (column) => column);

  GeneratedColumn<String> get ocrRawText => $composableBuilder(
      column: $table.ocrRawText, builder: (column) => column);

  GeneratedColumn<String> get ocrEditedText => $composableBuilder(
      column: $table.ocrEditedText, builder: (column) => column);

  GeneratedColumn<String> get aiSummary =>
      $composableBuilder(column: $table.aiSummary, builder: (column) => column);

  GeneratedColumn<String> get remark =>
      $composableBuilder(column: $table.remark, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get collectionId => $composableBuilder(
      column: $table.collectionId, builder: (column) => column);

  GeneratedColumn<double> get locationLat => $composableBuilder(
      column: $table.locationLat, builder: (column) => column);

  GeneratedColumn<double> get locationLng => $composableBuilder(
      column: $table.locationLng, builder: (column) => column);

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get imageOriginal => $composableBuilder(
      column: $table.imageOriginal, builder: (column) => column);

  GeneratedColumn<String> get imageOriginalRemoteObjectKey =>
      $composableBuilder(
          column: $table.imageOriginalRemoteObjectKey,
          builder: (column) => column);

  GeneratedColumn<String> get imageOriginalRemoteDownloadUrl =>
      $composableBuilder(
          column: $table.imageOriginalRemoteDownloadUrl,
          builder: (column) => column);

  GeneratedColumn<String> get imageOriginalUploadedAt => $composableBuilder(
      column: $table.imageOriginalUploadedAt, builder: (column) => column);

  GeneratedColumn<String> get imageCorrected => $composableBuilder(
      column: $table.imageCorrected, builder: (column) => column);
}

class $$TicketsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TicketsTable,
    Ticket,
    $$TicketsTableFilterComposer,
    $$TicketsTableOrderingComposer,
    $$TicketsTableAnnotationComposer,
    $$TicketsTableCreateCompanionBuilder,
    $$TicketsTableUpdateCompanionBuilder,
    (Ticket, BaseReferences<_$AppDatabase, $TicketsTable, Ticket>),
    Ticket,
    PrefetchHooks Function()> {
  $$TicketsTableTableManager(_$AppDatabase db, $TicketsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TicketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TicketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TicketsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> ticketDate = const Value.absent(),
            Value<String?> expireDate = const Value.absent(),
            Value<String> ocrRawText = const Value.absent(),
            Value<String> ocrEditedText = const Value.absent(),
            Value<String> aiSummary = const Value.absent(),
            Value<String> remark = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<String?> collectionId = const Value.absent(),
            Value<double?> locationLat = const Value.absent(),
            Value<double?> locationLng = const Value.absent(),
            Value<bool> isPrivate = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> deletedAt = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> imageOriginal = const Value.absent(),
            Value<String?> imageOriginalRemoteObjectKey = const Value.absent(),
            Value<String?> imageOriginalRemoteDownloadUrl =
                const Value.absent(),
            Value<String?> imageOriginalUploadedAt = const Value.absent(),
            Value<String?> imageCorrected = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TicketsCompanion(
            id: id,
            userId: userId,
            title: title,
            type: type,
            ticketDate: ticketDate,
            expireDate: expireDate,
            ocrRawText: ocrRawText,
            ocrEditedText: ocrEditedText,
            aiSummary: aiSummary,
            remark: remark,
            tags: tags,
            collectionId: collectionId,
            locationLat: locationLat,
            locationLng: locationLng,
            isPrivate: isPrivate,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            imageOriginal: imageOriginal,
            imageOriginalRemoteObjectKey: imageOriginalRemoteObjectKey,
            imageOriginalRemoteDownloadUrl: imageOriginalRemoteDownloadUrl,
            imageOriginalUploadedAt: imageOriginalUploadedAt,
            imageCorrected: imageCorrected,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> userId = const Value.absent(),
            required String title,
            required String type,
            Value<String?> ticketDate = const Value.absent(),
            Value<String?> expireDate = const Value.absent(),
            Value<String> ocrRawText = const Value.absent(),
            Value<String> ocrEditedText = const Value.absent(),
            Value<String> aiSummary = const Value.absent(),
            Value<String> remark = const Value.absent(),
            Value<String> tags = const Value.absent(),
            Value<String?> collectionId = const Value.absent(),
            Value<double?> locationLat = const Value.absent(),
            Value<double?> locationLng = const Value.absent(),
            Value<bool> isPrivate = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> deletedAt = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> imageOriginal = const Value.absent(),
            Value<String?> imageOriginalRemoteObjectKey = const Value.absent(),
            Value<String?> imageOriginalRemoteDownloadUrl =
                const Value.absent(),
            Value<String?> imageOriginalUploadedAt = const Value.absent(),
            Value<String?> imageCorrected = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TicketsCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            type: type,
            ticketDate: ticketDate,
            expireDate: expireDate,
            ocrRawText: ocrRawText,
            ocrEditedText: ocrEditedText,
            aiSummary: aiSummary,
            remark: remark,
            tags: tags,
            collectionId: collectionId,
            locationLat: locationLat,
            locationLng: locationLng,
            isPrivate: isPrivate,
            isDeleted: isDeleted,
            deletedAt: deletedAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            imageOriginal: imageOriginal,
            imageOriginalRemoteObjectKey: imageOriginalRemoteObjectKey,
            imageOriginalRemoteDownloadUrl: imageOriginalRemoteDownloadUrl,
            imageOriginalUploadedAt: imageOriginalUploadedAt,
            imageCorrected: imageCorrected,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TicketsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TicketsTable,
    Ticket,
    $$TicketsTableFilterComposer,
    $$TicketsTableOrderingComposer,
    $$TicketsTableAnnotationComposer,
    $$TicketsTableCreateCompanionBuilder,
    $$TicketsTableUpdateCompanionBuilder,
    (Ticket, BaseReferences<_$AppDatabase, $TicketsTable, Ticket>),
    Ticket,
    PrefetchHooks Function()>;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  Value<String?> userId,
  required String name,
  Value<String> color,
  required String createdAt,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> name,
  Value<String> color,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TagsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TagsTable,
    Tag,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
    Tag,
    PrefetchHooks Function()> {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> color = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TagsCompanion(
            id: id,
            userId: userId,
            name: name,
            color: color,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> userId = const Value.absent(),
            required String name,
            Value<String> color = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TagsCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            color: color,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TagsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TagsTable,
    Tag,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
    Tag,
    PrefetchHooks Function()>;
typedef $$CollectionsTableCreateCompanionBuilder = CollectionsCompanion
    Function({
  required String id,
  Value<String?> userId,
  required String name,
  Value<String?> coverImage,
  required String createdAt,
  Value<int> rowid,
});
typedef $$CollectionsTableUpdateCompanionBuilder = CollectionsCompanion
    Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> name,
  Value<String?> coverImage,
  Value<String> createdAt,
  Value<int> rowid,
});

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverImage => $composableBuilder(
      column: $table.coverImage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverImage => $composableBuilder(
      column: $table.coverImage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get coverImage => $composableBuilder(
      column: $table.coverImage, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CollectionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CollectionsTable,
    Collection,
    $$CollectionsTableFilterComposer,
    $$CollectionsTableOrderingComposer,
    $$CollectionsTableAnnotationComposer,
    $$CollectionsTableCreateCompanionBuilder,
    $$CollectionsTableUpdateCompanionBuilder,
    (Collection, BaseReferences<_$AppDatabase, $CollectionsTable, Collection>),
    Collection,
    PrefetchHooks Function()> {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> userId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> coverImage = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CollectionsCompanion(
            id: id,
            userId: userId,
            name: name,
            coverImage: coverImage,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> userId = const Value.absent(),
            required String name,
            Value<String?> coverImage = const Value.absent(),
            required String createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CollectionsCompanion.insert(
            id: id,
            userId: userId,
            name: name,
            coverImage: coverImage,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CollectionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CollectionsTable,
    Collection,
    $$CollectionsTableFilterComposer,
    $$CollectionsTableOrderingComposer,
    $$CollectionsTableAnnotationComposer,
    $$CollectionsTableCreateCompanionBuilder,
    $$CollectionsTableUpdateCompanionBuilder,
    (Collection, BaseReferences<_$AppDatabase, $CollectionsTable, Collection>),
    Collection,
    PrefetchHooks Function()>;
typedef $$SyncTasksTableCreateCompanionBuilder = SyncTasksCompanion Function({
  required String id,
  required String type,
  Value<String> status,
  Value<int> attemptCount,
  Value<String?> payload,
  Value<String?> lastError,
  Value<String?> nextRetryAt,
  required String createdAt,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$SyncTasksTableUpdateCompanionBuilder = SyncTasksCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String> status,
  Value<int> attemptCount,
  Value<String?> payload,
  Value<String?> lastError,
  Value<String?> nextRetryAt,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$SyncTasksTableFilterComposer
    extends Composer<_$AppDatabase, $SyncTasksTable> {
  $$SyncTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncTasksTable> {
  $$SyncTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncTasksTable> {
  $$SyncTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
      column: $table.attemptCount, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncTasksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncTasksTable,
    SyncTask,
    $$SyncTasksTableFilterComposer,
    $$SyncTasksTableOrderingComposer,
    $$SyncTasksTableAnnotationComposer,
    $$SyncTasksTableCreateCompanionBuilder,
    $$SyncTasksTableUpdateCompanionBuilder,
    (SyncTask, BaseReferences<_$AppDatabase, $SyncTasksTable, SyncTask>),
    SyncTask,
    PrefetchHooks Function()> {
  $$SyncTasksTableTableManager(_$AppDatabase db, $SyncTasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attemptCount = const Value.absent(),
            Value<String?> payload = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> nextRetryAt = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncTasksCompanion(
            id: id,
            type: type,
            status: status,
            attemptCount: attemptCount,
            payload: payload,
            lastError: lastError,
            nextRetryAt: nextRetryAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String type,
            Value<String> status = const Value.absent(),
            Value<int> attemptCount = const Value.absent(),
            Value<String?> payload = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> nextRetryAt = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncTasksCompanion.insert(
            id: id,
            type: type,
            status: status,
            attemptCount: attemptCount,
            payload: payload,
            lastError: lastError,
            nextRetryAt: nextRetryAt,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncTasksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncTasksTable,
    SyncTask,
    $$SyncTasksTableFilterComposer,
    $$SyncTasksTableOrderingComposer,
    $$SyncTasksTableAnnotationComposer,
    $$SyncTasksTableCreateCompanionBuilder,
    $$SyncTasksTableUpdateCompanionBuilder,
    (SyncTask, BaseReferences<_$AppDatabase, $SyncTasksTable, SyncTask>),
    SyncTask,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TicketsTableTableManager get tickets =>
      $$TicketsTableTableManager(_db, _db.tickets);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$SyncTasksTableTableManager get syncTasks =>
      $$SyncTasksTableTableManager(_db, _db.syncTasks);
}
