import 'dart:convert';

class DiscountModel {
  bool? success;
  String? message;
  DiscountDataModel? data;

  DiscountModel({
    this.success,
    this.message,
    this.data,
  });

  factory DiscountModel.fromRawJson(String str) =>
      DiscountModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DiscountModel.fromJson(Map<String, dynamic> json) => DiscountModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : DiscountDataModel.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class DiscountDataModel {
  String? id;
  String? shop;
  int? discountPercentage;
  List<Service>? services;
  DateTime? discountStartDate;
  DateTime? discountEndDate;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  DiscountDataModel({
    this.id,
    this.shop,
    this.discountPercentage,
    this.services,
    this.discountStartDate,
    this.discountEndDate,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory DiscountDataModel.fromRawJson(String str) =>
      DiscountDataModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DiscountDataModel.fromJson(Map<String, dynamic> json) {
    return DiscountDataModel(
      id: json["_id"],
      shop: json["shop"],
      discountPercentage: json["discountPercentage"],

      /// 🔥 Fix: Handle cases where `services` is a string instead of a list
      services: json["services"] is List
          ? List<Service>.from(json["services"].map((x) => Service.fromJson(x)))
          : [], // If services is not a list, return an empty list.

      discountStartDate: json["discountStartDate"] == null
          ? null
          : DateTime.parse(json["discountStartDate"]),
      discountEndDate: json["discountEndDate"] == null
          ? null
          : DateTime.parse(json["discountEndDate"]),
      createdAt:
          json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
      updatedAt:
          json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      v: json["__v"],
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shop": shop,
        "discountPercentage": discountPercentage,
        "services": services == null
            ? []
            : List<dynamic>.from(services!.map((x) => x.toJson())),
        "discountStartDate": discountStartDate?.toIso8601String(),
        "discountEndDate": discountEndDate?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class Service {
  String? id;
  String? serviceName;

  Service({
    this.id,
    this.serviceName,
  });

  factory Service.fromRawJson(String str) => Service.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json["_id"],
        serviceName: json["serviceName"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "serviceName": serviceName,
      };
}
