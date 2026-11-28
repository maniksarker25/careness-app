import 'dart:convert';

ReceiverUser receiverUserFromJson(String str) =>
    ReceiverUser.fromJson(json.decode(str) as Map<String, dynamic>);

String receiverUserToJson(ReceiverUser data) => json.encode(data.toJson());

class ReceiverUser {
  final String? id;
  final String? user;
  final String? name;
  final String? profilePic;
  final bool? online;

  const ReceiverUser({
    this.id,
    this.name,
    this.user,
    this.profilePic,
    this.online,
  });

  ReceiverUser copyWith({
    String? id,
    String? name,
    String? user,
    String? profilePic,
    bool? online,
  }) =>
      ReceiverUser(
        id: id ?? this.id,
        name: name ?? this.name,
        user: user ?? this.user,
        profilePic: profilePic ?? this.profilePic,
        online: online ?? this.online,
      );

  factory ReceiverUser.fromJson(Map<String, dynamic> json) => ReceiverUser(
        id: (json["_id"] ?? json["id"])?.toString(),
        name: json["name"]?.toString(),
        user: json["user"]?.toString(),
        profilePic: (json["profile_image"] ??
                json["profileImage"] ??
                json["profile_pic"] ??
                json["profilePic"])
            ?.toString(),
        online: json["online"] == true,
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "user": user,
        "profile_pic": profilePic,
        "online": online,
      };
}
