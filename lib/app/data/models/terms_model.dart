import 'dart:convert';

class TermsModel {
  bool? success;
  String? message;
  TermsData? data;

  TermsModel({
    this.success,
    this.message,
    this.data,
  });

  factory TermsModel.fromRawJson(String str) =>
      TermsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TermsModel.fromJson(Map<String, dynamic> json) => TermsModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] != null && json["data"] is Map<String, dynamic>
            ? TermsData.fromJson(json["data"])
            : null, // ✅ `null` হলে সেট করবো
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class TermsData {
  String? id;
  String? descriptionForCustomerApp;
  String? descriptionForClientApp;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? dataId;

  TermsData({
    this.id,
    this.descriptionForCustomerApp,
    this.descriptionForClientApp,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.dataId,
  });

  factory TermsData.fromRawJson(String str) =>
      TermsData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TermsData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TermsData();
    return TermsData(
      id: json["_id"],
      descriptionForCustomerApp: json["descriptionForCustomerApp"],
      descriptionForClientApp: json["descriptionForClientApp"],
      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"].toString())
          : null,
      updatedAt: json["updatedAt"] != null
          ? DateTime.tryParse(json["updatedAt"].toString())
          : null,
      v: json["__v"],
      dataId: json["id"],
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "descriptionForCustomerApp": descriptionForCustomerApp,
        "descriptionForClientApp": descriptionForClientApp,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "id": dataId,
      };
}
