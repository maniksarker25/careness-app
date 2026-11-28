import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

// review edit notice card widget clarifying that profile details remain editable during review
class ReviewEditNoticeCard extends StatelessWidget {
  const ReviewEditNoticeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.gray10,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.edit_note_rounded,
            color: AppColors.secondaryDark,
            size: 26.r,
          ),
          Gap(12.w),
          Expanded(
            child: CustomText(
              text: AppStrings.updateInfoWhileInReview.tr,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.secondaryDark,
              textAlign: TextAlign.start,
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}
