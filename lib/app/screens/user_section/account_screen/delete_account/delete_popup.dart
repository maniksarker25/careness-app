import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../global/widgets/custom_text/custom_text.dart';
import '../../../../utils/app_colors.dart';

class DeletePopup extends StatelessWidget {
  DeletePopup({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return AlertDialog(
        backgroundColor: AppColors.white,
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: controller.size.value.toDouble(),
              ),
              Text(
                "Are you sure you want to delete your account?".tr,
                style: TextStyle(fontSize: 18.sp),
              ),
              SizedBox(
                height: 36.h,
              ),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Container(
                        padding: EdgeInsets.only(top: 4.h, bottom: 4.h),
                        decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primaryColor),
                            borderRadius: BorderRadius.circular(8.sp)),
                        child: CustomText(
                          text: AppStrings.no.tr,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                   Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: controller.isDeleteLoading.value
                          ? null
                          : () {
                              controller.deleteAccount();
                            },
                      child: Container(
                        padding: EdgeInsets.only(top: 4.h, bottom: 4.h),
                        decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(8.sp)),
                        child: Center(
                          child: controller.isDeleteLoading.value
                              ? SizedBox(
                                  height: 16.h,
                                  width: 16.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : CustomText(
                                  text: AppStrings.yes.tr,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      );
    });
  }
}
