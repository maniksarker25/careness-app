import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

// review status header widget displaying animated approval badge and completion headline
class ReviewStatusHeader extends StatelessWidget {
  const ReviewStatusHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // dual-ring layered badge visually conveying profile completion and verification
        Container(
          width: 96.w,
          height: 96.h,
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.08),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.2),
              width: 2,
            ),
          ),
          child: Center(
            child: Container(
              width: 68.w,
              height: 68.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 34.r,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
        ),
        Gap(22.h),

        // main status heading confirming profile submission
        CustomText(
          text: AppStrings.yourAccountIsCompleted.tr,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.secondaryDark,
          textAlign: TextAlign.center,
        ),
        Gap(10.h),

        // explanatory message reassuring owner about the review process and upcoming update
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: CustomText(
            text: AppStrings.reviewingProfileAndInfo.tr,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.bodyGrayHigh,
            textAlign: TextAlign.center,
            maxLines: 4,
          ),
        ),
      ],
    );
  }
}
