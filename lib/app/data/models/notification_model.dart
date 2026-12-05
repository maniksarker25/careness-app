import 'dart:convert';

class NotificationModel {
  bool? success;
  String? message;
  NotificationData? data;

  NotificationModel({
    this.success,
    this.message,
    this.data,
  });

  factory NotificationModel.fromRawJson(String str) =>
      NotificationModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : NotificationData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class NotificationData {
  Meta? meta;
  List<Result>? result;

  NotificationData({
    this.meta,
    this.result,
  });

  factory NotificationData.fromRawJson(String str) =>
      NotificationData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory NotificationData.fromJson(Map<String, dynamic> json) =>
      NotificationData(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        result: json["result"] == null
            ? []
            : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "meta": meta?.toJson(),
        "result": result == null
            ? []
            : List<dynamic>.from(result!.map((x) => x.toJson())),
      };
}

class Meta {
  int? page;
  int? limit;
  int? total;
  int? totalPage;

  Meta({
    this.page,
    this.limit,
    this.total,
    this.totalPage,
  });

  factory Meta.fromRawJson(String str) => Meta.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
        page: json["page"],
        limit: json["limit"],
        total: json["total"],
        totalPage: json["totalPage"],
      );

  Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "total": total,
        "totalPage": totalPage,
      };
}

class Result {
  String? id;
  String? title;
  String? message;
  bool? seen;
  String? type;
  String? receiver;
  String? bookingId;
  String? conversationId;
  DateTime? rescheduleDateTime;
  // null = older backend (treat request as still answerable)
  bool? actionable;
  // accepted | declined | expired | withdrawn (absent on older backends)
  String? requestStatus;
  String? declineReason;
  String? image;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  Result({
    this.id,
    this.title,
    this.message,
    this.seen,
    this.type,
    this.receiver,
    this.bookingId,
    this.conversationId,
    this.rescheduleDateTime,
    this.actionable,
    this.requestStatus,
    this.declineReason,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Result.fromRawJson(String str) => Result.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        id: json["_id"],
        title: json["title"],
        message: json["message"],
        seen: json["seen"] ?? json["isRead"],
        type: json["type"],
        receiver: json["receiver"],
        bookingId: json["bookingId"]?.toString(),
        conversationId: json["conversationId"]?.toString(),
        rescheduleDateTime: json["rescheduleDateTime"] == null
            ? null
            : DateTime.parse(json["rescheduleDateTime"]),
        actionable: json["actionable"] is bool ? json["actionable"] : null,
        requestStatus: json["requestStatus"]?.toString(),
        declineReason: json["declineReason"]?.toString(),
        image: json["image"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "title": title,
        "message": message,
        "seen": seen,
        "type": type,
        "receiver": receiver,
        "bookingId": bookingId,
        "conversationId": conversationId,
        "rescheduleDateTime": rescheduleDateTime?.toIso8601String(),
        "actionable": actionable,
        "requestStatus": requestStatus,
        "declineReason": declineReason,
        "image": image,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}
