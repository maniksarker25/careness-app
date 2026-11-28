import 'dart:convert';

class ShopCategoryModel {
  bool? success;
  String? message;
  Data? data;

  ShopCategoryModel({
    this.success,
    this.message,
    this.data,
  });

  factory ShopCategoryModel.fromRawJson(String str) =>
      ShopCategoryModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopCategoryModel.fromJson(Map<String, dynamic> json) =>
      ShopCategoryModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  Meta? meta;
  List<ShopCategoryList>? result;

  Data({
    this.meta,
    this.result,
  });

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        result: json["result"] == null
            ? []
            : List<ShopCategoryList>.from(
                json["result"]!.map((x) => ShopCategoryList.fromJson(x))),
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

class ShopCategoryList {
  String? id;
  String? categoryName;
  String? image;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? totalServices;
  int? totalSales;

  ShopCategoryList({
    this.id,
    this.categoryName,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.totalServices,
    this.totalSales,
  });

  factory ShopCategoryList.fromRawJson(String str) =>
      ShopCategoryList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopCategoryList.fromJson(Map<String, dynamic> json) =>
      ShopCategoryList(
        id: json["_id"],
        categoryName: json["categoryName"],
        image: json["image"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        totalServices: json["totalServices"],
        totalSales: json["totalSales"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "categoryName": categoryName,
        "image": image,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "totalServices": totalServices,
        "totalSales": totalSales,
      };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
