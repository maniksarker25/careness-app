import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangePasswordScreen extends StatelessWidget {
  ChangePasswordScreen({super.key});

  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///=======================Change Password================
      appBar: CustomAppBar(
        appBarContent: AppStrings.changePassword.tr,
        iconData: Icons.arrow_back,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Obx(() {
          return Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: AppStrings.enterCurrentPassword.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.grey[700]!,
                  bottom: 8,
                ),
                CustomTextField(
                  isPassword: true,
                  hintText: AppStrings.enterCurrentPassword.tr,
                  textEditingController: authController.oldPasswordController,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppStrings.passwordMustHaveEightWith.tr;
                    } else if (value.length < 8 ||
                        !AppStrings.passRegexp.hasMatch(value)) {
                      return AppStrings.passwordLengthAndContain.tr;
                    } else {
                      return null;
                    }
                  },
                ),
                const SizedBox(height: 20),
                CustomText(
                  text: AppStrings.enterNewPassword.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.grey[700]!,
                  bottom: 8,
                ),
                CustomTextField(
                  isPassword: true,
                  hintText: AppStrings.enterNewPassword.tr,
                  textEditingController: authController.newPasswordController,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppStrings.passwordMustHaveEightWith.tr;
                    } else if (value.length < 8 ||
                        !AppStrings.passRegexp.hasMatch(value)) {
                      return AppStrings.passwordLengthAndContain.tr;
                    } else {
                      return null;
                    }
                  },
                ),
                const SizedBox(height: 20),
                CustomText(
                  text: AppStrings.retypeNewPassword.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.grey[700]!,
                  bottom: 8,
                ),
                CustomTextField(
                  isPassword: true,
                  textEditingController:
                      authController.confirmPasswordController,
                  hintText: AppStrings.retypeNewPassword.tr,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppStrings.fieldCantBeEmpty.tr;
                    } else if (value !=
                        authController.newPasswordController.text) {
                      return "Password should match".tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                authController.isChangeLoading.value
                    ? const CustomLoader()
                    : CustomButton(
                        isRadius: true,
                        onTap: () {
                          if (formKey.currentState!.validate()) {
                            authController.changePassword();
                          }
                        },
                        title: AppStrings.changePassword.tr,
                      )
              ],
            ),
          );
        }),
      ),
    );
  }
}
