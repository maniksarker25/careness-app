import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// general error fallback display with localized messaging and retry action
class GeneralErrorScreen extends StatelessWidget {
  const GeneralErrorScreen({super.key, required this.onTap});

  final VoidCallback onTap;

  // build clean error presentation consistent with application theme
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 48.r,
              ),
            ),
            SizedBox(height: 16.h),
            CustomText(
              text: "Whoops!!".tr,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
            SizedBox(height: 8.h),
            CustomText(
              text: "Something went wrong. Please try again.".tr,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.bodyGrayMedium,
              maxLines: 2,
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: 220.w,
              child: CustomButton(
                onTap: onTap,
                title: 'Try Again'.tr,
                isRadius: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
