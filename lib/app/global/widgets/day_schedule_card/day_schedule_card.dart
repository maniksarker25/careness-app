import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:get/get.dart';

class DayScheduleCard extends StatelessWidget {
  final String day;
  final String timeRange;
  final VoidCallback? onEditTap;
  final bool isEdit;
  final bool isChecked;
  final ValueChanged<bool?>? onCheckboxChanged;

  const DayScheduleCard({
    super.key,
    required this.day,
    required this.timeRange,
    this.onEditTap,
    this.isEdit = false,
    required this.isChecked,
    this.onCheckboxChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.bodyGrayLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: day.tr,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
            bottom: 8,
          ),
          Row(
            children: [
              CustomText(
                text: timeRange.toLowerCase().contains("closed")
                    ? "Closed".tr
                    : timeRange,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.secondaryDark,
              ),
              const Spacer(),
              isEdit
                  ? Checkbox(
                      value: isChecked,
                      onChanged: onCheckboxChanged,
                      activeColor: AppColors.primaryColor,
                    )
                  : GestureDetector(
                      onTap: onEditTap,
                      child: Row(
                        children: [
                          Assets.icons.edit.svg(),
                          CustomText(
                            left: 4,
                            text: AppStrings.edit.tr,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
