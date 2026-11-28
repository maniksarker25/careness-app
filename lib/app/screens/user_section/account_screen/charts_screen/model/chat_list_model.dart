import 'dart:convert';
import 'massage_model.dart';

List<ChatListModel> chatListModelFromJson(String str) =>
    List<ChatListModel>.from(
      (json.decode(str) as List<dynamic>).map(
        (x) => ChatListModel.fromJson(x as Map<String, dynamic>),
      ),
    );

String chatListModelToJson(List<ChatListModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ChatListModel {
  final String? id;
  final UserData? userData;
  final int? unseenMsg;
  final Message? lastMessage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastMessageAt;

  const ChatListModel({
    this.id,
    this.userData,
    this.unseenMsg,
    this.lastMessage,
    this.createdAt,
    this.updatedAt,
    this.lastMessageAt,
  });

  // Getter for backwards-compatibility with previous UI code
  Message? get lastMsg => lastMessage;

  ChatListModel copyWith({
    String? id,
    UserData? userData,
    int? unseenMsg,
    Message? lastMessage,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastMessageAt,
  }) =>
      ChatListModel(
        id: id ?? this.id,
        userData: userData ?? this.userData,
        unseenMsg: unseenMsg ?? this.unseenMsg,
        lastMessage: lastMessage ?? this.lastMessage,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      );

  factory ChatListModel.fromJson(Map<String, dynamic> json) {
    // Both _id and conversationId are supported to handle REST list responses and socket update payloads
    final String? conversationId = (json["_id"] ?? json["conversationId"])?.toString();

    // Parse last message object whether provided as 'lastMessage' or legacy 'lastMsg'
    Message? parsedLastMessage;
    if (json["lastMessage"] != null && json["lastMessage"] is Map) {
      parsedLastMessage = Message.fromJson(
        Map<String, dynamic>.from(json["lastMessage"] as Map),
      );
    } else if (json["lastMsg"] != null && json["lastMsg"] is Map) {
      parsedLastMessage = Message.fromJson(
        Map<String, dynamic>.from(json["lastMsg"] as Map),
      );
    }

    // Parse last message timestamp for list ordering
    DateTime? parsedLastMessageAt;
    if (json["lastMessageAt"] != null) {
      parsedLastMessageAt = DateTime.tryParse(json["lastMessageAt"].toString());
    } else if (parsedLastMessage?.createdAt != null) {
      parsedLastMessageAt = parsedLastMessage!.createdAt;
    }

    return ChatListModel(
      id: conversationId,
      userData: json["userData"] == null || json["userData"] is! Map
          ? null
          : UserData.fromJson(Map<String, dynamic>.from(json["userData"] as Map)),
      unseenMsg: (json["unseenMsg"] as num?)?.toInt() ??
          (json["unreadDelta"] as num?)?.toInt() ??
          0,
      lastMessage: parsedLastMessage,
      createdAt: json["createdAt"] != null
          ? DateTime.tryParse(json["createdAt"].toString())
          : null,
      updatedAt: json["updatedAt"] != null
          ? DateTime.tryParse(json["updatedAt"].toString())
          : null,
      lastMessageAt: parsedLastMessageAt,
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "userData": userData?.toJson(),
        "unseenMsg": unseenMsg,
        "lastMessage": lastMessage?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "lastMessageAt": lastMessageAt?.toIso8601String(),
      };
}

class UserData {
  final String? id;
  final String? user;
  final String? name;
  final String? email;
  final String? profileImage;

  const UserData({
    this.id,
    this.user,
    this.name,
    this.email,
    this.profileImage,
  });

  UserData copyWith({
    String? id,
    String? user,
    String? name,
    String? email,
    String? profileImage,
  }) =>
      UserData(
        id: id ?? this.id,
        user: user ?? this.user,
        name: name ?? this.name,
        email: email ?? this.email,
        profileImage: profileImage ?? this.profileImage,
      );

  factory UserData.fromJson(Map<String, dynamic> json) {
    // Both _id and id are checked as profile ID for the counterpart user
    final String? profileId = (json["_id"] ?? json["id"])?.toString();

    // Safely extract user ID whether provided as nested object or raw ID string
    final dynamic rawUser = json["user"];
    final String? userAccount = rawUser is Map
        ? (rawUser["_id"] ?? rawUser["id"])?.toString()
        : rawUser?.toString();

    // Support combined first/last name if single display name is not provided
    final String? rawName = json["name"]?.toString();
    final String compositeName =
        "${json["firstName"] ?? ""} ${json["lastName"] ?? ""}".trim();
    final String? displayName = (rawName != null && rawName.trim().isNotEmpty)
        ? rawName
        : (compositeName.isNotEmpty ? compositeName : null);

    final String? userEmail = json["email"]?.toString();
    // Accommodate snake_case profile_image and camelCase profileImage
    final String? avatar =
        (json["profile_image"] ?? json["profileImage"] ?? json["profile_pic"])?.toString();

    return UserData(
      id: profileId,
      user: userAccount,
      name: displayName,
      email: userEmail,
      profileImage: avatar,
    );
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "user": user,
        "name": name,
        "email": email,
        "profile_image": profileImage,
      };
}
