import 'dart:convert';

class ProfileModel {
  bool? success;
  String? message;
  ProfileData? data;

  ProfileModel({
    this.success,
    this.message,
    this.data,
  });

  factory ProfileModel.fromRawJson(String str) =>
      ProfileModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : ProfileData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class ProfileData {
  String? id;
  String? user;
  String? firstName;
  String? lastName;
  String? email;
  List<String>? shopImages;
  String? profileImage;
  double? payOnShopChargeDueAmount;
  String? status;
  int? totalRating;
  int? totalRatingCount;
  bool? isShopInfoProvided;
  bool? isProfileCompleted;
  bool? isDeleted;
  bool? isStripeConnected;
  int? totalStaff;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? bankAccountName;
  String? paypalEmail;
  String? bankAccountNumber;
  String? bankCity;
  String? bankName;
  String? branchCode;
  DateTime? dateOfBirth;
  Location? location;
  String? paymentPreferences;
  String? phoneNumber;
  String? shopCategory;
  String? shopCategoryId;
  String? shopGenderCategory;
  String? address;
  String? shopName;
  String? country;
  String? city;
  String? stripAccountId;
  bool? isAccountReady;
  String? gender;
  String? age;

  ProfileData(
      {this.id,
      this.user,
      this.firstName,
      this.lastName,
      this.email,
      this.shopImages,
      this.profileImage,
      this.payOnShopChargeDueAmount,
      this.status,
      this.totalRating,
      this.totalRatingCount,
      this.isShopInfoProvided,
      this.isProfileCompleted,
      this.isDeleted,
      this.isStripeConnected,
      this.totalStaff,
      this.createdAt,
      this.updatedAt,
      this.v,
      this.bankAccountName,
      this.paypalEmail,
      this.bankAccountNumber,
      this.bankCity,
      this.bankName,
      this.branchCode,
      this.dateOfBirth,
      this.location,
      this.paymentPreferences,
      this.phoneNumber,
      this.shopCategory,
      this.shopCategoryId,
      this.shopGenderCategory,
      this.address,
      this.shopName,
      this.country,
      this.city,
      this.stripAccountId,
      this.isAccountReady,
      this.gender,
      this.age});

  factory ProfileData.fromRawJson(String str) =>
      ProfileData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
        id: json["_id"],
        user: json["user"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        email: json["email"],
        shopImages: json["shopImages"] == null
            ? []
            : List<String>.from(json["shopImages"]!.map((x) => x)),
        profileImage: json["profile_image"],
        payOnShopChargeDueAmount: json["payOnShopChargeDueAmount"]?.toDouble(),
        status: json["status"],
        totalRating: json["totalRating"],
        totalRatingCount: json["totalRatingCount"],
        isShopInfoProvided: json["isShopInfoProvided"],
        isProfileCompleted: json["isProfileCompleted"],
        isDeleted: json["isDeleted"],
        isStripeConnected: json["isStripeConnected"],
        totalStaff: json["totalStaff"] == null
            ? null
            : int.tryParse(json["totalStaff"].toString()),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        bankAccountName: json["bankAccountName"],
        paypalEmail: json["paypalEmail"],
        bankAccountNumber: json["bankAccountNumber"],
        bankCity: json["bankCity"],
        bankName: json["bankName"],
        branchCode: json["branchCode"],
        dateOfBirth: json["dateOfBirth"] == null
            ? null
            : DateTime.parse(json["dateOfBirth"]),
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        paymentPreferences: json["paymentPreferences"],
        phoneNumber: json["phoneNumber"],
        shopCategory: json["shopCategory"],
        shopCategoryId: json["shopCategoryId"],
        shopGenderCategory: json["shopGenderCategory"],
        address: json["address"],
        shopName: json["shopName"],
        country: json["country"],
        city: json["city"],
        gender: json["gender"],
        stripAccountId: json["stripAccountId"],
        isAccountReady: json["isAccountReady"],
        age: json["age"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "user": user,
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "shopImages": shopImages == null
            ? []
            : List<dynamic>.from(shopImages!.map((x) => x)),
        "profile_image": profileImage,
        "payOnShopChargeDueAmount": payOnShopChargeDueAmount,
        "status": status,
        "totalRating": totalRating,
        "totalRatingCount": totalRatingCount,
        "isShopInfoProvided": isShopInfoProvided,
        "isProfileCompleted": isProfileCompleted,
        "isDeleted": isDeleted,
        "isStripeConnected": isStripeConnected,
        "totalStaff": totalStaff,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "bankAccountName": bankAccountName,
        "bankAccountNumber": bankAccountNumber,
        "paypalEmail": paypalEmail,
        "bankCity": bankCity,
        "bankName": bankName,
        "branchCode": branchCode,
        "dateOfBirth": dateOfBirth?.toIso8601String(),
        "location": location?.toJson(),
        "paymentPreferences": paymentPreferences,
        "phoneNumber": phoneNumber,
        "shopCategory": shopCategory,
        "shopCategoryId": shopCategoryId,
        "shopGenderCategory": shopGenderCategory,
        "address": address,
        "shopName": shopName,
        "country": country,
        "city": city,
        "stripAccountId": stripAccountId,
        "isAccountReady": isAccountReady,
        "gender": gender,
        "age": age,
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
