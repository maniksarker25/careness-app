import 'dart:convert';

class ReviewModel {
  bool? success;
  String? message;
  ReviewData? data;

  ReviewModel({
    this.success,
    this.message,
    this.data,
  });

  factory ReviewModel.fromRawJson(String str) =>
      ReviewModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : ReviewData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class ReviewData {
  Meta? meta;
  List<ReviewList>? result;

  ReviewData({
    this.meta,
    this.result,
  });

  factory ReviewData.fromRawJson(String str) =>
      ReviewData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ReviewData.fromJson(Map<String, dynamic> json) => ReviewData(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        result: json["result"] == null
            ? []
            : List<ReviewList>.from(
                json["result"]!.map((x) => ReviewList.fromJson(x))),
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

class ReviewList {
  String? id;
  Customer? customer;
  String? shop;
  int? shopRating;
  String? shopRatingDescription;
  int? staffRating;
  int? v;

  ReviewList({
    this.id,
    this.customer,
    this.shop,
    this.shopRating,
    this.shopRatingDescription,
    this.staffRating,
    this.v,
  });

  factory ReviewList.fromRawJson(String str) =>
      ReviewList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ReviewList.fromJson(Map<String, dynamic> json) => ReviewList(
        id: json["_id"],
        customer: json["customer"] == null
            ? null
            : Customer.fromJson(json["customer"]),
        shop: json["shop"],
        shopRating: json["shopRating"],
        shopRatingDescription: json["shopRatingDescription"],
        staffRating: json["staffRating"],
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "customer": customer?.toJson(),
        "shop": shop,
        "shopRating": shopRating,
        "shopRatingDescription": shopRatingDescription,
        "staffRating": staffRating,
        "__v": v,
      };
}

class Customer {
  String? id;
  String? firstName;
  String? lastName;
  String? city;

  Customer({
    this.id,
    this.firstName,
    this.lastName,
    this.city,
  });

  factory Customer.fromRawJson(String str) =>
      Customer.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json["_id"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        city: json["city"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "firstName": firstName,
        "lastName": lastName,
        "city": city,
      };
}
