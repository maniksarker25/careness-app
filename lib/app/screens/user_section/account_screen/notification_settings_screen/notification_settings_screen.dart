import 'package:carenes/app/controller/notification_preferences_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class NotificationSettingsScreen extends StatelessWidget {
  NotificationSettingsScreen({super.key});

  final NotificationPreferencesController controller =
      Get.find<NotificationPreferencesController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.notification.tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        switch (controller.status.value) {
          case Status.loading:
            return const CustomLoader();
          case Status.internetError:
            return NoInternetScreen(onTap: controller.load);
          case Status.error:
            return GeneralErrorScreen(onTap: controller.load);
          case Status.completed:
            return ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              children: [
                _section('bookings', 'Bookings & changes'.tr,
                    note: 'The booking confirmation e-mail is always sent.'.tr),
                _section('reminders', 'Appointment reminders'.tr),
                _section('reviews', 'Review requests'.tr),
                _section('chat', 'Chat'.tr),
              ],
            );
        }
      }),
    );
  }

  Widget _section(String category, String title, {String? note}) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
          if (note != null) ...[
            SizedBox(height: 4.h),
            CustomText(
              text: note,
              fontSize: 12,
              maxLines: 3,
              textAlign: TextAlign.start,
              color: Colors.grey[600]!,
            ),
          ],
          _switchRow(category, 'push', 'Push'.tr),
          _switchRow(category, 'email', 'E-mail'.tr),
        ],
      ),
    );
  }

  Widget _switchRow(String category, String channel, String label) {
    return Row(
      children: [
        Expanded(
          child: CustomText(
            text: label,
            fontSize: 14,
            textAlign: TextAlign.start,
            color: AppColors.black,
          ),
        ),
        Obx(() => Switch.adaptive(
              value: controller.value(category, channel),
              activeColor: AppColors.primaryColor,
              onChanged: (v) => controller.toggle(category, channel, v),
            )),
      ],
    );
  }
}
