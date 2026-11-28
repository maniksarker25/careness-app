import 'dart:convert';

class StaffAvailableDateModel {
  bool? success;
  String? message;
  List<StaffDateList>? data;

  StaffAvailableDateModel({
    this.success,
    this.message,
    this.data,
  });

  factory StaffAvailableDateModel.fromRawJson(String str) =>
      StaffAvailableDateModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffAvailableDateModel.fromJson(Map<String, dynamic> json) =>
      StaffAvailableDateModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<StaffDateList>.from(
                json["data"]!.map((x) => StaffDateList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class StaffDateList {
  DateTime? date;
  String? day;
  bool? isAvailable;
  String? openTime;
  String? closeTime;

  StaffDateList({
    this.date,
    this.day,
    this.isAvailable,
    this.openTime,
    this.closeTime,
  });

  factory StaffDateList.fromRawJson(String str) =>
      StaffDateList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffDateList.fromJson(Map<String, dynamic> json) => StaffDateList(
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        day: json["day"],
        isAvailable: json["isAvailable"],
        openTime: json["openTime"],
        closeTime: json["closeTime"],
      );

  Map<String, dynamic> toJson() => {
        "date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "day": day,
        "isAvailable": isAvailable,
        "openTime": openTime,
        "closeTime": closeTime,
      };
}
