import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ChatAppBarTitle extends StatelessWidget {
  final String title;

  const ChatAppBarTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SocketChatController>(
      builder: (controller) {
        final String? opponentProfileId =
            controller.currentReceiverProfileId.value;
        final bool isOnline = controller.isUserOnline(opponentProfileId);
        final bool isTyping = controller.isUserTyping(opponentProfileId);

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomText(
              text: title.isNotEmpty ? title : "Chat".tr,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
            if (isTyping)
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: const Text(
                  "typing...",
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryColor,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else if (isOnline)
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7.r,
                      height: 7.r,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    const Text(
                      "Online",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
