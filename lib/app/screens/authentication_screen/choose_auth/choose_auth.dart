import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';

import 'package:carenes/app/utils/app_constants.dart';

class ChooseAuth extends StatefulWidget {
  const ChooseAuth({super.key});

  @override
  _ChooseAuthState createState() => _ChooseAuthState();
}

class _ChooseAuthState extends State<ChooseAuth> {
  final UserRole role = UserRole.parse(Get.arguments);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 100),
          child: Column(
            children: [
              SizedBox(
                height: 250.h,
              ),
              CustomButton(
                textColor: AppColors.primaryColor,
                fillColor: AppColors.white,
                onTap: () {
                  Get.toNamed(
                    AppRoute.signInScreen,
                    arguments: {'role': role},
                  );
                },
                title: AppStrings.login.tr,
              ),
              const SizedBox(height: 20),
              CustomButton(
                onTap: () {
                  Get.toNamed(
                    AppRoute.signUpScreen,
                    arguments: {'role': role},
                  );
                },
                title: AppStrings.signUp.tr,
              ),
            ],
          ),
        )
        );
  }
}
