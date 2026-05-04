class TicketCardRecord {
  const TicketCardRecord({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
    required this.summary,
    required this.isPrivate,
    required this.tagIds,
    required this.tagNames,
    required this.collectionId,
    required this.collectionName,
    required this.imageOriginalPath,
  });

  final String id;
  final String title;
  final String type;
  final String date;
  final String summary;
  final bool isPrivate;
  final List<String> tagIds;
  final List<String> tagNames;
  final String? collectionId;
  final String? collectionName;
  final String? imageOriginalPath;
}

class AppTag {
  const AppTag({required this.id, required this.name, required this.color});

  final String id;
  final String name;
  final String color;
}

class TicketCollection {
  const TicketCollection({required this.id, required this.name});

  final String id;
  final String name;
}

class TicketDetailRecord {
  const TicketDetailRecord({
    required this.id,
    required this.title,
    required this.type,
    required this.ticketDate,
    required this.expireDate,
    required this.summary,
    required this.ocrRawText,
    required this.ocrEditedText,
    required this.remark,
    required this.isPrivate,
    required this.tagNames,
    required this.collectionName,
    required this.imageOriginalPath,
    required this.imageOriginalRemoteDownloadUrl,
    required this.imageOriginalUploadedAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String type;
  final String? ticketDate;
  final String? expireDate;
  final String summary;
  final String ocrRawText;
  final String ocrEditedText;
  final String remark;
  final bool isPrivate;
  final List<String> tagNames;
  final String? collectionName;
  final String? imageOriginalPath;
  final String? imageOriginalRemoteDownloadUrl;
  final String? imageOriginalUploadedAt;
  final String updatedAt;
}

class TrashTicketRecord {
  const TrashTicketRecord({
    required this.id,
    required this.title,
    required this.type,
    required this.deletedAt,
    required this.summary,
    required this.isPrivate,
    required this.imageOriginalPath,
  });

  final String id;
  final String title;
  final String type;
  final String deletedAt;
  final String summary;
  final bool isPrivate;
  final String? imageOriginalPath;
}

class SyncTicketRecord {
  const SyncTicketRecord({
    required this.id,
    required this.userId,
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
    required this.isDeleted,
    required this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.imageOriginalPath,
    required this.imageOriginalRemoteObjectKey,
    required this.imageOriginalRemoteDownloadUrl,
    required this.imageOriginalUploadedAt,
    required this.imageOriginalByteSize,
    required this.imageCorrectedPath,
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
  final bool isPrivate;
  final bool isDeleted;
  final String? deletedAt;
  final String createdAt;
  final String updatedAt;
  final String? imageOriginalPath;
  final String? imageOriginalRemoteObjectKey;
  final String? imageOriginalRemoteDownloadUrl;
  final String? imageOriginalUploadedAt;
  final int? imageOriginalByteSize;
  final String? imageCorrectedPath;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'type': type,
      'ticketDate': ticketDate,
      'expireDate': expireDate,
      'ocrRawText': ocrRawText,
      'ocrEditedText': ocrEditedText,
      'aiSummary': aiSummary,
      'remark': remark,
      'tagIds': tagIds,
      'collectionId': collectionId,
      'isPrivate': isPrivate,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'imageOriginalPath': imageOriginalPath,
      'imageOriginalRemoteObjectKey': imageOriginalRemoteObjectKey,
      'imageOriginalRemoteDownloadUrl': imageOriginalRemoteDownloadUrl,
      'imageOriginalUploadedAt': imageOriginalUploadedAt,
      'imageOriginalByteSize': imageOriginalByteSize,
      'imageCorrectedPath': imageCorrectedPath,
    };
  }
}

class SyncTagRecord {
  const SyncTagRecord({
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'color': color,
      'createdAt': createdAt,
    };
  }
}

class SyncCollectionRecord {
  const SyncCollectionRecord({
    required this.id,
    required this.userId,
    required this.name,
    required this.coverImage,
    required this.createdAt,
  });

  final String id;
  final String? userId;
  final String name;
  final String? coverImage;
  final String createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'coverImage': coverImage,
      'createdAt': createdAt,
    };
  }
}

class RestorableTicketRecord {
  const RestorableTicketRecord({
    required this.id,
    required this.userId,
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
    required this.imageOriginalPath,
    required this.imageOriginalRemoteDownloadUrl,
    required this.imageOriginalUploadedAt,
  });

  final String id;
  final String userId;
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
  final String? imageOriginalPath;
  final String? imageOriginalRemoteDownloadUrl;
  final String? imageOriginalUploadedAt;
}

class SyncTaskRecord {
  const SyncTaskRecord({
    required this.id,
    required this.type,
    required this.status,
    required this.attemptCount,
    required this.payload,
    required this.lastError,
    required this.nextRetryAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String type;
  final String status;
  final int attemptCount;
  final String? payload;
  final String? lastError;
  final String? nextRetryAt;
  final String createdAt;
  final String updatedAt;
}
