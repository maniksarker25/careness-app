import 'dart:convert';

class MyStaffModel {
  bool? success;
  String? message;
  List<MyStaffData>?
      data;

  MyStaffModel({
    this.success,
    this.message,
    this.data,
  });

  factory MyStaffModel.fromRawJson(String str) =>
      MyStaffModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MyStaffModel.fromJson(Map<String, dynamic> json) => MyStaffModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<MyStaffData>.from(
                json["data"]!.map((x) => MyStaffData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class MyStaffData {
  String? shop;
  String? name;
  String? specialty;
  String? phoneNumber;
  String? email;
  DateTime? employmentStartDate;
  dynamic services;
  String? profileImage;
  int? totalRating;
  int? totalRatingCount;
  String? appointmentColor;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  MyStaffData({
    this.shop,
    this.name,
    this.specialty,
    this.phoneNumber,
    this.email,
    this.employmentStartDate,
    this.services,
    this.profileImage,
    this.totalRating,
    this.totalRatingCount,
    this.appointmentColor,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory MyStaffData.fromRawJson(String str) =>
      MyStaffData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MyStaffData.fromJson(Map<String, dynamic> json) => MyStaffData(
        shop: json["shop"],
        name: json["name"],
        specialty: json["specialty"],
        phoneNumber: json["phoneNumber"],
        email: json["email"],
        employmentStartDate: json["employmentStartDate"] == null
            ? null
            : DateTime.parse(json["employmentStartDate"]),
        services:
            json["services"],
        profileImage: json["profile_image"] ?? "",
        totalRating: json["totalRating"] ?? 0,
        totalRatingCount: json["totalRatingCount"] ?? 0,
        appointmentColor: json["appointmentColor"],
        id: json["_id"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "shop": shop,
        "name": name,
        "specialty": specialty,
        "phoneNumber": phoneNumber,
        "email": email,
        "employmentStartDate": employmentStartDate?.toIso8601String(),
        "services": services,
        "profile_image": profileImage,
        "totalRating": totalRating,
        "totalRatingCount": totalRatingCount,
        "appointmentColor": appointmentColor,
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };

  bool get isAllServices => services == "all-services";

  List<String> get servicesList {
    if (services == null) return [];
    if (services is String) {
      return services == "all-services" ? [] : [services as String];
    }
    if (services is List) {
      return List<String>.from(services);
    }
    return [];
  }

  bool get hasSpecificServices =>
      services is List && (services as List).isNotEmpty;
}
