import 'package:carenes/app/controller/info_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  final InfoController infoController = Get.find<InfoController>();

  @override
  void initState() {
    super.initState();
    infoController.rxPrivacyStatus.value = Status.loading;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      infoController.getPrivacy();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,

        ///========================Terms And Conditions=======================
        appBar: CustomAppBar(
          appBarContent: AppStrings.privacyPolicy.tr,
          iconData: Icons.arrow_back,
        ),
        body: Obx(() {
          switch (infoController.rxPrivacyStatus.value) {
            case Status.loading:
              return const CustomLoader(); // Show loading indicator

            case Status.internetError:
              return NoInternetScreen(onTap: () {
                infoController.getPrivacy();
              });

            case Status.error:
              return GeneralErrorScreen(
                onTap: () {
                  infoController.getPrivacy(); // Retry fetching data on error
                },
              );

            case Status.completed:
              final String rawDesc =
                  infoController.privacyData.value.description ?? "";

              // show an empty not-found state instead of placeholder policy when backend returns null/empty data
              if (rawDesc.trim().isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.r),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.privacy_tip_outlined,
                          size: 56.r,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 16.h),
                        CustomText(
                          text: AppStrings.noDataFound.tr,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                        SizedBox(height: 8.h),
                        CustomText(
                          text: AppStrings.noPrivacyAvailable.tr,
                          fontSize: 14,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          color: AppColors.bodyGrayMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
                child: HtmlWidget(
                  rawDesc,
                  textStyle: const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: AppColors.secondaryDark,
                  ),
                ),
              );
          }
        },),);
  }
}
