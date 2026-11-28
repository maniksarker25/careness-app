import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

// offline connectivity fallback display with localized messaging and retry action
class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key, required this.onTap});
  final VoidCallback onTap;

  // build centered responsive offline view that never overflows its container
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Assets.images.noInternet.image(height: 140.h, fit: BoxFit.contain),
            CustomText(
              top: 16,
              text: 'Whoops!!'.tr,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryDark,
              bottom: 8,
            ),
            CustomText(
              text:
                  'No internet connection was found. Check your connection or try again.'
                      .tr,
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.bodyGrayMedium,
              maxLines: 3,
            ),
            const Gap(24),

            // retry action button with fitted content so translation is never cut off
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
