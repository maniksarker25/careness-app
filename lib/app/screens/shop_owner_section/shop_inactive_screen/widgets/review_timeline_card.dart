import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

// review timeline card widget illustrating verification milestones and progress
class ReviewTimelineCard extends StatelessWidget {
  const ReviewTimelineCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xffF9FBFB),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          // light primary border framing the card as official account feedback
          color: AppColors.primaryColor.withValues(alpha: 0.15),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // section title introducing the timeline
          Row(
            children: [
              Icon(
                Icons.fact_check_outlined,
                color: AppColors.primaryColor,
                size: 20.r,
              ),
              Gap(8.w),
              CustomText(
                text: AppStrings.profileUnderReview.tr,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryColor,
              ),
            ],
          ),
          Gap(14.h),

          // step 1: profile information successfully submitted
          _TimelineStep(
            isCompleted: true,
            isActive: false,
            title: AppStrings.shopProfileSubmitted.tr,
            subtitle: "Completed".tr,
            icon: Icons.check_circle_rounded,
            iconColor: Colors.green,
            showLine: true,
          ),

          // step 2: currently reviewing profile and information
          _TimelineStep(
            isCompleted: false,
            isActive: true,
            title: AppStrings.reviewingProfileInfoStep.tr,
            subtitle: "In Progress".tr,
            icon: Icons.hourglass_top_rounded,
            iconColor: const Color(0xffFF9800),
            showLine: true,
          ),

          // step 3: notification and dashboard access upon activation
          _TimelineStep(
            isCompleted: false,
            isActive: false,
            title: AppStrings.accountActivation.tr,
            subtitle: "Upcoming".tr,
            icon: Icons.radio_button_unchecked_rounded,
            iconColor: AppColors.bodyGrayMedium,
            showLine: false,
          ),
        ],
      ),
    );
  }
}

// individual milestone item on the verification timeline
class _TimelineStep extends StatelessWidget {
  final bool isCompleted;
  final bool isActive;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final bool showLine;

  const _TimelineStep({
    required this.isCompleted,
    required this.isActive,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.showLine,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              icon,
              size: 20.r,
              color: iconColor,
            ),
            if (showLine)
              Container(
                width: 2,
                height: 24.h,
                margin: EdgeInsets.symmetric(vertical: 2.h),
                // connecting track color indicating completed vs pending progression
                color: isCompleted
                    ? Colors.green.withValues(alpha: 0.4)
                    : AppColors.bodyGrayLight.withValues(alpha: 0.5),
              ),
          ],
        ),
        Gap(12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: title,
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppColors.secondaryDark : AppColors.bodyGrayHigh,
              ),
              Gap(2.h),
              CustomText(
                text: subtitle,
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: isActive ? const Color(0xffFF9800) : AppColors.bodyGrayMedium,
              ),
              if (showLine) Gap(10.h),
            ],
          ),
        ),
      ],
    );
  }
}
