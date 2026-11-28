import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class RoleSelectionWidget extends StatelessWidget {
  final Map<UserRole, String> roles; // Mapping role values to their labels
  final Rx<UserRole> selectedRole;
  final Function(UserRole) onChanged;

  const RoleSelectionWidget({
    super.key,
    required this.roles,
    required this.selectedRole,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: roles.entries.map((entry) {
        final icon = entry.key == UserRole.customer
            ? Icons.person_outline_rounded
            : Icons.storefront_outlined;
        
        final description = entry.key == UserRole.customer
            ? "I want to book appointments".tr
            : "I offer beauty services".tr;

        return Obx(() {
          final currentIsSelected = selectedRole.value == entry.key;
          return GestureDetector(
            onTap: () => onChanged(entry.key),
            child: Container(
              margin: EdgeInsets.only(bottom: 16.h),
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: currentIsSelected
                    ? AppColors.primaryColor.withValues(alpha: 0.05)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: currentIsSelected
                      ? AppColors.primaryColor
                      : Colors.grey[300]!,
                  width: currentIsSelected ? 2.w : 1.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: currentIsSelected
                          ? AppColors.primaryColor.withValues(alpha: 0.1)
                          : Colors.grey[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: currentIsSelected
                          ? AppColors.primaryColor
                          : Colors.grey[600],
                      size: 26.r,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          textAlign: TextAlign.start,
                          text: entry.value,
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color: AppColors.secondaryDark,
                        ),
                        SizedBox(height: 4.h),
                        CustomText(
                          textAlign: TextAlign.start,
                          text: description,
                          fontSize: 12.sp,
                          color: AppColors.bodyGrayMedium,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  Radio<UserRole>(
                    value: entry.key,
                    groupValue: selectedRole.value,
                    onChanged: (value) => onChanged(value!),
                    activeColor: AppColors.primaryColor,
                  ),
                ],
              ),
            ),
          );
        });
      }).toList(),
    );
  }
}
