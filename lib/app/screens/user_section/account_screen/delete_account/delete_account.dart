import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/screens/user_section/account_screen/delete_account/delete_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../global/widgets/custom_appbar/custom_appbar.dart';
import '../../../../global/widgets/custom_button/custom_button.dart';
import '../../../../global/widgets/custom_text_field/custom_text_field.dart';
import '../../../../utils/app_strings.dart';

class DeleteAccount extends StatefulWidget {
  const DeleteAccount({super.key});

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  final AuthController controller = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    controller.loadLoginMethods();
  }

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
          // scrollable: the info box + keyboard do not fit on small screens
          return SingleChildScrollView(
            child: Column(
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
              // L-06: what is deleted and what has to be kept (§ 147 AO)
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(top: 12.h, bottom: 20.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: CustomText(
                  text: "delete_account_info".tr,
                  fontSize: 13.sp,
                  textAlign: TextAlign.start,
                  maxLines: 12,
                ),
              ),
              if (controller.hasPassword.value == null)
                const Center(child: CustomLoader())
              else if (controller.hasPassword.value == false)
                // R-05: Google / Apple accounts confirm with their provider
                CustomText(
                  text: "delete_confirm_with_provider".trParams({
                    'provider': controller.linkedProviders.contains('apple')
                        ? 'Apple'
                        : 'Google'
                  }),
                  fontSize: 14.sp,
                  textAlign: TextAlign.start,
                  maxLines: 4,
                )
              else ...[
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
                textEditingController: controller.deletePasswordController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldCantBeEmpty.tr;
                  }
                  return null;
                },
              ),
              ],
              SizedBox(
                height: 20.h,
              ),

              ///=============================Change Password===================
              CustomButton(
                isRadius: true,
                onTap: () {
                  if (controller.hasPassword.value == null) return;
                  showDialog(
                      context: context,
                      builder: (index) {
                        return DeletePopup();
                      });
                },
                title: "Delete Account".tr,
              ),
              SizedBox(height: 24.h),
            ],
          ),
          );
        }),
      ),
    );
  }
}
