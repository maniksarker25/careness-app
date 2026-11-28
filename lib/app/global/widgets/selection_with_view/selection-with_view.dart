import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Section With View All Button Widget
class SectionWithViewAll extends StatelessWidget {
  final String title;
  final VoidCallback onViewAllTap;

  const SectionWithViewAll({
    required this.title,
    required this.onViewAllTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: title,
          color: Colors.black,
          fontWeight: FontWeight.w500,
          fontSize: 24,
        ),
        const Spacer(),
        GestureDetector(
          onTap: onViewAllTap,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.viewColor,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              children: [
                CustomText(
                  text: AppStrings.viewALl.tr,
                  color: AppColors.secondaryDark,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  right: 8,
                  bottom: 4,
                ),
                Assets.icons.arrowUp.svg(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
