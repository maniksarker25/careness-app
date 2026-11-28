import 'package:carenes/app/controller/owner_controller/staff_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class StaffScreen extends StatelessWidget {
  StaffScreen({super.key});

  final StaffController staffController = Get.find<StaffController>();

  void _showDeleteConfirmation(
      BuildContext context, String staffId, String staffName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: CustomText(
            text: "Delete Team Member?".tr,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.black,
          ),
          content: CustomText(
            text: Get.locale?.languageCode == 'de'
                ? "Möchten Sie $staffName wirklich aus Ihrem Team löschen? Diese Aktion kann nicht rückgängig gemacht werden."
                : "Are you sure you want to delete $staffName from your team? This action cannot be undone.",
            fontSize: 14,
            maxLines: 3,
            color: AppColors.secondaryDark,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: CustomText(
                text: "Cancel".tr,
                fontWeight: FontWeight.w600,
                color: AppColors.bodyGrayMedium,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                staffController.staffDelete(staffId);
              },
              child: CustomText(
                text: "Delete".tr,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.staff.tr,
        iconData: Icons.arrow_back,
        onBackTap: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Get.offAllNamed(AppRoute.ownerHomeScreen);
          }
        },
      ),
      // pull-to-refresh queries latest staff members, active assignments, and scheduling details
      body: RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: () async {
          await staffController.getMyStaff();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Obx(() {
            switch (staffController.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader(); // Show loading indicator

              case Status.internetError:
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500.h,
                    child: NoInternetScreen(onTap: () {
                      staffController.getMyStaff();
                    }),
                  ),
                );

              case Status.error:
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500.h,
                    child: GeneralErrorScreen(
                      onTap: () {
                        staffController
                            .getMyStaff(); // Retry fetching data on error
                      },
                    ),
                  ),
                );

              case Status.completed:
                return staffController.myStaffList.isEmpty
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: 480.h,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: AppColors.chatBg,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.people_outline_rounded,
                                  size: 64,
                                  color: AppColors.bodyGrayMedium,
                                ),
                              ),
                              const Gap(24),
                              // heading allows multi-line wrapping with visible overflow to avoid clipping
                              CustomText(
                                text: "No Staff Members".tr,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                                maxLines: 2,
                                overflow: TextOverflow.visible,
                                textAlign: TextAlign.center,
                              ),
                              const Gap(10),
                              // body instruction text in German with ample line capacity to prevent clipping on small displays
                              CustomText(
                                text:
                                    "You haven't added any staff members yet. Add staff members to manage their bookings and schedules."
                                        .tr,
                                fontSize: 14,
                                maxLines: 5,
                                overflow: TextOverflow.visible,
                                textAlign: TextAlign.center,
                                color: AppColors.bodyGrayHigh,
                              ),
                            ],
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // avoid redundant screen title below the appbar
                            const Gap(16),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: staffController.myStaffList.length,
                              separatorBuilder: (context, index) =>
                                  const Gap(12),
                              itemBuilder: (context, index) {
                                var data = staffController.myStaffList[index];
                                String profileImg = data
                                            .profileImage?.isNotEmpty ==
                                        true
                                    ? "${ApiUrl.networkUrl}${data.profileImage!}"
                                    : AppConstants.profileImage;

                                return Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.03),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: AppColors.gray10,
                                      width: 1,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        // Profile image
                                        CustomNetworkImage(
                                          imageUrl: profileImg,
                                          height: 56,
                                          width: 56,
                                          boxShape: BoxShape.circle,
                                        ),
                                        const Gap(12),
                                        // Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              CustomText(
                                                text: data.name ?? "",
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.black,
                                              ),
                                              if (data.specialty?.isNotEmpty ==
                                                  true) ...[
                                                const Gap(4),
                                                CustomText(
                                                  text: data.specialty!,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.primaryColor,
                                                ),
                                              ],
                                              if (data.phoneNumber
                                                      ?.isNotEmpty ==
                                                  true) ...[
                                                const Gap(4),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.phone_outlined,
                                                      size: 12,
                                                      color: AppColors
                                                          .bodyGrayMedium,
                                                    ),
                                                    const Gap(4),
                                                    CustomText(
                                                      text: data.phoneNumber!,
                                                      fontSize: 12,
                                                      color: AppColors
                                                          .bodyGrayMedium,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        // Actions
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              onPressed: () {
                                                Get.toNamed(
                                                  AppRoute.addStaffScreen,
                                                  arguments: {
                                                    'isEdit': true,
                                                    'staffId': data.id,
                                                    "staffName": data.name,
                                                    "speciality":
                                                        data.specialty,
                                                    "contact": data.phoneNumber
                                                  },
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                color: AppColors.primaryColor,
                                                size: 20,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  _showDeleteConfirmation(
                                                      context,
                                                      data.id ?? "",
                                                      data.name ?? ""),
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: AppColors.warning,
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Gap(24),
                          ],
                        ),
                      );
            }
          }),
        ),
      ),
      // bottom navigation bar wrapped in safe area to prevent device navigation bar overlap
      bottomNavigationBar: Container(
        color: AppColors.white,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Obx(() {
              final bool isFirstTime =
                  Get.arguments != null && Get.arguments['hideBack'] == true;
              final bool hasStaff = staffController.myStaffList.isNotEmpty;

              if (isFirstTime && hasStaff) {
                return Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        title: AppStrings.addNewStaff.tr,
                        isRadius: true,
                        onTap: () {
                          Get.toNamed(
                            AppRoute.addStaffScreen,
                            arguments: {
                              'hideBack': true,
                            },
                          );
                        },
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: CustomButton(
                        title: "Continue".tr,
                        isRadius: true,
                        fillColor: AppColors.primaryColor,
                        onTap: () {
                          Get.offAllNamed(AppRoute.ownerHomeScreen);
                        },
                      ),
                    ),
                  ],
                );
              }

              return CustomButton(
                title: AppStrings.addNewStaff.tr,
                isRadius: true,
                onTap: () {
                  Get.toNamed(
                    AppRoute.addStaffScreen,
                    arguments: {
                      'hideBack': isFirstTime,
                    },
                  );
                },
              );
            }),
          ),
        ),
      ),
    );
  }
}
