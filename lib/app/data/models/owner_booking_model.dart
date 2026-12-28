import 'dart:convert';

import 'package:carenes/app/data/models/pending_request.dart';

class OwnerBookingModel {
  bool? success;
  String? message;
  OwnerBookingData? data;

  OwnerBookingModel({
    this.success,
    this.message,
    this.data,
  });

  factory OwnerBookingModel.fromRawJson(String str) =>
      OwnerBookingModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory OwnerBookingModel.fromJson(Map<String, dynamic> json) =>
      OwnerBookingModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : OwnerBookingData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class OwnerBookingData {
  Meta? meta;
  List<Result>? result;

  OwnerBookingData({
    this.meta,
    this.result,
  });

  factory OwnerBookingData.fromRawJson(String str) =>
      OwnerBookingData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory OwnerBookingData.fromJson(Map<String, dynamic> json) =>
      OwnerBookingData(
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        result: json["result"] == null
            ? []
            : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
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

class Result {
  String? id;
  String? customerId;
  CustomerInfo? customerInfo;
  ShopId? shopId;
  StaffId? staffId;
  List<Service>? services;
  DateTime? startTime;
  DateTime? endTime;
  String? status;
  double? totalPrice;
  int? totalDuration;
  String? bookingPaymentType;
  String? paymentStatus;
  String? shopCategoryId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  // walk-in customer entered by the shop on a self-booking (no customer account)
  String? walkInCustomerName;
  String? walkInCustomerPhone;
  String? walkInCustomerEmail;
  PendingRequest? pendingRequest;
  String? displayStatus;
  // this customer's no-shows / short-notice cancellations at this salon
  int noShows;
  int shortNoticeCancellations;
  bool isNoShow;

  Result({
    this.id,
    this.customerId,
    this.customerInfo,
    this.shopId,
    this.staffId,
    this.services,
    this.startTime,
    this.endTime,
    this.status,
    this.totalPrice,
    this.totalDuration,
    this.bookingPaymentType,
    this.paymentStatus,
    this.shopCategoryId,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.walkInCustomerName,
    this.walkInCustomerPhone,
    this.walkInCustomerEmail,
    this.noShows = 0,
    this.shortNoticeCancellations = 0,
    this.isNoShow = false,
    this.pendingRequest,
    this.displayStatus,
  });

  factory Result.fromRawJson(String str) => Result.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Result.fromJson(Map<String, dynamic> json) {
    // customerId can be a plain string ID or a populated object
    String? customerIdStr;
    CustomerInfo? customerInfoObj;
    final rawCustomer = json["customerId"];
    if (rawCustomer is Map<String, dynamic>) {
      customerIdStr = rawCustomer["_id"] ?? rawCustomer["user"] ?? "";
      customerInfoObj = CustomerInfo.fromJson(rawCustomer);
    } else if (rawCustomer is String) {
      customerIdStr = rawCustomer;
    } else {
      customerIdStr = "";
    }

    return Result(
      id: json["_id"],
      customerId: customerIdStr,
      customerInfo: customerInfoObj,
      shopId: json["shopId"] == null ? null : ShopId.fromJson(json["shopId"]),
      staffId:
          json["staffId"] == null ? null : StaffId.fromJson(json["staffId"]),
      services: json["services"] == null
          ? []
          : List<Service>.from(
              json["services"]!.map((x) => Service.fromJson(x))),
      startTime:
          json["startTime"] == null ? null : DateTime.parse(json["startTime"]),
      endTime: json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
      status: json["status"],
      totalPrice: json["totalPrice"]?.toDouble(),
      totalDuration: json["totalDuration"],
      bookingPaymentType: json["paymentType"],
      isNoShow: json["isNoShow"] == true,
      paymentStatus: json["paymentStatus"],
      shopCategoryId: json["shopCategoryId"],
      createdAt:
          json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
      updatedAt:
          json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
      v: json["__v"],
      walkInCustomerName: json["walkInCustomerName"],
      walkInCustomerPhone: json["walkInCustomerPhone"],
      walkInCustomerEmail: json["walkInCustomerEmail"],
      pendingRequest: PendingRequest.fromJson(json["pendingRequest"]),
      displayStatus: json["displayStatus"]?.toString(),
      noShows: (json["customerStats"]?["noShows"] as num?)?.toInt() ?? 0,
      shortNoticeCancellations:
          (json["customerStats"]?["shortNoticeCancellations"] as num?)
                  ?.toInt() ??
              0,
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "customerId": customerId,
        "shopId": shopId?.toJson(),
        "staffId": staffId?.toJson(),
        "services": services == null
            ? []
            : List<dynamic>.from(services!.map((x) => x.toJson())),
        "startTime": startTime?.toIso8601String(),
        "endTime": endTime?.toIso8601String(),
        "status": status,
        "totalPrice": totalPrice,
        "totalDuration": totalDuration,
        "paymentType": bookingPaymentType,
        "paymentStatus": paymentStatus,
        "shopCategoryId": shopCategoryId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "walkInCustomerName": walkInCustomerName,
        "walkInCustomerPhone": walkInCustomerPhone,
      };
}

class Service {
  ServiceId? serviceId;
  double? price;
  String? id;

  Service({
    this.serviceId,
    this.price,
    this.id,
  });

  factory Service.fromRawJson(String str) => Service.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Service.fromJson(Map<String, dynamic> json) => Service(
        serviceId: json["serviceId"] == null
            ? null
            : ServiceId.fromJson(json["serviceId"]),
        price: json["price"]?.toDouble(),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "serviceId": serviceId?.toJson(),
        "price": price,
        "_id": id,
      };
}

class ServiceId {
  String? id;
  String? serviceName;
  int? durationMinutes;
  int? price;

  ServiceId({
    this.id,
    this.serviceName,
    this.durationMinutes,
    this.price,
  });

  factory ServiceId.fromRawJson(String str) =>
      ServiceId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceId.fromJson(Map<String, dynamic> json) => ServiceId(
        id: json["_id"],
        serviceName: json["serviceName"],
        durationMinutes: json["durationMinutes"],
        price: json["price"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "serviceName": serviceName,
        "durationMinutes": durationMinutes,
        "price": price,
      };
}

class ShopId {
  String? id;
  String? shopName;
  String? shopIdId;

  ShopId({
    this.id,
    this.shopName,
    this.shopIdId,
  });

  factory ShopId.fromRawJson(String str) => ShopId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopId.fromJson(Map<String, dynamic> json) => ShopId(
        id: json["_id"],
        shopName: json["shopName"],
        shopIdId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shopName": shopName,
        "id": shopIdId,
      };
}

class StaffId {
  String? id;
  String? name;
  String? appointmentColor;

  StaffId({
    this.id,
    this.name,
    this.appointmentColor,
  });

  factory StaffId.fromRawJson(String str) => StaffId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffId.fromJson(Map<String, dynamic> json) => StaffId(
        id: json["_id"],
        name: json["name"],
        appointmentColor: json["appointmentColor"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "appointmentColor": appointmentColor,
      };
}

/// Customer information parsed from populated customerId object
class CustomerInfo {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? phoneNumber;
  String? profileImage;

  CustomerInfo({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.profileImage,
  });

  factory CustomerInfo.fromJson(Map<String, dynamic> json) => CustomerInfo(
        id: json["_id"] ?? json["user"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        email: json["email"],
        phoneNumber: (json["phoneNumber"] ?? json["phone"])?.toString(),
        profileImage: json["profile_image"],
      );

  String get fullName {
    final first = firstName ?? '';
    final last = lastName ?? '';
    final name = '$first $last'.trim();
    return name.isNotEmpty ? name : 'Kunde';
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "phoneNumber": phoneNumber,
        "profile_image": profileImage,
      };
}
