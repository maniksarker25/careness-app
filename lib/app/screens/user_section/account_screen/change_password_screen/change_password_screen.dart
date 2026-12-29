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

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    authController.loadLoginMethods();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///=======================Change Password================
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Obx(() => CustomAppBar(
              appBarContent: authController.hasPassword.value == false
                  ? 'Set password'.tr
                  : AppStrings.changePassword.tr,
              iconData: Icons.arrow_back,
            )),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Obx(() {
          final hasPassword = authController.hasPassword.value;
          if (hasPassword == null) {
            return const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: CustomLoader()),
            );
          }
          final providers = authController.linkedProviders
              .map((p) => p == 'apple' ? 'Apple' : 'Google')
              .join(' / ');
          return Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!hasPassword) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'set_password_info'.trParams({'provider': providers.isEmpty ? 'Google / Apple' : providers}),
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (hasPassword) ...[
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
                    // existing passwords may predate the current rule
                    if (value == null || value.isEmpty) {
                      return AppStrings.fieldCantBeEmpty.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ],
                CustomText(
                  text: AppStrings.enterNewPassword.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: Colors.grey[700]!,
                  bottom: 4,
                ),
                CustomText(
                  text: AppStrings.passwordRuleHint.tr,
                  fontSize: 12,
                  color: Colors.grey[600]!,
                  bottom: 8,
                ),
                CustomTextField(
                  isPassword: true,
                  hintText: AppStrings.enterNewPassword.tr,
                  textEditingController: authController.newPasswordController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.fieldCantBeEmpty.tr;
                    } else if (value.length < 8) {
                      return AppStrings.passwordMinLength.tr;
                    }
                    return null;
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
                        title: hasPassword
                            ? AppStrings.changePassword.tr
                            : 'Set password'.tr,
                      )
              ],
            ),
          );
        }),
      ),
    );
  }
}
