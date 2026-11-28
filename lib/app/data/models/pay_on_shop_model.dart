import 'dart:convert';

class PayOnShopModel {
  bool? success;
  String? message;
  PayOnShopData? data;

  PayOnShopModel({
    this.success,
    this.message,
    this.data,
  });

  factory PayOnShopModel.fromRawJson(String str) =>
      PayOnShopModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PayOnShopModel.fromJson(Map<String, dynamic> json) => PayOnShopModel(
        success: json["success"],
        message: json["message"],
        data:
            json["data"] == null ? null : PayOnShopData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class PayOnShopData {
  Meta? meta;
  PayOnShopSummary? summary;
  List<Result>? result;

  PayOnShopData({
    this.meta,
    this.summary,
    this.result,
  });

  factory PayOnShopData.fromRawJson(String str) =>
      PayOnShopData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PayOnShopData.fromJson(Map<String, dynamic> json) => PayOnShopData(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        summary: json["summary"] is Map<String, dynamic>
            ? PayOnShopSummary.fromJson(json["summary"])
            : null,
        result: json["result"] == null
            ? []
            : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "meta": meta?.toJson(),
        "summary": summary?.toJson(),
        "result": result == null
            ? []
            : List<dynamic>.from(result!.map((x) => x.toJson())),
      };
}

/// Explains the amount the shop owes the platform: a flat fee per
/// pay-in-shop booking (`chargePerBooking`), accumulated in `totalDueAmount`.
class PayOnShopSummary {
  double? chargePerBooking;
  double? totalDueAmount;
  String? currency;

  PayOnShopSummary({this.chargePerBooking, this.totalDueAmount, this.currency});

  factory PayOnShopSummary.fromJson(Map<String, dynamic> json) =>
      PayOnShopSummary(
        chargePerBooking: (json["chargePerBooking"] as num?)?.toDouble(),
        totalDueAmount: (json["totalDueAmount"] as num?)?.toDouble(),
        currency: json["currency"],
      );

  Map<String, dynamic> toJson() => {
        "chargePerBooking": chargePerBooking,
        "totalDueAmount": totalDueAmount,
        "currency": currency,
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
  List<Service>? services;
  DateTime? startTime;
  DateTime? endTime;
  int? totalPrice;
  // walk-in customer name for bookings the shop entered itself
  String? walkInCustomerName;

  Result({
    this.id,
    this.services,
    this.startTime,
    this.endTime,
    this.totalPrice,
    this.walkInCustomerName,
  });

  factory Result.fromRawJson(String str) => Result.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Result.fromJson(Map<String, dynamic> json) => Result(
        id: json["_id"],
        services: json["services"] == null
            ? []
            : List<Service>.from(
                json["services"]!.map((x) => Service.fromJson(x))),
        startTime: json["startTime"] == null
            ? null
            : DateTime.parse(json["startTime"]),
        endTime:
            json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        // discounted prices can have decimals; avoid a double -> int cast error
        totalPrice: (json["totalPrice"] as num?)?.round(),
        walkInCustomerName: json["walkInCustomerName"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "services": services == null
            ? []
            : List<dynamic>.from(services!.map((x) => x.toJson())),
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "totalPrice": totalPrice,
        "walkInCustomerName": walkInCustomerName,
      };
}

class Service {
  ServiceId? serviceId;
  num? price; // may have decimals after a discount
  String? id;

  Service({
    this.serviceId,
    this.price,
    this.id,
  });

  factory Service.fromRawJson(String str) => Service.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        serviceId: json["serviceId"] == null
            ? null
            : ServiceId.fromJson(json["serviceId"]),
        price: json["price"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "serviceId": serviceId?.toJson(),
        "price": price,
        "_id": id,
      };
}

class ServiceId {
  String? id;
  String? serviceName;
  num? price;

  ServiceId({
    this.id,
    this.serviceName,
    this.price,
  });

  factory ServiceId.fromRawJson(String str) =>
      ServiceId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceId.fromJson(Map<String, dynamic> json) => ServiceId(
        id: json["_id"],
        serviceName: json["serviceName"],
        price: json["price"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "serviceName": serviceName,
        "price": price,
      };
}
