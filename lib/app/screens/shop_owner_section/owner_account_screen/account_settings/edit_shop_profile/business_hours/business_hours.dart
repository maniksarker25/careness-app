import 'package:carenes/app/controller/owner_controller/business_hour_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_rich_text/custom_rich_text.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/global/widgets/day_schedule_card/day_schedule_card.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class BusinessHours extends StatelessWidget {
  BusinessHours({super.key});

  final BusinessController businessController = Get.find<BusinessController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      appBar: CustomAppBar(
        appBarContent: AppStrings.businessHours.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Obx(() {
          if (businessController.rxRequestStatus.value == Status.loading) {
            return const Center(
                child: CustomLoader());
          }

          return Column(
            children: [
              Expanded(
                flex: 9,
                child: RefreshIndicator(
                  onRefresh: () async {
                    businessController.rxRequestStatus.value =
                        Status.loading;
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
                        return Center(
                          child: GestureDetector(
                            onTap: () {
                              businessController.initializeBusinessHours();
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: CustomText(
                                text:
                                    "You have not proper access right now . Contact with admin"
                                        .tr,
                                maxLines: 5,
                                fontWeight: FontWeight.w500,
                                fontSize: 20,
                              ),
                            ),
                          ),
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
                                    schedule.closeTime ?? "",
                                    schedule.isClosed ?? false,
                                  );
                                },
                                isChecked: false,
                              ),
                            );
                          },
                        );

                      default:
                        return const SizedBox();
                    }
                  }),
                ),
              ),
              const SizedBox(height: 16),

              Expanded(
                flex: 1,
                child: CustomTextField(
                  onTap: () {
                    Get.toNamed(AppRoute.blockedHours);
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

  void _showAlertDialog(
    BuildContext context,
    String id,
    String name,
    String openTime,
    String closeTime, [
    bool isClosed = false,
  ]) {
    businessController.openTimeController.text = openTime;
    businessController.closedTimeController.text = closeTime;
    businessController.isRemember.value = isClosed;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: SingleChildScrollView(
            child: Obx(() {
              final bool isDayClosed = businessController.isRemember.value;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  CustomText(
                    text: name.tr,
                    color: AppColors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    bottom: 15,
                  ),

                  Opacity(
                    opacity: isDayClosed ? 0.4 : 1.0,
                    child: IgnorePointer(
                      ignoring: isDayClosed,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: 'Start time'.tr,
                                  color: AppColors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  bottom: 8,
                                ),
                                CustomTextField(
                                  readOnly: true,
                                  fillColor: isDayClosed
                                      ? AppColors.gray10
                                      : AppColors.white,
                                  textEditingController:
                                      businessController.openTimeController,
                                  validator: (v) {
                                    return null;
                                  },
                                  onTap: isDayClosed
                                      ? null
                                      : () async {
                                          final TimeOfDay? pickedTime =
                                              await showTimePicker(
                                            context: context,
                                            initialTime: TimeOfDay.now(),
                                            builder: (context, child) {
                                              return MediaQuery(
                                                data: MediaQuery.of(context)
                                                    .copyWith(
                                                  alwaysUse24HourFormat: true,
                                                ),
                                                child: child!,
                                              );
                                            },
                                          );
                                          if (pickedTime != null &&
                                              context.mounted) {
                                            final String hour = pickedTime.hour
                                                .toString()
                                                .padLeft(2, '0');
                                            final String minute = pickedTime
                                                .minute
                                                .toString()
                                                .padLeft(2, '0');
                                            businessController
                                                .openTimeController
                                                .text = '$hour:$minute';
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
                                  text: 'End time'.tr,
                                  color: AppColors.black,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  bottom: 8,
                                ),
                                CustomTextField(
                                  readOnly: true,
                                  fillColor: isDayClosed
                                      ? AppColors.gray10
                                      : AppColors.white,
                                  textEditingController:
                                      businessController.closedTimeController,
                                  validator: (v) {
                                    return null;
                                  },
                                  onTap: isDayClosed
                                      ? null
                                      : () async {
                                          final TimeOfDay? pickedTime =
                                              await showTimePicker(
                                            context: context,
                                            initialTime: TimeOfDay.now(),
                                            builder: (context, child) {
                                              return MediaQuery(
                                                data: MediaQuery.of(context)
                                                    .copyWith(
                                                  alwaysUse24HourFormat: true,
                                                ),
                                                child: child!,
                                              );
                                            },
                                          );
                                          if (pickedTime != null &&
                                              context.mounted) {
                                            final String hour = pickedTime.hour
                                                .toString()
                                                .padLeft(2, '0');
                                            final String minute = pickedTime
                                                .minute
                                                .toString()
                                                .padLeft(2, '0');
                                            businessController
                                                .closedTimeController
                                                .text = '$hour:$minute';
                                          }
                                        },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Checkbox(
                        value: isDayClosed,
                        checkColor: AppColors.primaryColor,
                        activeColor: AppColors.white,
                        onChanged: (value) {
                          businessController.isRemember.value = value ?? false;
                        },
                      ),
                      CustomRichTextLink(
                        firstText: 'Mark Closed'.tr,
                        linkText: '',
                        onTap: () {
                          businessController.isRemember.value =
                              !businessController.isRemember.value;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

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
