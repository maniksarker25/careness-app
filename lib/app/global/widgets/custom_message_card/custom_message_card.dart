import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CustomMessageCard extends StatelessWidget {
  const CustomMessageCard({
    super.key,
    required this.image,
    required this.title,
    required this.date,
    required this.subtitle,
    this.isImage,
    this.isEdit,
    this.onTap,
    this.onMessageTap,
    this.isDate,
    this.onDelete,
    this.unseenCount,
    this.isOnline = false,
    this.isTyping = false,
  });

  final String image;
  final String title;
  final String date;
  final String subtitle;
  final bool? isImage;
  final bool? isEdit;
  final bool? isDate;
  final VoidCallback? onTap;
  final VoidCallback? onMessageTap;
  final VoidCallback? onDelete;
  final int? unseenCount;
  final bool isOnline;
  final bool isTyping;

  @override
  Widget build(BuildContext context) {
    final bool isUnread = unseenCount != null && unseenCount! > 0;

    return GestureDetector(
      onTap: onMessageTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar representation with optional online presence indicator
                isImage == true
                    ? Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CustomNetworkImage(
                            boxShape: BoxShape.circle,
                            imageUrl: image,
                            height: 56,
                            width: 56,
                          ),
                          if (isOnline)
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )
                    : Container(
                        padding: const EdgeInsets.all(15),
                        decoration: const BoxDecoration(
                          color: AppColors.gray10,
                          shape: BoxShape.circle,
                        ),
                        child: Assets.icons.money.svg(),
                      ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomText(
                              textAlign: TextAlign.start,
                              text: title,
                              color: AppColors.black,
                              fontSize: 18,
                              maxLines: 1,
                              fontWeight:
                                  isUnread ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          if (isDate == true)
                            CustomText(
                              text: date,
                              color: isUnread
                                  ? AppColors.primaryColor
                                  : AppColors.black,
                              fontSize: 14,
                              fontWeight:
                                  isUnread ? FontWeight.w600 : FontWeight.w400,
                            )
                          else
                            IconButton(
                              onPressed: onDelete,
                              icon: const Icon(Icons.delete),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (isEdit == true)
                        Row(
                          children: [
                            CustomText(
                              textAlign: TextAlign.start,
                              maxLines: 1,
                              text: subtitle,
                              color: AppColors.bodyGrayMedium,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                            const Spacer(),
                            Assets.icons.edit.svg(),
                            GestureDetector(
                              onTap: onTap,
                              child: CustomText(
                                left: 5,
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                text: AppStrings.edit.tr,
                                color: AppColors.primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: isTyping
                                  ? Text(
                                      "typing...".tr,
                                      style: const TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: 14,
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : CustomText(
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      text: subtitle,
                                      color: isUnread
                                          ? AppColors.black
                                          : AppColors.bodyGrayMedium,
                                      fontSize: 14,
                                      fontWeight: isUnread
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                            ),
                            if (isUnread)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  unseenCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(color: AppColors.bodyGrayLight),
          ],
        ),
      ),
    );
  }
}
