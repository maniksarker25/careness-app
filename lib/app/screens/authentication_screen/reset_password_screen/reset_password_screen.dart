import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class ResetPasswordScreen extends StatelessWidget {
  ResetPasswordScreen({super.key});

  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Reset password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
      appBar: CustomAppBar(
        appBarContent: AppStrings.resetPassword.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 25),
        child: Obx(() {
          return Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CustomText(
                  text: AppStrings.enterNewPassword.tr,
                  color: AppColors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
                CustomText(
                  text: AppStrings.passwordRuleHint.tr,
                  fontSize: 12,
                  color: Colors.grey[600]!,
                  top: 4,
                ),
                Gap(15.h),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Enter New Password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

                CustomTextField(
                  isPassword: true,
                  hintText: AppStrings.enterNewPassword.tr,
                  textEditingController: authController.passwordController,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppStrings.passwordMinLength.tr;
                    } else if (value.length < 8 ||
                        !AppStrings.passRegexp.hasMatch(value)) {
                      return AppStrings.passwordMinLength.tr;
                    } else {
                      return null;
                    }
                  },
                ),
                Gap(15.h),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Repeat password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

                CustomTextField(
                  isPassword: true,
                  hintText: AppStrings.repeatPassword.tr,
                  textEditingController:
                      authController.confirmPasswordController,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppStrings.fieldCantBeEmpty.tr;
                    } else if (value !=
                        authController.passwordController.text) {
                      return "Password should match".tr;
                    }
                    return null;
                  },
                ),
                SizedBox(
                  height: 100.h,
                ),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Reset password Button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

                authController.isResentPassword.value
                    ? const CustomLoader()
                    : CustomButton(
                        isRadius: true,
                        width: MediaQuery.of(context).size.width,
                        onTap: () {
                          if (formKey.currentState!.validate()) {
                            authController.resetPassword();
                          }
                        },
                        title: AppStrings.resetPassword.tr,
                      )
              ],
            ),
          );
        }),
      ),
    );
  }
}
