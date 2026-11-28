import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/controllers/genarel_controller/genarel_controller.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/role_selection_widget/role_selection_widget.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import 'package:carenes/app/utils/app_constants.dart';

class RoleScreen extends StatelessWidget {
  RoleScreen({super.key});

  final GenarlController _genarlController = Get.find<GenarlController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: 88.h, horizontal: 16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Section
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    text: AppStrings.welcomeTo.tr,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                  SvgPicture.asset(
                    'assets/images/careness_svg_logo.svg',
                    height: 145,
                  ),
                ],
              ),
              SizedBox(height: 100.h),

              // Title Section
              CustomText(
                text: AppStrings.chooseYourRoleIn.tr,
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryDark,
                bottom: 15,
              ),
              Gap(15.h),

              // Role Selection
              RoleSelectionWidget(
                roles: {
                  UserRole.customer: AppStrings.customer.tr,
                  UserRole.shopOwner: AppStrings.shopOwner.tr,
                },
                selectedRole: _genarlController.selectedRole,
                onChanged: _genarlController.updateRole,
              ),

              Gap(50.h),

              // Continue Button
              CustomButton(
                isRadius: true,
                onTap: () {
                  // Navigate directly to SignUpScreen with the selected role
                  UserRole selectedRole = _genarlController.selectedRole.value;
                  Get.toNamed(AppRoute.signUpScreen,
                      arguments: {'role': selectedRole});
                },
                title: AppStrings.continues.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
