import 'package:carenes/app/controller/owner_controller/staff_business_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_rich_text/custom_rich_text.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/global/widgets/day_schedule_card/day_schedule_card.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StaffBusinessHour extends StatelessWidget {
  StaffBusinessHour({super.key});

  final StaffBusinessController businessController =
      Get.find<StaffBusinessController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡businessHours Appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
      appBar: CustomAppBar(
        appBarContent: AppStrings.businessHours.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Obx(() {
          if (businessController.rxRequestStatus.value == Status.loading) {
            return const Center(
                child: CustomLoader()); // Show loader during initial load
          }

          return Column(
            children: [
              Expanded(
                flex: 9,
                child: RefreshIndicator(
                  onRefresh: () async {
                    businessController.rxRequestStatus.value =
                        Status.loading; // Show loader while refreshing
                    await businessController.initializeBusinessHours();
                  },
                  child: Obx(() {
                    switch (businessController.rxRequestStatus.value) {
                      case Status.internetError:
                        return NoInternetScreen(
                          onTap: () {
                            businessController.initializeBusinessHours();
                          },
                        );

                      case Status.error:
                        return GeneralErrorScreen(
                          onTap: () {
                            businessController.initializeBusinessHours();

// Retry fetching data on error
                          },
                        );

                      case Status.completed:
                        return ListView.builder(
                          itemCount: businessController.businessHourList.length,
                          itemBuilder: (context, index) {
                            final schedule =
                                businessController.businessHourList[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: DayScheduleCard(
                                day: schedule.day ?? "",
                                timeRange: schedule.isClosed == false
                                    ? '${schedule.openTime.toString()} - ${schedule.closeTime.toString()}'
                                    : "Closed",
                                onEditTap: () {
                                  _showAlertDialog(
                                      context,
                                      schedule.id ?? "",
                                      schedule.day ?? "",
                                      schedule.openTime ?? "",
                                      schedule.closeTime ?? "");
                                },
                                isChecked: false,
                              ),
                            );
                          },
                        );

                      default:
                        return const SizedBox(); // Fallback for unexpected status
                    }
                  }),
                ),
              ),
              const SizedBox(height: 16),

              ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡blockedHours💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
              Expanded(
                flex: 1,
                child: CustomTextField(
                  onTap: () {
                    Get.toNamed(AppRoute.staffBlockedHour);
                  },
                  readOnly: true,
                  suffixIcon: const Icon(CupertinoIcons.arrow_up_right),
                  hintText: AppStrings.addBlockTime.tr,
                  hintStyle: const TextStyle(color: AppColors.black),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showAlertDialog(BuildContext context, String id, String name,
      String openTime, String closeTime) {
    businessController.openTimeController.text = openTime;
    businessController.closedTimeController.text = closeTime;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SingleChildScrollView(
            child: Obx(() {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Row with Close Button
                  Row(
                    children: [
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop(); // Close the dialog
                        },
                        child: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  // dynamic day name title with localization support
                  CustomText(
                    text: name.tr,
                    color: AppColors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    bottom: 15,
                  ),

                  // Start Time and End Time Fields
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: AppStrings.startTime.tr,
                              color: AppColors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              bottom: 8,
                            ),
                            CustomTextField(
                              readOnly: true,
                              textEditingController:
                                  businessController.openTimeController,
                              validator: (v) {
                                return null;
                              },
                              onTap: () async {
                                TimeOfDay? pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                  builder: (context, child) {
                                    return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                        alwaysUse24HourFormat: false,
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (pickedTime != null && context.mounted) {
                                  final formattedTime =
                                      pickedTime.format(context);
                                  businessController.openTimeController.text =
                                      formattedTime;
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: AppStrings.endTime.tr,
                              color: AppColors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              bottom: 8,
                            ),
                            CustomTextField(
                              readOnly: true,
                              textEditingController:
                                  businessController.closedTimeController,
                              validator: (v) {
                                return null;
                              },
                              onTap: () async {
                                TimeOfDay? pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                  builder: (context, child) {
                                    return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                        alwaysUse24HourFormat: false,
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (pickedTime != null && context.mounted) {
                                  final formattedTime =
                                      pickedTime.format(context);
                                  businessController.closedTimeController.text =
                                      formattedTime;
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Checkbox for Mark Closed
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(() => Checkbox(
                            value: businessController.isRemember.value,
                            checkColor: AppColors.primaryColor,
                            activeColor: AppColors.white,
                            onChanged: (value) {
                              businessController.isRemember.value =
                                  value ?? false;
                            },
                          )),
                      CustomRichTextLink(
                        firstText: 'Mark Closed'.tr,
                        linkText: '',
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            backgroundColor: AppColors.black,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            AppStrings.cancel.tr,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 5,
                        child: businessController.isUpdateBusiness.value
                            ? const CustomLoader()
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  backgroundColor: AppColors.primaryColor,
                                ),
                                onPressed: () {
                                  businessController.editBusinessHour(id: id);
                                },
                                child: Text(
                                  AppStrings.save.tr,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }
}
