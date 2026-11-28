import 'dart:convert';

class BookmarkModel {
  bool? success;
  String? message;
  List<BookmarkList>? data;

  BookmarkModel({
    this.success,
    this.message,
    this.data,
  });

  factory BookmarkModel.fromRawJson(String str) =>
      BookmarkModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BookmarkModel.fromJson(Map<String, dynamic> json) => BookmarkModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<BookmarkList>.from(
                json["data"]!.map((x) => BookmarkList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class BookmarkList {
  String? id;
  Shop? shop;
  String? costumer;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  int? discountPercentage;

  BookmarkList({
    this.id,
    this.shop,
    this.costumer,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.discountPercentage,
  });

  factory BookmarkList.fromRawJson(String str) =>
      BookmarkList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BookmarkList.fromJson(Map<String, dynamic> json) => BookmarkList(
        id: json["_id"],
        shop: json["shop"] == null ? null : Shop.fromJson(json["shop"]),
        costumer: json["costumer"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        discountPercentage: json["discountPercentage"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shop": shop?.toJson(),
        "costumer": costumer,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "discountPercentage": discountPercentage,
      };
}

class Shop {
  String? id;
  List<String>? shopImages;
  int? totalRating;
  int? totalRatingCount;
  Location? location;
  String? shopName;

  Shop({
    this.id,
    this.shopImages,
    this.totalRating,
    this.totalRatingCount,
    this.location,
    this.shopName,
  });

  factory Shop.fromRawJson(String str) => Shop.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Shop.fromJson(Map<String, dynamic> json) => Shop(
        id: json["_id"],
        shopImages: json["shopImages"] == null
            ? []
            : List<String>.from(json["shopImages"]!.map((x) => x)),
        totalRating: json["totalRating"],
        totalRatingCount: json["totalRatingCount"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        shopName: json["shopName"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shopImages": shopImages == null
            ? []
            : List<dynamic>.from(shopImages!.map((x) => x)),
        "totalRating": totalRating,
        "totalRatingCount": totalRatingCount,
        "location": location?.toJson(),
        "shopName": shopName,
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
