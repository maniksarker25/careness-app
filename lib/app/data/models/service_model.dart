import 'dart:convert';

class ServiceModel {
  bool? success;
  String? message;
  List<ServiceList>? data;

  ServiceModel({
    this.success,
    this.message,
    this.data,
  });

  factory ServiceModel.fromRawJson(String str) =>
      ServiceModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<ServiceList>.from(
                json["data"]!.map((x) => ServiceList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class ServiceList {
  String? id;
  String? categoryName;
  String? appointmentColor;
  List<Service>? services;

  ServiceList({
    this.id,
    this.categoryName,
    this.appointmentColor,
    this.services,
  });

  factory ServiceList.fromRawJson(String str) =>
      ServiceList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceList.fromJson(Map<String, dynamic> json) => ServiceList(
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

  Service({
    this.id,
    this.serviceName,
    this.availableFor,
    this.durationMinutes,
    this.price,
  });

  factory Service.fromRawJson(String str) => Service.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        id: json["_id"],
        serviceName: json["serviceName"],
        availableFor: json["availableFor"],
        durationMinutes: json["durationMinutes"],
        price: json["price"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "serviceName": serviceName,
        "availableFor": availableFor,
        "durationMinutes": durationMinutes,
        "price": price,
      };
}
