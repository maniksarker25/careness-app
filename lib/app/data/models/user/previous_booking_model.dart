import 'dart:convert';

class PreviousBookingModel {
  bool? success;
  String? message;
  PreviousBookingData? data;

  PreviousBookingModel({
    this.success,
    this.message,
    this.data,
  });

  factory PreviousBookingModel.fromRawJson(String str) =>
      PreviousBookingModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PreviousBookingModel.fromJson(Map<String, dynamic> json) =>
      PreviousBookingModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : PreviousBookingData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class PreviousBookingData {
  Meta? meta;
  List<PreviousResultList>? result;

  PreviousBookingData({
    this.meta,
    this.result,
  });

  factory PreviousBookingData.fromRawJson(String str) =>
      PreviousBookingData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PreviousBookingData.fromJson(Map<String, dynamic> json) =>
      PreviousBookingData(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        result: json["result"] == null
            ? []
            : List<PreviousResultList>.from(
                json["result"]!.map((x) => PreviousResultList.fromJson(x))),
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

class PreviousResultList {
  String? id;
  String? customerId;
  ShopId? shopId;
  String? staffId;
  List<Service>? services;
  DateTime? startTime;
  DateTime? endTime;
  String? status;
  int? totalPrice;
  int? totalDuration;
  String? bookingPaymentType;
  String? paymentStatus;
  String? shopCategoryId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  // Q7a: who cancelled ('customer' | 'client' | 'system'), when and why
  String? canceledBy;
  DateTime? canceledAt;
  String? cancelReason;

  bool get isCanceled => status == 'canceled' || status == 'cancelled';

  PreviousResultList({
    this.id,
    this.customerId,
    this.shopId,
    this.staffId,
    this.services,
    this.startTime,
    this.endTime,
    this.status,
    this.totalPrice,
    this.totalDuration,
    this.bookingPaymentType,
    this.paymentStatus,
    this.shopCategoryId,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.canceledBy,
    this.canceledAt,
    this.cancelReason,
  });

  factory PreviousResultList.fromRawJson(String str) =>
      PreviousResultList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PreviousResultList.fromJson(Map<String, dynamic> json) =>
      PreviousResultList(
        id: json["_id"],
        customerId: json["customerId"],
        shopId: json["shopId"] == null ? null : ShopId.fromJson(json["shopId"]),
        staffId: json["staffId"],
        services: json["services"] == null
            ? []
            : List<Service>.from(
                json["services"]!.map((x) => Service.fromJson(x))),
        startTime: json["startTime"] == null
            ? null
            : DateTime.parse(json["startTime"]),
        endTime:
            json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        status: json["status"],
        totalPrice: json["totalPrice"],
        totalDuration: json["totalDuration"],
        bookingPaymentType: json["bookingPaymentType"],
        paymentStatus: json["paymentStatus"],
        shopCategoryId: json["shopCategoryId"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        canceledBy: json["canceledBy"],
        canceledAt: DateTime.tryParse(json["canceledAt"]?.toString() ?? ""),
        cancelReason: json["cancelReason"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "customerId": customerId,
        "shopId": shopId?.toJson(),
        "staffId": staffId,
        "services": services == null
            ? []
            : List<dynamic>.from(services!.map((x) => x.toJson())),
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "status": status,
        "totalPrice": totalPrice,
        "totalDuration": totalDuration,
        "bookingPaymentType": bookingPaymentType,
        "paymentStatus": paymentStatus,
        "shopCategoryId": shopCategoryId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class Service {
  String? serviceId;
  int? price;
  String? id;

  Service({
    this.serviceId,
    this.price,
    this.id,
  });

  factory Service.fromRawJson(String str) => Service.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        serviceId: json["serviceId"],
        price: json["price"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "serviceId": serviceId,
        "price": price,
        "_id": id,
      };
}

class ShopId {
  String? id;
  List<String>? shopImages;
  Location? location;
  String? shopName;
  String? address;
  String? shopIdId;

  ShopId({
    this.id,
    this.shopImages,
    this.location,
    this.shopName,
    this.address,
    this.shopIdId,
  });

  factory ShopId.fromRawJson(String str) => ShopId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopId.fromJson(Map<String, dynamic> json) => ShopId(
        id: json["_id"],
        shopImages: json["shopImages"] == null
            ? []
            : List<String>.from(json["shopImages"]!.map((x) => x)),
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        shopName: json["shopName"],
        address: json["address"],
        shopIdId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shopImages": shopImages == null
            ? []
            : List<dynamic>.from(shopImages!.map((x) => x)),
        "location": location?.toJson(),
        "shopName": shopName,
        "address": address,
        "id": shopIdId,
      };
}

class Location {
  String? type;
  List<double>? coordinates;
  String? id;

  Location({
    this.type,
    this.coordinates,
    this.id,
  });

  factory Location.fromRawJson(String str) =>
      Location.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        type: json["type"],
        coordinates: json["coordinates"] == null
            ? []
            : List<double>.from(json["coordinates"]!.map((x) => x?.toDouble())),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "coordinates": coordinates == null
            ? []
            : List<dynamic>.from(coordinates!.map((x) => x)),
        "_id": id,
      };
}
