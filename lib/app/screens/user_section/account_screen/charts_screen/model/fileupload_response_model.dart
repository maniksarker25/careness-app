// To parse this JSON data, do
//
//     final fileUploadModel = fileUploadModelFromJson(jsonString);

import 'dart:convert';

FileUploadModel fileUploadModelFromJson(String str) =>
    FileUploadModel.fromJson(json.decode(str));

String fileUploadModelToJson(FileUploadModel data) =>
    json.encode(data.toJson());

class FileUploadModel {
  final bool? success;
  final String? message;
  final List<String>? data;

  FileUploadModel({
    this.success,
    this.message,
    this.data,
  });

  FileUploadModel copyWith({
    bool? success,
    String? message,
    List<String>? data,
  }) =>
      FileUploadModel(
        success: success ?? this.success,
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory FileUploadModel.fromJson(Map<String, dynamic> json) =>
      FileUploadModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<String>.from(json["data"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x)),
      };
}
