import 'dart:convert';

class SalesModel {
  bool? success;
  String? message;
  SalesDataMap? data;

  SalesModel({
    this.success,
    this.message,
    this.data,
  });

  factory SalesModel.fromRawJson(String str) =>
      SalesModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SalesModel.fromJson(Map<String, dynamic> json) => SalesModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : SalesDataMap.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class SalesDataMap {
  num? totalSales;
  num? pendingSales;
  num? totalPendingSales;
  num? totalProfit;
  List<ServiceDetail>? serviceDetails;

  SalesDataMap({
    this.totalSales,
    this.pendingSales,
    this.totalPendingSales,
    this.totalProfit,
    this.serviceDetails,
  });

  factory SalesDataMap.fromRawJson(String str) =>
      SalesDataMap.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SalesDataMap.fromJson(Map<String, dynamic> json) => SalesDataMap(
        totalSales: json["totalSales"],
        pendingSales: json["pendingSales"],
        totalPendingSales: json["totalPendingSales"],
        totalProfit: json["totalProfit"],
        serviceDetails: json["serviceDetails"] == null
            ? []
            : List<ServiceDetail>.from(
                json["serviceDetails"]!.map((x) => ServiceDetail.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "totalSales": totalSales,
        "pendingSales": pendingSales,
        "totalPendingSales": totalPendingSales,
        "totalProfit": totalProfit,
        "serviceDetails": serviceDetails == null
            ? []
            : List<dynamic>.from(serviceDetails!.map((x) => x.toJson())),
      };
}

class ServiceDetail {
  String? id;
  int? serviceCount;
  int? totalSales;
  String? serviceName;

  ServiceDetail({
    this.id,
    this.serviceCount,
    this.totalSales,
    this.serviceName,
  });

  factory ServiceDetail.fromRawJson(String str) =>
      ServiceDetail.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceDetail.fromJson(Map<String, dynamic> json) => ServiceDetail(
        id: json["_id"],
        serviceCount: json["serviceCount"],
        totalSales: json["totalSales"],
        serviceName: json["serviceName"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "serviceCount": serviceCount,
        "totalSales": totalSales,
        "serviceName": serviceName,
      };
}
