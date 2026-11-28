import 'dart:convert';

class SingleShopModel {
  bool? success;
  String? message;
  SingleShopData? data;

  SingleShopModel({
    this.success,
    this.message,
    this.data,
  });

  factory SingleShopModel.fromRawJson(String str) =>
      SingleShopModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SingleShopModel.fromJson(Map<String, dynamic> json) =>
      SingleShopModel(
        success: json["success"],
        message: json["message"],
        data:
            json["data"] == null ? null : SingleShopData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class SingleShopData {
  String? id;
  String? user;
  List<String>? shopImages;
  int? totalRating;
  int? totalRatingCount;
  Location? location;
  ShopCategoryId? shopCategoryId;
  String? shopGenderCategory;
  String? shopName;
  String? address;
  List<Category>? categories;
  BusinessHour? businessHour;
  // full week of opening hours, Monday first (sorted by the backend)
  List<BusinessHour>? businessHours;

  SingleShopData({
    this.id,
    this.user,
    this.shopImages,
    this.totalRating,
    this.totalRatingCount,
    this.location,
    this.shopCategoryId,
    this.shopGenderCategory,
    this.shopName,
    this.address,
    this.categories,
    this.businessHour,
    this.businessHours,
  });

  factory SingleShopData.fromRawJson(String str) =>
      SingleShopData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SingleShopData.fromJson(Map<String, dynamic> json) => SingleShopData(
        id: json["_id"],
        user: json["user"],
        shopImages: json["shopImages"] == null
            ? []
            : List<String>.from(json["shopImages"]!.map((x) => x)),
        totalRating: json["totalRating"],
        totalRatingCount: json["totalRatingCount"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        shopCategoryId: json["shopCategoryId"] == null
            ? null
            : ShopCategoryId.fromJson(json["shopCategoryId"]),
        shopGenderCategory: json["shopGenderCategory"],
        shopName: json["shopName"],
        // Extract address from root or embedded location object to prevent missing address in salon view
        address: json["address"] ??
            json["shopAddress"] ??
            (json["location"] is Map ? json["location"]["address"] : null),
        categories: json["categories"] == null
            ? []
            : List<Category>.from(
                json["categories"]!.map((x) => Category.fromJson(x))),
        businessHour: json["businessHour"] == null
            ? null
            : BusinessHour.fromJson(json["businessHour"]),
        businessHours: json["businessHours"] is List
            ? List<BusinessHour>.from((json["businessHours"] as List)
                .whereType<Map<String, dynamic>>()
                .map(BusinessHour.fromJson))
            : [],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "user": user,
        "shopImages": shopImages == null
            ? []
            : List<dynamic>.from(shopImages!.map((x) => x)),
        "totalRating": totalRating,
        "totalRatingCount": totalRatingCount,
        "location": location?.toJson(),
        "shopCategoryId": shopCategoryId?.toJson(),
        "shopGenderCategory": shopGenderCategory,
        "shopName": shopName,
        "address": address,
        "categories": categories == null
            ? []
            : List<dynamic>.from(categories!.map((x) => x.toJson())),
        "businessHour": businessHour?.toJson(),
        "businessHours": businessHours == null
            ? []
            : List<dynamic>.from(businessHours!.map((x) => x.toJson())),
      };
}

class BusinessHour {
  String? id;
  String? day;
  String? openTime;
  String? closeTime;
  bool? isClosed;

  BusinessHour({
    this.id,
    this.day,
    this.openTime,
    this.closeTime,
    this.isClosed,
  });

  factory BusinessHour.fromRawJson(String str) =>
      BusinessHour.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BusinessHour.fromJson(Map<String, dynamic> json) => BusinessHour(
        id: json["_id"],
        day: json["day"],
        openTime: json["openTime"],
        closeTime: json["closeTime"],
        isClosed: json["isClosed"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "day": day,
        "openTime": openTime,
        "closeTime": closeTime,
        "isClosed": isClosed,
      };
}

class Category {
  String? id;
  String? categoryName;
  String? appointmentColor;
  List<Service>? services;

  Category({
    this.id,
    this.categoryName,
    this.appointmentColor,
    this.services,
  });

  factory Category.fromRawJson(String str) =>
      Category.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json["_id"],
        categoryName: json["categoryName"],
        appointmentColor: json["appointmentColor"],
        services: json["services"] == null
            ? []
            : List<Service>.from(
                json["services"]!.map((x) => Service.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "categoryName": categoryName,
        "appointmentColor": appointmentColor,
        "services": services == null
            ? []
            : List<dynamic>.from(services!.map((x) => x.toJson())),
      };
}

class Service {
  String? id;
  String? serviceName;
  String? availableFor;
  int? durationMinutes;
  int? price;
  int? discountPrice;

  Service({
    this.id,
    this.serviceName,
    this.availableFor,
    this.durationMinutes,
    this.price,
    this.discountPrice,
  });

  factory Service.fromRawJson(String str) => Service.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json["_id"],
        serviceName: json["serviceName"],
        availableFor: json["availableFor"],
        durationMinutes: json["durationMinutes"],
        price: json["price"],
        discountPrice: json["discountPrice"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "serviceName": serviceName,
        "availableFor": availableFor,
        "durationMinutes": durationMinutes,
        "price": price,
        "discountPrice": discountPrice,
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

class ShopCategoryId {
  String? id;
  String? categoryName;
  String? status;
  String? image;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  ShopCategoryId({
    this.id,
    this.categoryName,
    this.status,
    this.image,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory ShopCategoryId.fromRawJson(String str) =>
      ShopCategoryId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopCategoryId.fromJson(Map<String, dynamic> json) => ShopCategoryId(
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
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "categoryName": categoryName,
        "status": status,
        "image": image,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}
