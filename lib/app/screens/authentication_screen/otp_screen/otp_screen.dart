import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/screens/authentication_screen/otp_screen/widgets/resend_otp_section.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

// otp verification screen
class OtpScreen extends StatelessWidget {
  OtpScreen({super.key});

  final AuthController authController = Get.find<AuthController>();
  final String isSignUp = Get.parameters[AppStrings.signUp] ?? "true";
  final String email = Get.parameters[AppStrings.email] ?? "";
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // PopScope ensures any active countdown timers are stopped when leaving the screen
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          authController.cancelResendTimer();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,

        ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡VerifyCode Appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
        appBar: CustomAppBar(
          appBarContent: AppStrings.veryFyCode.tr,
          iconData: Icons.arrow_back,
          onBackTap: () {
            authController.cancelResendTimer();
            Get.back();
          },
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Obx(() {
            return Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Header💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      textAlign: TextAlign.start,
                      top: 15,
                      maxLines: 5,
                      text:
                          "We sent a reset link to @email. Please enter the 4-digit code."
                              .trParams({'email': email}),
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: AppColors.black,
                    ),
                    SizedBox(
                      height: 60.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Pin Code Field💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    PinCodeTextField(
                      textStyle:
                          const TextStyle(color: AppColors.black, fontSize: 24),
                      keyboardType: TextInputType.number,
                      autoDisposeControllers: false,
                      cursorColor: AppColors.black,
                      appContext: context,
                      controller: authController.pinController,
                      onCompleted: (value) {
                        if (isSignUp == "true") {
                          authController.activationCode = value;
                        } else {
                          authController.resetCodeInput = value;
                        }
                      },
                      validator: (value) {
                        if (value!.length == 4) {
                          return null; // Input is valid
                        } else {
                          return "Please enter a 4-digit OTP code"; // Input is invalid
                        }
                      },
                      autoFocus: true,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.underline,
                        fieldHeight: 49.h,
                        fieldWidth: 40,
                        borderWidth: 1.5,
                        activeColor: Colors.black,
                        inactiveColor: Colors.black,
                        selectedColor: Colors.black,
                      ),
                      length: 4,
                      enableActiveFill: false,
                      onChanged: (value) {},
                    ),
                    SizedBox(
                      height: 24.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Resend Code Section💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    ResendOtpSection(
                      email: email,
                    ),
                    SizedBox(
                      height: 50.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Verify Code Button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    authController.isSignUpClientOtp.value ||
                            authController.isForgetOtpLoading.value
                        ? const CustomLoader()
                        : CustomButton(
                            isRadius: true,
                            width: MediaQuery.of(context).size.width,
                            onTap: () {
                              if (formKey.currentState!.validate()) {
                                if (isSignUp == "true" && isSignUp.isNotEmpty) {
                                  authController.signUpVerifyOTPClient();
                                } else {
                                  authController.forgetOtp();
                                }
                              }
                            },
                            title: AppStrings.veryFyCode.tr,
                          ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
