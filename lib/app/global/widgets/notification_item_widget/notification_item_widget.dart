import 'package:carenes/app/data/models/notification_data.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';

class NotificationGroupWidget extends StatelessWidget {
  final NotificationGroup group;

  const NotificationGroupWidget({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: group.title,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          const SizedBox(height: 8),
          ...group.notifications.map((notification) {
            return Column(
              children: [
                NotificationItemWidget(item: notification),
                const Divider(height: 1, color: Colors.grey),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class NotificationItemWidget extends StatelessWidget {
  final NotificationItem item;

  const NotificationItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Icon
          item.icon,
          const SizedBox(width: 16),

          /// Notification Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Title
                CustomText(
                  textAlign: TextAlign.start,
                  maxLines: 3,
                  text: item.title,
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                  color: AppColors.black,
                ),
                const SizedBox(height: 4),

                /// Subtitle
                if (item.subtitle != null)
                  CustomText(
                    textAlign: TextAlign.start,
                    maxLines: 3,
                    text: item.subtitle!,
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: AppColors.bodyGrayMedium,
                  ),

                /// Actions (if any)
                if (item.actions != null && item.actions!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8, // Adds spacing between buttons
                      children: item.actions!.map((action) {
                        return ElevatedButton(
                          onPressed: () {
                            // Handle action
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: action.color,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(action.label),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),

          /// Time
          const SizedBox(width: 8),
          CustomText(
            textAlign: TextAlign.start,
            maxLines: 3,
            text: item.time,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: AppColors.black,
          ),
        ],
      ),
    );
  }
}
