import 'dart:convert';

import 'package:carenes/app/data/models/booking_payment_info.dart';
import 'package:carenes/app/data/models/pending_request.dart';

class SingleBookingModel {
  bool? success;
  String? message;
  SingleBookingData? data;

  SingleBookingModel({
    this.success,
    this.message,
    this.data,
  });

  factory SingleBookingModel.fromRawJson(String str) =>
      SingleBookingModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SingleBookingModel.fromJson(Map<String, dynamic> json) =>
      SingleBookingModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : SingleBookingData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class SingleBookingData {
  String? id;
  CustomerId? customerId;
  ShopId? shopId;
  StaffId? staffId; // Changed to StaffId model
  List<Service>? services;
  DateTime? startTime;
  DateTime? endTime;
  String? status;
  int? totalPrice;
  int? totalDuration;
  String? bookingPaymentType;
  String? paymentStatus;
  String? shopCategoryId;
  String? address;
  PendingRequest? pendingRequest;
  String? displayStatus;
  // refunds / refund window / payout of online bookings (null for pay at salon)
  BookingPaymentInfo? payment;
  // Q7a: who cancelled ('customer' | 'client' | 'system'), when and why
  String? canceledBy;
  DateTime? canceledAt;
  String? cancelReason;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  SingleBookingData({
    this.id,
    this.customerId,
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
    this.address,
    this.pendingRequest,
    this.displayStatus,
    this.payment,
    this.canceledBy,
    this.canceledAt,
    this.cancelReason,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory SingleBookingData.fromRawJson(String str) =>
      SingleBookingData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SingleBookingData.fromJson(Map<String, dynamic> json) =>
      SingleBookingData(
        id: json["_id"],
        customerId: json["customerId"] == null
            ? null
            : CustomerId.fromJson(json["customerId"]),
        shopId: json["shopId"] == null ? null : ShopId.fromJson(json["shopId"]),
        staffId:
            json["staffId"] == null ? null : StaffId.fromJson(json["staffId"]),
        services: json["services"] == null
            ? []
            : List<Service>.from(
                json["services"]!.map((x) => Service.fromJson(x))),
        startTime: json["startTime"] == null
            ? null
            : DateTime.parse(json["startTime"]),
        endTime:
            json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
        status: json["status"],
        totalPrice: json["totalPrice"],
        totalDuration: json["totalDuration"],
        bookingPaymentType: json["paymentType"] ?? json["bookingPaymentType"],
        paymentStatus: json["paymentStatus"],
        shopCategoryId: json["shopCategoryId"],
        // Extract address from root or embedded shop payload to prevent null fallback to salon name
        address: json["address"] ??
            json["shopAddress"] ??
            (json["shopId"] is Map ? json["shopId"]["address"] : null),
        pendingRequest: PendingRequest.fromJson(json["pendingRequest"]),
        displayStatus: json["displayStatus"]?.toString(),
        payment: BookingPaymentInfo.fromJson(json["payment"]),
        canceledBy: json["canceledBy"],
        // older cancellations have no canceledAt: the last update is the cancel
        canceledAt: DateTime.tryParse(
            (json["canceledAt"] ?? json["updatedAt"])?.toString() ?? ""),
        cancelReason: json["cancelReason"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "customerId": customerId?.toJson(),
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
        "bookingPaymentType": bookingPaymentType,
        "paymentStatus": paymentStatus,
        "shopCategoryId": shopCategoryId,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

class CustomerId {
  String? id;
  String? firstName;
  String? lastName;
  String? profileImage;

  CustomerId({
    this.id,
    this.firstName,
    this.lastName,
    this.profileImage,
  });

  factory CustomerId.fromRawJson(String str) =>
      CustomerId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CustomerId.fromJson(Map<String, dynamic> json) => CustomerId(
        id: json["_id"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        profileImage: json["profile_image"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "firstName": firstName,
        "lastName": lastName,
        "profile_image": profileImage,
      };
}

class ShopId {
  String? id;
  List<String>? shopImages;
  Location? location;
  String? shopName;
  String? address;
  String? shopIdId;

  ShopId({
    this.id,
    this.shopImages,
    this.location,
    this.shopName,
    this.address,
    this.shopIdId,
  });

  factory ShopId.fromRawJson(String str) => ShopId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ShopId.fromJson(Map<String, dynamic> json) => ShopId(
        id: json["_id"],
        shopImages: json["shopImages"] == null
            ? []
            : List<String>.from(json["shopImages"]!.map((x) => x)),
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        shopName: json["shopName"],
        // Check both direct address and nested location address so backend schema differences are resolved
        address: json["address"] ??
            json["shopAddress"] ??
            (json["location"] is Map ? json["location"]["address"] : null),
        shopIdId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "shopImages": shopImages == null
            ? []
            : List<dynamic>.from(shopImages!.map((x) => x)),
        "location": location?.toJson(),
        "shopName": shopName,
        "address": address,
        "id": shopIdId,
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

class StaffId {
  String? id;
  String? name;

  StaffId({
    this.id,
    this.name,
  });

  factory StaffId.fromRawJson(String str) => StaffId.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StaffId.fromJson(Map<String, dynamic> json) => StaffId(
        id: json["_id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
      };
}

class Service {
  ServiceId? serviceId;
  int? price;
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
        price: json["price"],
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
