import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
    required this.scaffoldKey,
    required this.name,
    required this.image,
    required this.onSearchTap,
    required this.icon,
  });

  final String name;
  final String image;
  // final VoidCallback onTap;
  final Widget icon;
  final VoidCallback onSearchTap;
  final GlobalKey<ScaffoldState> scaffoldKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      color: AppColors.white,
      // margin: EdgeInsets.only(
      //   top: 32.h,
      // ),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      child: Column(
        children: [
          ///====================================Top Section================================
          Row(
            children: [
              ///==================== Profile image =====================
              CustomNetworkImage(
                  boxShape: BoxShape.circle,
                  imageUrl: image,
                  height: 46.h,
                  width: 46.h),

              SizedBox(width: 12.w),

              ///==================== Greeting & Name =====================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: AppStrings.helloWithWave.tr,
                      fontWeight: FontWeight.w400,
                      color: AppColors.bodyGrayMedium,
                      fontSize: 12.sp,
                    ),
                    const SizedBox(height: 2),
                    CustomText(
                      text: name.isNotEmpty ? name : "User",
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                      color: AppColors.black,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),

              SizedBox(width: 16.w),

              ///==========================Notification Icon ====================
              icon,
            ],
          ),

          ///============================Search Field=====================
          Gap(18.h),
          CustomTextField(
            readOnly: true,
            onTap: onSearchTap,
            isRadius: true,
            isHeight48: true,
            hintText: AppStrings.searchSalon.tr,
            suffixIcon: const Icon(
              Icons.search,
              color: AppColors.bodyGrayHigh,
            ),
          )
        ],
      ),
    );
  }
}
