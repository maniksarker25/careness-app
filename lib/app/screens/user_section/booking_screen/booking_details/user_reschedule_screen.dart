import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/controller/user_controller/user_reschedule_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// appointment rescheduling screen for customers
class UserRescheduleScreen extends StatefulWidget {
  const UserRescheduleScreen({super.key});

  @override
  State<UserRescheduleScreen> createState() => _UserRescheduleScreenState();
}

class _UserRescheduleScreenState extends State<UserRescheduleScreen> {
  final UserRescheduleController controller =
      Get.find<UserRescheduleController>();

  final String bookingId = Get.arguments[0];
  final String? staffId = Get.arguments[1]?.toString();

  int selectedDateIndex = -1;
  int selectedTimeIndex = -1;

  final RxBool isFetchingDates = false.obs;
  final RxBool isFetchingTimes = false.obs;

  // checks whether a time slot is in the past relative to the selected date
  bool isPastSlot(String? timeStr, DateTime? date) {
    if (timeStr == null || date == null) return false;
    // slots less than 2 hours from now cannot be booked (server enforces it too)
    final cutoff = DateConverter.toSalonTime(DateTime.now()).add(const Duration(hours: 2));
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final slotDateTime =
            DateTime(date.year, date.month, date.day, hour, minute);
        return slotDateTime.isBefore(cutoff);
      }
    } catch (_) {}
    return false;
  }

  // initialize available dates and auto-select initial date and time
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (staffId != null && staffId!.isNotEmpty) {
        // fetch available dates for the selected staff
        isFetchingDates.value = true;
        await controller.getAvailableDate(staffId: staffId!);
        isFetchingDates.value = false;

        // select the first date that is genuinely open for booking
        if (controller.staffDateList.isNotEmpty) {
          int firstAvailableDateIdx = controller.staffDateList.indexWhere(
            (d) => d.isAvailable == true,
          );
          if (firstAvailableDateIdx == -1) {
            firstAvailableDateIdx = 0;
          }

          if (mounted) {
            setState(() {
              selectedDateIndex = firstAvailableDateIdx;
            });
          }
          final firstDate =
              controller.staffDateList[firstAvailableDateIdx].date;
          final String formattedDate = DateFormat('yyyy-MM-dd')
              .format(firstDate ?? DateTime.now());
          controller.rescheduleDateController.text = formattedDate;

          // fetch matching time slots for the pre-selected date
          _fetchTimes(staffId!, formattedDate, firstDate);
        }
      }
    });
  }

  // fetch available times for staff and date, and auto-select the first valid slot
  void _fetchTimes(String staffId, String date,
      [DateTime? selectedDate]) async {
    try {
      isFetchingTimes.value = true;
      controller.staffAvailableTimeList.clear();
      await controller.getTime(staffId: staffId, date: date);
      isFetchingTimes.value = false;

      // auto-select first slot that is unbooked and in the future
      int firstAvailable = -1;
      final timeList = controller.staffAvailableTimeList;
      for (int i = 0; i < timeList.length; i++) {
        if (timeList[i].isBooked != true &&
            !isPastSlot(timeList[i].time, selectedDate)) {
          firstAvailable = i;
          break;
        }
      }

      if (mounted) {
        setState(() {
          selectedTimeIndex = firstAvailable;
        });
      }
      if (firstAvailable != -1) {
        controller.rescheduleTimeController.text =
            timeList[firstAvailable].time ?? "";
      } else {
        controller.rescheduleTimeController.clear();
      }
    } catch (e) {
      isFetchingTimes.value = false;
    }
  }

  // build widget tree for reschedule screen
  @override
  Widget build(BuildContext context) {
    final String locale = Get.locale?.toString() ?? 'de_DE';
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.reschedule.tr,
        iconData: Icons.arrow_back,
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16.w,
          12.h,
          16.w,
          (16 + MediaQuery.of(context).padding.bottom).h,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Obx(() {
          return controller.isReschedule.value
              ? const CustomLoader()
              : CustomButton(
                  isRadius: true,
                  onTap: () {
                    if (selectedDateIndex == -1) {
                      toastMessage(message: "Please select a date.".tr);
                      return;
                    }
                    if (selectedTimeIndex == -1) {
                      toastMessage(message: "Please select a time.".tr);
                      return;
                    }
                    controller.reschedule(bookingId: bookingId);
                  },
                  title: AppStrings.reschedule.tr,
                );
        }),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =================== policy notice ===================
              Container(
                margin: EdgeInsets.only(bottom: 16.h),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFFF57F17),
                      size: 18,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: CustomText(
                        text:
                            "Appointments can only be rescheduled up to 2 hours before the start time."
                                .tr,
                        fontSize: 12,
                        color: const Color(0xFF5D4037),
                        textAlign: TextAlign.start,
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ),

              // =================== select date section ===================
              CustomText(
                text: AppStrings.selectDate.tr,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              SizedBox(height: 16.h),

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

                // horizontal scrollable date strip: compact, sleek and thumb-friendly
                return SizedBox(
                  height: 86.h,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: controller.staffDateList.length,
                    separatorBuilder: (context, _) => SizedBox(width: 8.w),
                    itemBuilder: (context, index) {
                      final data = controller.staffDateList[index];
                      final isSelected = selectedDateIndex == index;

                      final now = DateConverter.toSalonTime(DateTime.now());
                      final isToday = data.date != null &&
                          data.date!.year == now.year &&
                          data.date!.month == now.month &&
                          data.date!.day == now.day;

                      return GestureDetector(
                        onTap: () {
                          if (data.isAvailable == true) {
                            final String newDateStr = DateFormat('yyyy-MM-dd')
                                .format(data.date ?? DateTime.now());
                            setState(() {
                              selectedDateIndex = index;
                              selectedTimeIndex = -1;
                              controller.rescheduleDateController.text =
                                  newDateStr;
                              controller.rescheduleTimeController.clear();
                            });

                            // fetch times for the selected date
                            _fetchTimes(
                              staffId ?? "",
                              newDateStr,
                              data.date,
                            );
                          }
                        },
                        child: Container(
                          width: 68.w,
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: data.isAvailable == true
                                ? (isSelected
                                    ? AppColors.primaryColor
                                    : (isToday
                                        ? AppColors.primaryColor
                                            .withValues(alpha: 0.08)
                                        : AppColors.white))
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: data.isAvailable == false
                                  ? Colors.grey.shade300
                                  : (isSelected
                                      ? AppColors.primaryColor
                                      : (isToday
                                          ? AppColors.primaryColor
                                              .withValues(alpha: 0.4)
                                          : AppColors.gray10)),
                              width: isSelected ? 1.8 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryColor
                                          .withValues(alpha: 0.25),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // day name
                              CustomText(
                                text: DateFormat('EEE', locale)
                                    .format(data.date ?? DateTime.now()),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: data.isAvailable == true
                                    ? (isSelected
                                        ? AppColors.white
                                        : Colors.grey.shade600)
                                    : Colors.grey.shade400,
                              ),
                              SizedBox(height: 3.h),
                              // day number
                              CustomText(
                                text: DateFormat('dd', locale)
                                    .format(data.date ?? DateTime.now()),
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: data.isAvailable == true
                                    ? (isSelected
                                        ? AppColors.white
                                        : AppColors.black)
                                    : Colors.grey.shade400,
                              ),
                              SizedBox(height: 2.h),
                              if (data.isAvailable == false)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4.w,
                                    vertical: 1.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: CustomText(
                                    text: 'Booked'.tr,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                )
                              else
                                CustomText(
                                  text: DateFormat('MMM', locale)
                                      .format(data.date ?? DateTime.now()),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11,
                                  color: isSelected
                                      ? AppColors.white
                                      : Colors.grey.shade500,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),

              SizedBox(height: 24.h),

              // =================== select time section ===================
              CustomText(
                text: AppStrings.selectTime.tr,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              SizedBox(height: 16.h),

              Obx(() {
                if (isFetchingTimes.value) {
                  return const Center(
                    child: CustomLoader(),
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

                final selectedDate = (selectedDateIndex >= 0 &&
                        selectedDateIndex < controller.staffDateList.length)
                    ? controller.staffDateList[selectedDateIndex].date
                    : null;

                // horizontal scrollable time chips: compact, 2 rows if >4 slots, smooth horizontal scrolling
                final int slotCount = controller.staffAvailableTimeList.length;
                final int timeRowCount = slotCount > 4 ? 2 : 1;
                final double containerHeight =
                    timeRowCount == 2 ? 116.h : 54.h;

                return ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                      PointerDeviceKind.stylus,
                    },
                  ),
                  child: SizedBox(
                    height: containerHeight,
                    child: GridView.builder(
                      clipBehavior: Clip.none,
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 2.h,
                      ),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: timeRowCount,
                        crossAxisSpacing: 8.h,
                        mainAxisSpacing: 8.w,
                        mainAxisExtent: 96.w,
                      ),
                      itemCount: slotCount,
                    itemBuilder: (context, index) {
                      final data = controller.staffAvailableTimeList[index];
                      final isSelected = selectedTimeIndex == index;
                      final isPast = isPastSlot(data.time, selectedDate);
                      final isAvailable = (data.isBooked == false) && !isPast;

                      final String displayTime =
                          data.time != null && data.time!.contains(':')
                              ? data.time!.split(':').take(2).join(':')
                              : data.time ?? "";

                      return GestureDetector(
                        onTap: () {
                          if (!isAvailable) return;
                          if (selectedDateIndex == -1) {
                            toastMessage(
                              message: "Please select a date first.".tr,
                            );
                            return;
                          }
                          setState(() {
                            selectedTimeIndex = index;
                            controller.rescheduleTimeController.text =
                                data.time ?? "";
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: isAvailable
                                ? (isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.white)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: isAvailable
                                  ? (isSelected
                                      ? AppColors.primaryColor
                                      : AppColors.gray10)
                                  : Colors.grey.shade300,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryColor
                                          .withValues(alpha: 0.25),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                text: displayTime,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: isAvailable
                                    ? (isSelected
                                        ? AppColors.white
                                        : AppColors.black)
                                    : Colors.grey.shade400,
                              ),
                              if (!isAvailable) ...[
                                SizedBox(height: 2.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 5.w,
                                    vertical: 1.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: CustomText(
                                    text: isPast ? 'Past'.tr : 'Booked'.tr,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }),
            ],
          ),
        ),
      ),
    );
  }
}
