import 'dart:convert';

class BusinessHourModel {
  bool? success;
  String? message;
  List<BusinessHourList>? data;

  BusinessHourModel({
    this.success,
    this.message,
    this.data,
  });

  factory BusinessHourModel.fromRawJson(String str) =>
      BusinessHourModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BusinessHourModel.fromJson(Map<String, dynamic> json) =>
      BusinessHourModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<BusinessHourList>.from(
                json["data"]!.map((x) => BusinessHourList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class BusinessHourList {
  String? id;
  String? entityId;
  String? entityType;
  String? day;
  String? openTime;
  String? closeTime;
  bool? isClosed;
  int? v;
  List<BlockHour>? blockHours;

  BusinessHourList({
    this.id,
    this.entityId,
    this.entityType,
    this.day,
    this.openTime,
    this.closeTime,
    this.isClosed,
    this.v,
    this.blockHours,
  });

  factory BusinessHourList.fromRawJson(String str) =>
      BusinessHourList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BusinessHourList.fromJson(Map<String, dynamic> json) =>
      BusinessHourList(
        id: json["_id"],
        entityId: json["entityId"],
        entityType: json["entityType"],
        day: json["day"],
        openTime: json["openTime"],
        closeTime: json["closeTime"],
        isClosed: json["isClosed"],
        v: json["__v"],
        blockHours: json["blockHours"] == null
            ? []
            : List<BlockHour>.from(
                json["blockHours"]!.map((x) => BlockHour.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "entityId": entityId,
        "entityType": entityType,
        "day": day,
        "openTime": openTime,
        "closeTime": closeTime,
        "isClosed": isClosed,
        "__v": v,
        "blockHours": blockHours == null
            ? []
            : List<dynamic>.from(blockHours!.map((x) => x.toJson())),
      };
}

class BlockHour {
  String? startTime;
  String? endTime;
  String? id;

  BlockHour({
    this.startTime,
    this.endTime,
    this.id,
  });

  factory BlockHour.fromRawJson(String str) =>
      BlockHour.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BlockHour.fromJson(Map<String, dynamic> json) => BlockHour(
        startTime: json["startTime"],
        endTime: json["endTime"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "startTime": startTime,
        "endTime": endTime,
        "_id": id,
      };
}
