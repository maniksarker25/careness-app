import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/screens/user_section/account_screen/delete_account/delete_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../global/widgets/custom_appbar/custom_appbar.dart';
import '../../../../global/widgets/custom_button/custom_button.dart';
import '../../../../global/widgets/custom_text_field/custom_text_field.dart';
import '../../../../utils/app_strings.dart';

class DeleteAccount extends StatelessWidget {
  DeleteAccount({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        appBarContent: "Delete Account".tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Obx(() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CustomText(
              //   text: AppStrings.enterNewPassword.tr,
              //   color: AppColors.black,
              //   fontWeight: FontWeight.w500,
              //   fontSize: 20,
              //   bottom: 24,
              // ),
              SizedBox(
                height: controller.size.value.toDouble(),
              ),
              CustomText(
                text: AppStrings.password.tr,
                fontSize: 16.h,
                fontWeight: FontWeight.w500,
              ),
              SizedBox(
                height: 20.h,
              ),

              ///=======================Enter Current Password==============
              CustomTextField(
                isPassword: true,
                hintText: AppStrings.enterCurrentPassword.tr,
                //textEditingController: authController.oldPasswordController,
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

              SizedBox(
                height: 20.h,
              ),

              ///=============================Change Password===================
              CustomButton(
                isRadius: true,
                onTap: () {
                  showDialog(
                      context: context,
                      builder: (index) {
                        return DeletePopup();
                      });
                },
                title: "Delete Account".tr,
              )
            ],
          );
        }),
      ),
    );
  }
}
