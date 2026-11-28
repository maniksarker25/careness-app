import 'dart:convert';

class CategoryModel {
  bool? success;
  String? message;
  CategoryData? data;

  CategoryModel({
    this.success,
    this.message,
    this.data,
  });

  factory CategoryModel.fromRawJson(String str) =>
      CategoryModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : CategoryData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class CategoryData {
  Meta? meta;
  List<CategoryResultList>? result;

  CategoryData({
    this.meta,
    this.result,
  });

  factory CategoryData.fromRawJson(String str) =>
      CategoryData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CategoryData.fromJson(Map<String, dynamic> json) => CategoryData(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        result: json["result"] == null
            ? []
            : List<CategoryResultList>.from(
                json["result"]!.map((x) => CategoryResultList.fromJson(x))),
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

class CategoryResultList {
  String? id;
  String? categoryName;
  String? status;
  String? image;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? totalServices;
  int? totalSales;

  CategoryResultList({
    this.id,
    this.categoryName,
    this.status,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.totalServices,
    this.totalSales,
  });

  factory CategoryResultList.fromRawJson(String str) =>
      CategoryResultList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CategoryResultList.fromJson(Map<String, dynamic> json) =>
      CategoryResultList(
        id: json["_id"],
        categoryName: json["categoryName"],
        status: json["status"],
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
        "status": status,
        "image": image,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "totalServices": totalServices,
        "totalSales": totalSales,
      };
}
