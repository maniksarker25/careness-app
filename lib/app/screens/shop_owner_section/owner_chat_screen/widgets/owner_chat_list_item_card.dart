import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_message_card/custom_message_card.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/chat_list_model.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OwnerChatListItemCard extends StatelessWidget {
  final ChatListModel conversation;

  const OwnerChatListItemCard({
    super.key,
    required this.conversation,
  });

  /// build absolute image url
  // Defensively prepends the backend base origin if the stored avatar is a relative upload path
  static String resolveImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return AppConstants.profileImage;
    final String clean = raw.trim().replaceAll(r'\', '/');
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }
    final String relative = clean.startsWith('/') ? clean.substring(1) : clean;
    return '${ApiUrl.networkUrl}$relative';
  }

  /// build preview subtitle from message content or attachment types
  String _buildPreviewSubtitle(bool isTyping) {
    if (isTyping) return "typing...";

    final lastMsg = conversation.lastMessage;
    if (lastMsg == null) return "";

    if (lastMsg.text != null && lastMsg.text!.trim().isNotEmpty) {
      return lastMsg.text!.trim();
    }
    if (lastMsg.imageUrl.isNotEmpty) {
      return "📷 Photo";
    }
    if (lastMsg.videoUrl.isNotEmpty) {
      return "🎥 Video";
    }
    if (lastMsg.pdfUrl.isNotEmpty) {
      return "📄 Document";
    }
    return "";
  }

  // build widget tree for owner chat list item
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SocketChatController>(
      builder: (controller) {
        // Counterpart profile ID used for socket events and 1-to-1 routing
        // Verify that the ID does not match the active user/shop to prevent "you can't message yourself"
        String opponentProfileId = conversation.userData?.id ?? "";
        if (opponentProfileId.isEmpty ||
            controller.checkIsMe(opponentProfileId)) {
          if (conversation.userData?.user != null &&
              !controller.checkIsMe(conversation.userData!.user)) {
            opponentProfileId = conversation.userData!.user!;
          } else if (conversation.lastMessage != null) {
            final lastMsg = conversation.lastMessage!;
            if (lastMsg.isMyMessage == false &&
                lastMsg.msgByUserId != null &&
                lastMsg.msgByUserId!.isNotEmpty) {
              opponentProfileId = lastMsg.msgByUserId!;
            } else if (lastMsg.isMyMessage == true &&
                lastMsg.receiverId != null &&
                lastMsg.receiverId!.isNotEmpty) {
              opponentProfileId = lastMsg.receiverId!;
            } else if (lastMsg.msgByUserId != null &&
                !controller.checkIsMe(lastMsg.msgByUserId)) {
              opponentProfileId = lastMsg.msgByUserId!;
            } else if (lastMsg.receiverId != null &&
                !controller.checkIsMe(lastMsg.receiverId)) {
              opponentProfileId = lastMsg.receiverId!;
            }
          }
        }

        final bool isOnline = controller.isUserOnline(opponentProfileId);
        final bool isTyping = controller.isUserTyping(opponentProfileId);

        final String userImage =
            resolveImageUrl(conversation.userData?.profileImage);
        final String title = conversation.userData?.name ?? "Customer";
        final String subtitle = _buildPreviewSubtitle(isTyping);

        final DateTime? timestamp =
            conversation.lastMessageAt ?? conversation.lastMessage?.createdAt;
        final String relativeTime = timestamp != null
            ? DateConverter().getRelativeTime(timestamp.toIso8601String())
            : "";

        return CustomMessageCard(
          isImage: true,
          isDate: true,
          isEdit: false,
          image: userImage,
          title: title,
          date: relativeTime,
          subtitle: subtitle,
          unseenCount: conversation.unseenMsg,
          isOnline: isOnline,
          isTyping: isTyping,
          onMessageTap: () async {
            // Open conversation and mark seen
            controller.openConversation(
              conversationId: conversation.id,
              receiverProfileId: opponentProfileId,
              receiverName: conversation.userData?.name,
              receiverImage: conversation.userData?.profileImage,
            );

            await Get.toNamed(
              AppRoute.messagingScreen,
              arguments: {
                "conversationId": conversation.id,
                "receiverProfileId": opponentProfileId,
                "receiverName": conversation.userData?.name ?? "",
                "receiverImage": conversation.userData?.profileImage ?? "",
              },
            );

            // Leaving messaging screen tears down active conversation ID
            controller.leaveMessagingScreen();
          },
        );
      },
    );
  }
}
