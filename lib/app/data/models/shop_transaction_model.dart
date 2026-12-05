import 'dart:convert';

class ShopTransactionModel {
  bool? success;
  String? message;
  TransactionData? data;

  ShopTransactionModel({
    this.success,
    this.message,
    this.data,
  });

  factory ShopTransactionModel.fromRawJson(String str) =>
      ShopTransactionModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopTransactionModel.fromJson(Map<String, dynamic> json) =>
      ShopTransactionModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : TransactionData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class TransactionData {
  Meta? meta;
  List<Result>? result;

  TransactionData({
    this.meta,
    this.result,
  });

  factory TransactionData.fromRawJson(String str) =>
      TransactionData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TransactionData.fromJson(Map<String, dynamic> json) =>
      TransactionData(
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
  ErEntityId? senderEntityId;
  String? senderEntityType;
  double? amount;
  String? type;
  String? paymentMethod;
  String? transactionId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  ErEntityId? receiverEntityId;
  String? receiverEntityType;
  String? typeKey;
  String? direction;
  String? customerName;
  double? platformFee;
  String? payoutStatus;

  Result({
    this.id,
    this.senderEntityId,
    this.senderEntityType,
    this.amount,
    this.type,
    this.paymentMethod,
    this.transactionId,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.receiverEntityId,
    this.receiverEntityType,
    this.typeKey,
    this.direction,
    this.customerName,
    this.platformFee,
    this.payoutStatus,
  });

  factory Result.fromRawJson(String str) => Result.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        id: json["_id"],
        senderEntityId: json["senderEntityId"] == null
            ? null
            : ErEntityId.fromJson(json["senderEntityId"]),
        senderEntityType: json["senderEntityType"],
        amount: json["amount"]?.toDouble(),
        type: json["type"],
        paymentMethod: json["paymentMethod"]?.toString(),
        transactionId: json["transactionId"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        receiverEntityId: json["receiverEntityId"] == null
            ? null
            : ErEntityId.fromJson(json["receiverEntityId"]),
        receiverEntityType: json["receiverEntityType"],
        typeKey: json["typeKey"]?.toString(),
        direction: json["direction"]?.toString(),
        customerName: json["customerName"]?.toString(),
        platformFee: json["platformFee"] is num
            ? (json["platformFee"] as num).toDouble()
            : null,
        payoutStatus: json["payoutStatus"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "senderEntityId": senderEntityId?.toJson(),
        "senderEntityType": senderEntityType,
        "amount": amount,
        "type": type,
        "paymentMethod": paymentMethod,
        "transactionId": transactionId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "receiverEntityId": receiverEntityId?.toJson(),
        "receiverEntityType": receiverEntityType,
        "typeKey": typeKey,
        "direction": direction,
        "customerName": customerName,
        "platformFee": platformFee,
        "payoutStatus": payoutStatus,
      };
}

class ErEntityId {
  String? id;
  String? firstName;
  String? lastName;
  String? profileImage;
  String? erEntityIdId;

  ErEntityId({
    this.id,
    this.firstName,
    this.lastName,
    this.profileImage,
    this.erEntityIdId,
  });

  factory ErEntityId.fromRawJson(String str) =>
      ErEntityId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ErEntityId.fromJson(Map<String, dynamic> json) => ErEntityId(
        id: json["_id"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        profileImage: json["profile_image"],
        erEntityIdId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "firstName": firstName,
        "lastName": lastName,
        "profile_image": profileImage,
        "id": erEntityIdId,
      };
}
