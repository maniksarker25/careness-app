import 'dart:convert';

class StaffAvailableModel {
  bool? success;
  String? message;
  List<StaffAvailableList>? data;

  StaffAvailableModel({
    this.success,
    this.message,
    this.data,
  });

  factory StaffAvailableModel.fromRawJson(String str) =>
      StaffAvailableModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffAvailableModel.fromJson(Map<String, dynamic> json) =>
      StaffAvailableModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<StaffAvailableList>.from(
                json["data"]!.map((x) => StaffAvailableList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class StaffAvailableList {
  String? id;
  String? shop;
  String? name;
  String? specialty;
  String? phoneNumber;
  String? email;
  DateTime? employmentStartDate;
  List<dynamic>? services; // 🔥 Now always a List<dynamic>
  String? profileImage;
  int? totalRating;
  int? totalRatingCount;
  String? appointmentColor;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  StaffAvailableList({
    this.id,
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
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory StaffAvailableList.fromJson(Map<String, dynamic> json) {
    return StaffAvailableList(
      id: json["_id"],
      shop: json["shop"],
      name: json["name"],
      specialty: json["specialty"],
      phoneNumber: json["phoneNumber"],
      email: json["email"],
      employmentStartDate: json["employmentStartDate"] == null
          ? null
          : DateTime.parse(json["employmentStartDate"]),
      services: json["services"] is String
          ? [json["services"]] // 🔥 If string, convert to list
          : (json["services"] is List
              ? json["services"]
              : []), // 🔥 If list, keep it as is
      profileImage: json["profile_image"],
      totalRating: json["totalRating"],
      totalRatingCount: json["totalRatingCount"],
      appointmentColor: json["appointmentColor"],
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
        "name": name,
        "specialty": specialty,
        "phoneNumber": phoneNumber,
        "email": email,
        "employmentStartDate": employmentStartDate?.toIso8601String(),
        "services": services, // 🔥 Always a list
        "profile_image": profileImage,
        "totalRating": totalRating,
        "totalRatingCount": totalRatingCount,
        "appointmentColor": appointmentColor,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}
