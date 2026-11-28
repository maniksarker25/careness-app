import 'dart:convert';

class MyServiceCategoryModel {
  bool? success;
  String? message;
  List<MyServiceCategoryList>? data;

  MyServiceCategoryModel({
    this.success,
    this.message,
    this.data,
  });

  factory MyServiceCategoryModel.fromRawJson(String str) =>
      MyServiceCategoryModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MyServiceCategoryModel.fromJson(Map<String, dynamic> json) =>
      MyServiceCategoryModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<MyServiceCategoryList>.from(
                json["data"]!.map((x) => MyServiceCategoryList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class MyServiceCategoryList {
  String? id;
  String? shop;
  String? categoryName;
  String? appointmentColor;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? totalSubCategories;

  MyServiceCategoryList({
    this.id,
    this.shop,
    this.categoryName,
    this.appointmentColor,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.totalSubCategories,
  });

  factory MyServiceCategoryList.fromRawJson(String str) =>
      MyServiceCategoryList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MyServiceCategoryList.fromJson(Map<String, dynamic> json) =>
      MyServiceCategoryList(
        id: json["_id"],
        shop: json["shop"],
        categoryName: json["categoryName"],
        appointmentColor: json["appointmentColor"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        totalSubCategories: json["totalSubCategories"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shop": shop,
        "categoryName": categoryName,
        "appointmentColor": appointmentColor,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "totalSubCategories": totalSubCategories,
      };
}
