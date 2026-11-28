import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.notes.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CustomText(
            bottom: 10,
            text: AppStrings.addNotes.tr,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.black,
          ),
          CustomTextField(
            hintText: AppStrings.writeSomething.tr,
            maxLines: 15,
          ),
          SizedBox(
            height: 40.h,
          ),
          CustomButton(
            isRadius: true,
            onTap: () {
              Get.back();
            },
            title: 'Done'.tr,
          ),
        ]),
      ),
      );
  }
}
