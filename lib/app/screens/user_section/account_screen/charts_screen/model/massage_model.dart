import 'dart:convert';

Message messageFromJson(String str) =>
    Message.fromJson(json.decode(str) as Map<String, dynamic>);

String messageToJson(Message data) => json.encode(data.toJson());

class Message {
  final String? id;
  final String? conversationId;
  final String? text;
  final List<String> imageUrl;
  final List<String> videoUrl;
  final List<String> pdfUrl;
  final String? msgByUserId;
  final String? msgByUserModel;
  final String? receiverId;
  final String? receiverModel;
  final bool? seen;
  final bool? isMyMessage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;
  // Local state tracking for optimistic UI updates
  final bool isSending;
  final bool isFailed;

  const Message({
    this.id,
    this.conversationId,
    this.text,
    this.imageUrl = const [],
    this.videoUrl = const [],
    this.pdfUrl = const [],
    this.msgByUserId,
    this.msgByUserModel,
    this.receiverId,
    this.receiverModel,
    this.seen,
    this.isMyMessage,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.isSending = false,
    this.isFailed = false,
  });

  Message copyWith({
    String? id,
    String? conversationId,
    String? text,
    List<String>? imageUrl,
    List<String>? videoUrl,
    List<String>? pdfUrl,
    String? msgByUserId,
    String? msgByUserModel,
    String? receiverId,
    String? receiverModel,
    bool? seen,
    bool? isMyMessage,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? v,
    bool? isSending,
    bool? isFailed,
  }) =>
      Message(
        id: id ?? this.id,
        conversationId: conversationId ?? this.conversationId,
        text: text ?? this.text,
        imageUrl: imageUrl ?? this.imageUrl,
        videoUrl: videoUrl ?? this.videoUrl,
        pdfUrl: pdfUrl ?? this.pdfUrl,
        msgByUserId: msgByUserId ?? this.msgByUserId,
        msgByUserModel: msgByUserModel ?? this.msgByUserModel,
        receiverId: receiverId ?? this.receiverId,
        receiverModel: receiverModel ?? this.receiverModel,
        seen: seen ?? this.seen,
        isMyMessage: isMyMessage ?? this.isMyMessage,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        v: v ?? this.v,
        isSending: isSending ?? this.isSending,
        isFailed: isFailed ?? this.isFailed,
      );

  factory Message.fromJson(Map<String, dynamic> json) {
    // Robust parsing for string lists (handles single strings or string arrays)
    List<String> parseStringList(dynamic raw) {
      if (raw == null) return <String>[];
      if (raw is String) {
        final trimmed = raw.trim();
        return trimmed.isNotEmpty ? <String>[trimmed] : <String>[];
      }
      if (raw is List) {
        return raw
            .where((x) => x != null && x.toString().trim().isNotEmpty)
            .map((x) => x.toString().trim())
            .toList();
      }
      return <String>[];
    }

    // Resolve sender profile id across legacy and current payload representations
    String? parseSenderId() {
      final raw = json["msgByUserId"] ??
          json["sender"] ??
          json["senderId"] ??
          json["msgBy"] ??
          json["from"];
      if (raw is Map) {
        return (raw["_id"] ?? raw["id"])?.toString();
      }
      return raw?.toString();
    }

    // Resolve receiver profile id
    String? parseReceiverId() {
      final raw = json["receiverId"] ?? json["receiver"];
      if (raw is Map) {
        return (raw["_id"] ?? raw["id"])?.toString();
      }
      return raw?.toString();
    }

    return Message(
      id: (json["_id"] ?? json["id"])?.toString(),
      conversationId: json["conversationId"]?.toString(),
      text: json["text"]?.toString(),
      imageUrl: parseStringList(json["imageUrl"] ?? json["image"] ?? json["images"]),
      videoUrl: parseStringList(json["videoUrl"] ?? json["video"]),
      pdfUrl: parseStringList(json["pdfUrl"] ?? json["pdf"]),
      msgByUserId: parseSenderId(),
      msgByUserModel: json["msgByUserModel"]?.toString(),
      receiverId: parseReceiverId(),
      receiverModel: json["receiverModel"]?.toString(),
      seen: json["seen"] == true,
      isMyMessage: json["isMyMessage"] as bool?,
      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"].toString())
          : null,
      updatedAt: json["updatedAt"] != null
          ? DateTime.tryParse(json["updatedAt"].toString())
          : null,
      v: json["__v"] as int?,
      isSending: false,
      isFailed: false,
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "conversationId": conversationId,
        "text": text,
        "imageUrl": imageUrl,
        "videoUrl": videoUrl,
        "pdfUrl": pdfUrl,
        "msgByUserId": msgByUserId,
        "msgByUserModel": msgByUserModel,
        "receiverId": receiverId,
        "receiverModel": receiverModel,
        "seen": seen,
        if (isMyMessage != null) "isMyMessage": isMyMessage,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}
