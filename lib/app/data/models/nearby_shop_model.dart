import 'dart:convert';

class NearbyShopModel {
  bool? success;
  String? message;
  List<NearbyShopUpdate>? data;

  NearbyShopModel({
    this.success,
    this.message,
    this.data,
  });

  factory NearbyShopModel.fromJson(String str) =>
      NearbyShopModel.fromMap(json.decode(str));

  factory NearbyShopModel.fromMap(Map<String, dynamic> json) => NearbyShopModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<NearbyShopUpdate>.from(
                json["data"].map((x) => NearbyShopUpdate.fromMap(x))),
      );
}

class NearbyShopUpdate {
  String? id;
  List<String>? shopImages;
  int? totalRating;
  int? totalRatingCount;
  Location? location;
  String? shopCategoryId;
  String? address;
  String? shopGenderCategory;
  String? shopName;
  dynamic estimatedTime;
  bool? isBookmark;
  int? discountPercentage;

  NearbyShopUpdate({
    this.id,
    this.shopImages,
    this.address,
    this.totalRating,
    this.totalRatingCount,
    this.location,
    this.shopCategoryId,
    this.shopGenderCategory,
    this.shopName,
    this.estimatedTime,
    this.isBookmark,
    this.discountPercentage,
  });

  factory NearbyShopUpdate.fromMap(Map<String, dynamic> json) =>
      NearbyShopUpdate(
        id: json["_id"],
        address: json["address"] ?? "",
        shopImages: json["shopImages"] == null
            ? []
            : List<String>.from(json["shopImages"]),
        totalRating: json["totalRating"] ?? 0,
        totalRatingCount: json["totalRatingCount"] ?? 0,
        location: json["location"] == null
            ? null
            : Location.fromMap(json["location"]),
        shopCategoryId: json["shopCategoryId"],
        shopGenderCategory: json["shopGenderCategory"],
        shopName: json["shopName"],
        estimatedTime: json["estimatedTime"],
        isBookmark: json["isBookmark"] ?? false,
        discountPercentage: json["discountPercentage"],
      );
}

class Location {
  String? type;
  List<double>? coordinates;

  Location({this.type, this.coordinates});

  factory Location.fromMap(Map<String, dynamic> json) => Location(
        type: json["type"],
        coordinates: json["coordinates"] == null
            ? []
            : List<double>.from(json["coordinates"].map((x) => x.toDouble())),
      );
}
