import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ForgetPassword extends StatelessWidget {
  ForgetPassword({super.key});

  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Forgot Password Appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
      appBar: CustomAppBar(
        appBarContent: AppStrings.forgotPassword.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 25),
        child: Obx(() {
          return Form(
            key: formKey,
            child: Column(
              children: [
                SizedBox(
                  height: 50.h,
                ),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Forgot Password💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                CustomFromCard(
                  title: "${AppStrings.enterYourEmail.tr}:",
                  hinText: AppStrings.enterNewPassword.tr,
                  controller: authController.emailController,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return AppStrings.enterValidEmail.tr;
                    } else if (!AppStrings.emailRegexp
                        .hasMatch(authController.emailController.text)) {
                      return AppStrings.enterValidEmail.tr;
                    } else {
                      return null;
                    }
                  },
                ),
                SizedBox(
                  height: 100.h,
                ),

                authController.isForgetLoading.value
                    ? const CustomLoader()
                    : CustomButton(
                        isRadius: true,
                        width: MediaQuery.of(context).size.width,
                        onTap: () {
                          if (formKey.currentState!.validate()) {
                            authController.forgetPassword();
                          }
                        },
                        title: AppStrings.sendCode.tr,
                      ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
