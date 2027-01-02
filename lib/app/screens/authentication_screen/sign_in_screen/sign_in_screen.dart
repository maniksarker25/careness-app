import 'package:carenes/app/global/widgets/social_sign_in/social_sign_in_buttons.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_rich_text/custom_rich_text.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class SignInScreen extends StatelessWidget {
  SignInScreen({super.key});

  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.white,
      body: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 88),
        child: Obx(() {
          return Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Center(
                    child: Column(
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
                  ),

                  Gap(32.h),

                  CustomTextField(
                    hintText: AppStrings.email.tr,
                    textEditingController: authController.emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return "Enter a valid email".tr;
                      } else if (!AppStrings.emailRegexp
                          .hasMatch(authController.emailController.text)) {
                        return AppStrings.enterValidEmail.tr;
                      } else {
                        return null;
                      }
                    },
                  ),

                  Gap(12.h),

                  CustomTextField(
                    textInputAction: TextInputAction.done,
                    isPassword: true,
                    hintText: AppStrings.password.tr,
                    textEditingController: authController.passwordController,
                    validator: (value) {
                      // No length rule on login: older accounts may have shorter passwords
                      if (value == null || value.isEmpty) {
                        return AppStrings.fieldCantBeEmpty.tr;
                      }
                      return null;
                    },
                  ),

                  Row(
                    children: [
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Get.toNamed(
                            AppRoute.forgetPassword,
                          );
                        },
                        child: CustomText(
                          top: 12,
                          text: AppStrings.forgotPassword.tr,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryColor,
                          bottom: 15,
                        ),
                      ),
                    ],
                  ),
                  // Test autofill buttons only in debug builds
                  if (kDebugMode) ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            isRadius: true,
                            onTap: () {
                              authController.emailController.text =
                                  "customer@yopmail.com";
                              authController.passwordController.text =
                                  "12345678";
                            },
                            title: AppStrings.customer.tr,
                          ),
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          child: CustomButton(
                            isRadius: true,
                            onTap: () {
                              authController.emailController.text =
                                  "nice@yopmail.com";
                              authController.passwordController.text =
                                  "12345678";
                            },
                            title: AppStrings.owner.tr,
                          ),
                        ),
                      ],
                    ),
                    Gap(15.h),
                  ],

                  authController.isSignInLoading.value
                      ? const CustomLoader()
                      : CustomButton(
                          isRadius: true,
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              authController.signIn();
                            }
                          },
                          title: AppStrings.signIn.tr,
                        ),

                  /// Google / Apple sign-in (R-05)
                  SocialSignInButtons(),
                  Gap(15.h),

                  CustomRichTextLink(
                    firstText: AppStrings.dontYouHaveAnAccount.tr,
                    linkText: AppStrings.signUp.tr,
                    onTap: () {
                      Get.toNamed(AppRoute.roleScreen);
                    },
                  )
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
