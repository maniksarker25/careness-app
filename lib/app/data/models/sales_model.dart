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
  SalesBucket? realised;
  // Q5: recognised revenue with refunds and platform fee (null on old backends)
  RecognisedRevenue? recognised;
  SalesBucket? scheduled;
  List<ServiceDetail> scheduledServiceDetails;

  /// Realised revenue (falls back to the legacy total on old backends).
  num get realisedTotal => realised?.total ?? totalSales ?? 0;

  /// Realised booking count (falls back to the sum of service counts).
  int get realisedBookingCount =>
      realised?.bookingCount ??
      (serviceDetails ?? []).fold<int>(0, (a, e) => a + (e.serviceCount ?? 0));

  SalesDataMap({
    this.totalSales,
    this.pendingSales,
    this.totalPendingSales,
    this.totalProfit,
    this.serviceDetails,
    this.realised,
    this.recognised,
    this.scheduled,
    this.scheduledServiceDetails = const [],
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
        realised: json["realised"] is Map<String, dynamic>
            ? SalesBucket.fromJson(json["realised"])
            : null,
        recognised: json["recognised"] is Map<String, dynamic>
            ? RecognisedRevenue.fromJson(json["recognised"])
            : null,
        scheduled: json["scheduled"] is Map<String, dynamic>
            ? SalesBucket.fromJson(json["scheduled"])
            : null,
        scheduledServiceDetails: json["scheduledServiceDetails"] is List
            ? List<ServiceDetail>.from(json["scheduledServiceDetails"]
                .map((x) => ServiceDetail.fromJson(x)))
            : const [],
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

class RecognisedRevenue {
  final num gross;
  final num refunds;
  final num total;
  final num platformFee;
  final int bookingCount;

  const RecognisedRevenue({
    this.gross = 0,
    this.refunds = 0,
    this.total = 0,
    this.platformFee = 0,
    this.bookingCount = 0,
  });

  static num _n(dynamic v) => v is num ? v : 0;

  factory RecognisedRevenue.fromJson(Map<String, dynamic> json) =>
      RecognisedRevenue(
        gross: _n(json["gross"]),
        refunds: _n(json["refunds"]),
        total: _n(json["total"]),
        platformFee: _n(json["platformFee"]),
        bookingCount: _n(json["bookingCount"]).toInt(),
      );
}

class SalesBucket {
  num total;
  int bookingCount;

  SalesBucket({this.total = 0, this.bookingCount = 0});

  factory SalesBucket.fromJson(Map<String, dynamic> json) => SalesBucket(
        total: json["total"] is num ? json["total"] : 0,
        bookingCount:
            json["bookingCount"] is num ? (json["bookingCount"] as num).toInt() : 0,
      );
}

class ServiceDetail {
  String? id;
  int? serviceCount;
  num? totalSales;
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
