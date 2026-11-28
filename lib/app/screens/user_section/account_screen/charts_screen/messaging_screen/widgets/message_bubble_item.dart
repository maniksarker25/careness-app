import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/image_view/image_view.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/massage_model.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MessageBubbleItem extends StatelessWidget {
  final Message message;
  final bool isMe;
  final String? receiverProfilePic;

  const MessageBubbleItem({
    super.key,
    required this.message,
    required this.isMe,
    this.receiverProfilePic,
  });

  /// build absolute image url
  static String resolveImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return "";
    final String clean = raw.trim().replaceAll(r'\', '/');
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }
    final String relative = clean.startsWith('/') ? clean.substring(1) : clean;
    return '${ApiUrl.networkUrl}$relative';
  }

  @override
  Widget build(BuildContext context) {
    final String opponentAvatar = resolveImageUrl(receiverProfilePic);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1.0 - value) * 12.0),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            // Opponent avatar displayed on incoming messages
            if (!isMe) ...[
              CustomNetworkImage(
                imageUrl: opponentAvatar.isNotEmpty
                    ? opponentAvatar
                    : AppConstants.profileImage,
                height: 36.r,
                width: 36.r,
                boxShape: BoxShape.circle,
              ),
              SizedBox(width: 8.w),
            ] else ...[
              SizedBox(width: 48.w),
            ],

            // Message Bubble content
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primaryColor : Colors.white,
                      border: isMe ? null : Border.all(color: Colors.grey[200]!),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                        bottomLeft: isMe ? Radius.circular(16.r) : Radius.circular(4.r),
                        bottomRight: isMe ? Radius.circular(4.r) : Radius.circular(16.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isMe
                              ? AppColors.primaryColor.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.03),
                          blurRadius: 4.r,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        // Image attachments preview
                        if (message.imageUrl.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(bottom: 6.h),
                            child: Wrap(
                              spacing: 6.w,
                              runSpacing: 6.h,
                              children: List.generate(
                                message.imageUrl.length,
                                (idx) {
                                  final String fullUrl =
                                      resolveImageUrl(message.imageUrl[idx]);
                                  if (fullUrl.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return InkWell(
                                    onTap: () => Get.to(
                                      () => ImageView(imageUrl: fullUrl),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: CustomNetworkImage(
                                        imageUrl: fullUrl,
                                        height: 120.h,
                                        width: 120.w,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                        // Text content
                        if (message.text != null && message.text!.isNotEmpty)
                          CustomText(
                            textAlign: TextAlign.start,
                            maxLines: 1000,
                            fontSize: 14,
                            color: isMe ? Colors.white : Colors.black87,
                            text: message.text!,
                          ),
                      ],
                    ),
                  ),

                  // Message timestamp & delivery ticks
                  Padding(
                    padding: EdgeInsets.only(
                      left: isMe ? 0 : 4.w,
                      right: isMe ? 4.w : 0,
                      top: 4.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.createdAt != null)
                          CustomText(
                            text: DateFormat('HH:mm').format(
                              message.createdAt!.toLocal(),
                            ),
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        if (isMe) ...[
                          SizedBox(width: 4.w),
                          if (message.isSending)
                            SizedBox(
                              width: 10.r,
                              height: 10.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: Colors.grey,
                              ),
                            )
                          else if (message.seen == true)
                            Icon(
                              Icons.done_all_rounded,
                              size: 14.r,
                              color: AppColors.primaryColor,
                            )
                          else
                            Icon(
                              Icons.done_rounded,
                              size: 14.r,
                              color: Colors.grey,
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (!isMe) SizedBox(width: 48.w),
          ],
        ),
      ),
    );
  }
}
