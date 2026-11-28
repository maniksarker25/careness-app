import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/controller/owner_controller/reschedule_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class RescheduleScreen extends StatefulWidget {
  const RescheduleScreen({super.key});

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  final RescheduleController controller = Get.find<RescheduleController>();

  final String bookingId = Get.arguments[0];
  final String? staffId = Get.arguments[1];

  int selectedDateIndex = -1;
  int selectedTimeIndex = -1;

  final RxBool isFetchingDates = false.obs; // To track loading state
  final RxBool isFetchingTimes = false.obs; // To track loading state

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (staffId != null && staffId!.isNotEmpty) {
        // Fetch available dates for the selected staff
        isFetchingDates.value = true;
        await controller.getAvailableDate(staffId: staffId!);
        isFetchingDates.value = false;

        // If there is at least one available date, select the first one
        if (controller.staffDateList.isNotEmpty) {
          setState(() {
            selectedDateIndex = 0;
          });
          controller.rescheduleDateController.text = DateFormat('yyyy-MM-dd')
              .format(controller.staffDateList[0].date!);

          // Fetch available times for the selected date
          isFetchingTimes.value = true;
          await controller.getTime(
            staffId: staffId!,
            date: controller.rescheduleDateController.text,
          );
          isFetchingTimes.value = false;

          // If there is at least one available time, select the first one
          if (controller.staffAvailableTimeList.isNotEmpty) {
            setState(() {
              selectedTimeIndex = 0;
            });
            controller.rescheduleTimeController.text =
                controller.staffAvailableTimeList[0].time!;
          }
        }
      }
    });
  }

  void _fetchTimes(String staffId, String date) async {
    isFetchingTimes.value = true; // Show loader
    await controller.getTime(staffId: staffId, date: date);
    isFetchingTimes.value = false; // Hide loader

    // Clear the selected time and its controller
    setState(() {
      selectedTimeIndex = -1;
    });
    controller.rescheduleTimeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Get.locale?.toString() ?? 'de_DE';
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.reschedule.tr,
        iconData: Icons.arrow_back,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =================== Select Date Section ===================
              CustomText(
                text: AppStrings.selectDate.tr,
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.black,
              ),
              const SizedBox(height: 16),
              Obx(() {
                if (isFetchingDates.value) {
                  return const Center(
                    child: CustomLoader(),
                  );
                }

                if (controller.staffDateList.isEmpty) {
                  return Center(
                    child: CustomText(
                      text: AppStrings.noAvailableDates.tr,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  );
                }

                return SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.staffDateList.length,
                    itemBuilder: (context, index) {
                      final data = controller.staffDateList[index];
                      final isSelected = selectedDateIndex == index;

                      bool isMonthChange = false;
                      if (index == 0) {
                        isMonthChange = true;
                      } else {
                        final prevData = controller.staffDateList[index - 1];
                        if (prevData.date != null && data.date != null) {
                          if (prevData.date!.month != data.date!.month ||
                              prevData.date!.year != data.date!.year) {
                            isMonthChange = true;
                          }
                        }
                      }

                      final now = DateConverter.toSalonTime(DateTime.now());
                      final isToday = data.date != null &&
                          data.date!.year == now.year &&
                          data.date!.month == now.month &&
                          data.date!.day == now.day;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 24,
                            child: isMonthChange && data.date != null
                                ? CustomText(
                                    text: DateFormat('MMMM yyyy', locale)
                                        .format(data.date!),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () {
                              if (data.isAvailable == true) {
                                setState(() {
                                  selectedDateIndex = index;
                                  controller.rescheduleDateController.text =
                                      DateFormat('yyyy-MM-dd')
                                          .format(data.date ?? DateTime.now());
                                });

                                // Fetch times for the selected date
                                _fetchTimes(
                                  staffId ?? "",
                                  controller.rescheduleDateController.text,
                                );
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 16),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: data.isAvailable == true
                                    ? (isSelected
                                        ? AppColors.primaryColor
                                        : (isToday
                                            ? AppColors.primaryColor
                                                .withOpacity(0.1)
                                            : AppColors.white))
                                    : Colors.red,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: data.isAvailable == false
                                      ? Colors.grey
                                      : AppColors.primaryColor,
                                  width: isToday ? 2.5 : 1.0,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomText(
                                    text: DateFormat('EEEE', locale)
                                        .format(data.date ?? DateTime.now()),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18,
                                    color: data.isAvailable == true
                                        ? (isSelected
                                            ? AppColors.white
                                            : AppColors.black)
                                        : Colors.white,
                                  ),
                                  const SizedBox(height: 2),
                                  CustomText(
                                    text: DateFormat('dd. MMMM', locale)
                                        .format(data.date ?? DateTime.now()),
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                    color: data.isAvailable == true
                                        ? (isSelected
                                            ? AppColors.white
                                            : AppColors.black)
                                        : Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              }),

              const SizedBox(height: 24),

              // =================== Select Time Section ===================
              CustomText(
                text: AppStrings.selectTime.tr,
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.black,
              ),
              const SizedBox(height: 16),
              Obx(() {
                if (isFetchingTimes.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.staffAvailableTimeList.isEmpty) {
                  return Center(
                    child: CustomText(
                      text: AppStrings.noAvailableTimes.tr,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                    ),
                  );
                }

                return SizedBox(
                  height: 75,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.staffAvailableTimeList.length,
                    itemBuilder: (context, index) {
                      final data = controller.staffAvailableTimeList[index];
                      final isSelected = selectedTimeIndex == index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedTimeIndex = index;
                            controller.rescheduleTimeController.text =
                                data.time ?? "";
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(
                              right: 16, top: 6, bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: data.isBooked == false
                                ? (isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.white)
                                : Colors.red,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: AppColors.primaryColor,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomText(
                                text: data.time ?? "",
                                fontWeight: FontWeight.w500,
                                fontSize: 20,
                                color: data.isBooked == false
                                    ? (isSelected
                                        ? AppColors.white
                                        : AppColors.black)
                                    : Colors.white,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),

              const SizedBox(height: 24),

              /// =================== Continue Button ===================
              if (selectedTimeIndex != -1)
                Obx(() {
                  return controller.isReschedule.value
                      ? const CustomLoader()
                      : CustomButton(
                          isRadius: true,
                          onTap: () {
                            controller.reschedule(bookingId: bookingId);
                          },
                          title: AppStrings.reschedule.tr,
                        );
                })
            ],
          ),
        ),
      ),
      );
  }
}
