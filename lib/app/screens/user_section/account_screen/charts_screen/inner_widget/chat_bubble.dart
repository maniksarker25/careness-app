import 'package:carenes/app/controller/message_controller.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ChatBubbleMessage extends StatefulWidget {
  const ChatBubbleMessage({
    super.key,
  });

  @override
  State<ChatBubbleMessage> createState() => _ChatBubbleMessageState();
}

class _ChatBubbleMessageState extends State<ChatBubbleMessage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: GetBuilder<MessageController>(builder: (controller) {
        return ListView.builder(
            reverse: true,
            controller: controller.scrollController,
            itemCount: controller.inboxChat.length,
            itemBuilder: (context, index) {
              if (index < controller.inboxChat.length) {
                // Get sender info
                String sender = controller.inboxChat[index]["sender"];
                String message = controller.inboxChat[index]["message"];
                String messageType = controller.inboxChat[index]["messageType"];

                // You can replace this with dynamic logic for user images
                String imageUrl = sender == "0"
                    ? AppConstants.profileImage // Image for sender 0
                    : AppConstants.profileImage; // Image for sender 1

                return Column(
                  //=======================Align the text based on user=================
                  crossAxisAlignment: sender == "0"
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Row(
                        mainAxisAlignment: sender == "0"
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sender == "1") ...[
                            // Sender's profile image on the left
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: NetworkImage(imageUrl),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (messageType == "text")
                            Flexible(
                              child: Row(
                                mainAxisAlignment: sender == "0"
                                    ? MainAxisAlignment.end
                                    : MainAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(8.r),
                                            topRight: Radius.circular(8.r),
                                            bottomLeft: sender == "1"
                                                ? Radius.circular(8.r)
                                                : Radius.circular(0.r),
                                            bottomRight: sender == "0"
                                                ? Radius.circular(8.r)
                                                : Radius.circular(0.r),
                                          ),
                                          color: sender == "1"
                                              ? AppColors.primaryColor
                                              : AppColors.chatBg),
                                      child: CustomText(
                                        maxLines: 10,
                                        textAlign: TextAlign.left,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        text: message,
                                        color: sender == "1"
                                            ? AppColors.white
                                            : AppColors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (sender == "0") ...[
                            const SizedBox(width: 8),
                            // Sender's profile image on the right
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: NetworkImage(imageUrl),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            });
      }),
    );
  }
}
