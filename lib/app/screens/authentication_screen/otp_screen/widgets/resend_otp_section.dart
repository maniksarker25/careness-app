import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// resend otp section widget
class ResendOtpSection extends StatelessWidget {
  final String email;

  const ResendOtpSection({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    // observe reactive state changes in the authentication controller
    return Obx(
      () {
        // Render a compact loader while the network call is active to provide instant feedback and prevent duplicate triggers
        if (authController.isResendOtpLoading.value) {
          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 16.h,
                  width: 16.h,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 8.w,
                ),
                Text(
                  AppStrings.resendingCode.tr,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          );
        }

        // Display remaining cooldown time when countdown is running to prevent rapid re-requests
        if (authController.resendCountdown.value > 0) {
          final int minutes = authController.resendCountdown.value ~/ 60;
          final int seconds = authController.resendCountdown.value % 60;
          final String formattedTime =
              "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";

          return Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "${AppStrings.didntReceiveCode.tr} ",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.bodyGrayHigh,
                  ),
                ),
                Text(
                  "${AppStrings.resendCodeIn.tr} $formattedTime",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          );
        }

        // Show clickable resend prompt once cooldown expires or before first resend
        return Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${AppStrings.didntReceiveCode.tr} ",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.bodyGrayHigh,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Fallback hierarchy ensures we find the active recipient email even if route parameter was missing
                  final String targetEmail = email.isNotEmpty
                      ? email
                      : (authController.emailController.text.isNotEmpty
                          ? authController.emailController.text
                          : authController.signUpEmailController.text);

                  authController.resendResetCode(
                    email: targetEmail,
                  );
                },
                child: Text(
                  AppStrings.resendCode.tr,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
