import 'dart:convert';

class StaffAvailableTimeModel {
  bool? success;
  String? message;
  List<StaffAvailableTimeList>? data;

  StaffAvailableTimeModel({
    this.success,
    this.message,
    this.data,
  });

  factory StaffAvailableTimeModel.fromRawJson(String str) =>
      StaffAvailableTimeModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffAvailableTimeModel.fromJson(Map<String, dynamic> json) =>
      StaffAvailableTimeModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : StaffAvailableTimeList.parseRawData(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class StaffAvailableTimeList {
  String? time;
  bool? isBooked;

  StaffAvailableTimeList({
    this.time,
    this.isBooked,
  });

  static List<StaffAvailableTimeList> parseRawData(dynamic json) {
    final List<StaffAvailableTimeList> list = [];
    if (json == null) return list;

    void traverse(dynamic node) {
      if (node == null) return;
      if (node is Map) {
        if (node.containsKey('time') || node.containsKey('isBooked')) {
          try {
            list.add(StaffAvailableTimeList.fromJson(Map<String, dynamic>.from(node)));
          } catch (_) {}
        } else {
          for (var val in node.values) {
            traverse(val);
          }
        }
      } else if (node is List) {
        for (var item in node) {
          traverse(item);
        }
      }
    }

    traverse(json);
    return list;
  }

  factory StaffAvailableTimeList.fromRawJson(String str) =>
      StaffAvailableTimeList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffAvailableTimeList.fromJson(Map<String, dynamic> json) =>
      StaffAvailableTimeList(
        time: json["time"],
        isBooked: json["isBooked"],
      );

  Map<String, dynamic> toJson() => {
        "time": time,
        "isBooked": isBooked,
      };
}
