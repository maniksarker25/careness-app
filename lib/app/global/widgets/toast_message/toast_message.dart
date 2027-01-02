import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

void showCustomSnackBar(
  String? message, {
  bool isError = true,
  bool getXSnackBar = false,
}) {
  if (message == null || message.trim().isEmpty) return;

  if (getXSnackBar) {
    try {
      Get.showSnackbar(
        GetSnackBar(
          backgroundColor: isError ? Colors.red : Colors.green,
          message: message,
          duration: const Duration(seconds: 3),
          snackStyle: SnackStyle.FLOATING,
          margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          borderRadius: 8.r,
          isDismissible: true,
          dismissDirection: DismissDirection.horizontal,
        ),
      );
      return;
    } catch (_) {
      // Fallback when the GetX overlay is unavailable
      toastMessage(message: message);
      return;
    }
  }

  final BuildContext? context =
      Get.context ?? Get.overlayContext ?? Get.key.currentContext;

  if (context != null) {
    final ScaffoldMessengerState? messenger =
        ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.showSnackBar(
        SnackBar(
          dismissDirection: DismissDirection.horizontal,
          margin: EdgeInsets.symmetric(
            horizontal: 10.w,
            vertical: 10.h,
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      );
      return;
    }
  }

  // No context attached: use fluttertoast
  toastMessage(message: message);
}

void toastMessage({required String message}) {
  Fluttertoast.showToast(
    msg: message,
    backgroundColor: AppColors.primaryColor,
    textColor: Colors.white,
    gravity: ToastGravity.BOTTOM,
    toastLength: Toast.LENGTH_LONG,
  );
}
