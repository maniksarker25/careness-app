class BookingModel {
  bool? success;
  String? message;
  BookingData? data;

  BookingModel({this.success, this.message, this.data});

  BookingModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? BookingData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class BookingData {
  Meta? meta;
  List<Result>? result;

  BookingData({this.meta, this.result});

  BookingData.fromJson(Map<String, dynamic> json) {
    meta = json['meta'] != null ? Meta.fromJson(json['meta']) : null;
    if (json['result'] != null) {
      result = <Result>[];
      json['result'].forEach((v) {
        result!.add(Result.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (meta != null) {
      data['meta'] = meta!.toJson();
    }
    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Meta {
  int? page;
  int? limit;
  int? total;
  int? totalPage;

  Meta({this.page, this.limit, this.total, this.totalPage});

  Meta.fromJson(Map<String, dynamic> json) {
    page = json['page'];
    limit = json['limit'];
    total = json['total'];
    totalPage = json['totalPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['page'] = page;
    data['limit'] = limit;
    data['total'] = total;
    data['totalPage'] = totalPage;
    return data;
  }
}

class Result {
  String? sId;
  String? customerId;
  ShopId? shopId;
  String? staffId;
  List<Services>? services;
  String? startTime;
  String? endTime;
  String? status;
  int? totalPrice;
  int? totalDuration;
  String? bookingPaymentType;
  String? paymentStatus;
  String? paymentMethod;
  String? shopCategoryId;
  String? orderId;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? captureId;

  Result(
      {this.sId,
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
      this.paymentMethod,
      this.shopCategoryId,
      this.orderId,
      this.createdAt,
      this.updatedAt,
      this.iV,
      this.captureId});

  Result.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    customerId = json['customerId'];
    shopId = json['shopId'] != null ? ShopId.fromJson(json['shopId']) : null;
    staffId = json['staffId'];
    if (json['services'] != null) {
      services = <Services>[];
      json['services'].forEach((v) {
        services!.add(Services.fromJson(v));
      });
    }
    startTime = json['startTime'];
    endTime = json['endTime'];
    status = json['status'];
    totalPrice = json['totalPrice'];
    totalDuration = json['totalDuration'];
    bookingPaymentType = json['bookingPaymentType'];
    paymentStatus = json['paymentStatus'];
    paymentMethod = json['paymentMethod'];
    shopCategoryId = json['shopCategoryId'];
    orderId = json['orderId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    captureId = json['captureId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['customerId'] = customerId;
    if (shopId != null) {
      data['shopId'] = shopId!.toJson();
    }
    data['staffId'] = staffId;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    data['startTime'] = startTime;
    data['endTime'] = endTime;
    data['status'] = status;
    data['totalPrice'] = totalPrice;
    data['totalDuration'] = totalDuration;
    data['bookingPaymentType'] = bookingPaymentType;
    data['paymentStatus'] = paymentStatus;
    data['paymentMethod'] = paymentMethod;
    data['shopCategoryId'] = shopCategoryId;
    data['orderId'] = orderId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['captureId'] = captureId;
    return data;
  }
}

class ShopId {
  String? sId;
  List<String>? shopImages;
  Location? location;
  String? shopName;
  String? address;
  String? id;

  ShopId({this.sId, this.shopImages, this.location, this.shopName, this.address, this.id});

  ShopId.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    shopImages = json['shopImages']?.cast<String>();
    location =
        json['location'] != null ? Location.fromJson(json['location']) : null;
    shopName = json['shopName'];
    address = json['address'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['shopImages'] = shopImages;
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['shopName'] = shopName;
    data['address'] = address;
    data['id'] = id;
    return data;
  }
}

class Location {
  String? type;
  List<double>? coordinates;
  String? sId;

  Location({this.type, this.coordinates, this.sId});

  Location.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    coordinates = json['coordinates'].cast<double>();
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['coordinates'] = coordinates;
    data['_id'] = sId;
    return data;
  }
}

class Services {
  String? serviceId;
  int? price;
  String? sId;

  Services({this.serviceId, this.price, this.sId});

  Services.fromJson(Map<String, dynamic> json) {
    serviceId = json['serviceId'];
    price = json['price'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['serviceId'] = serviceId;
    data['price'] = price;
    data['_id'] = sId;
    return data;
  }
}
