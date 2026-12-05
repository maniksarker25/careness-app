import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/controller/user_controller/user_reschedule_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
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

  /// Current appointment start in salon time (Europe/Berlin), if passed.
  final DateTime? currentStart = Get.arguments.length > 2 &&
          Get.arguments[2] is DateTime
      ? DateConverter.toSalonTime(Get.arguments[2] as DateTime)
      : null;

  int selectedDateIndex = -1;
  int selectedTimeIndex = -1;

  final RxBool isFetchingDates = false.obs;
  final RxBool isFetchingTimes = false.obs;

  bool get hasSelection => selectedDateIndex != -1 && selectedTimeIndex != -1;

  static const int _slotColumns = 4;

  DateTime? _slotDateTime(String? timeStr, DateTime? date) {
    if (timeStr == null || date == null) return null;
    final parts = timeStr.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  /// Slot start is already behind the current salon time.
  bool isPastSlot(String? timeStr, DateTime? date) {
    final slot = _slotDateTime(timeStr, date);
    if (slot == null) return false;
    return slot.isBefore(DateConverter.toSalonTime(DateTime.now()));
  }

  /// Slot is in the future but inside the 2-hour notice window (server
  /// enforces the same rule).
  bool isTooShortNotice(String? timeStr, DateTime? date) {
    final slot = _slotDateTime(timeStr, date);
    if (slot == null) return false;
    final now = DateConverter.toSalonTime(DateTime.now());
    return !slot.isBefore(now) &&
        slot.isBefore(now.add(const Duration(hours: 2)));
  }

  /// Slot is the booking's current time (cannot be requested again).
  bool isCurrentSlot(String? timeStr, DateTime? date) {
    final slot = _slotDateTime(timeStr, date);
    return slot != null && currentStart != null && slot == currentStart;
  }

  bool _isSameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  // Opens on the day of the existing appointment. No time is preselected:
  // the customer must actively tap a slot before the request can be sent.
  @override
  void initState() {
    super.initState();
    // The controller outlives this screen; never reuse an old selection.
    controller.rescheduleDateController.clear();
    controller.rescheduleTimeController.clear();
    controller.staffAvailableTimeList.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (staffId == null || staffId!.isEmpty) return;
      isFetchingDates.value = true;
      await controller.getAvailableDate(staffId: staffId!);
      isFetchingDates.value = false;

      final dates = controller.staffDateList;
      if (dates.isEmpty) return;

      int dateIdx = dates.indexWhere(
          (d) => d.isAvailable == true && _isSameDay(d.date, currentStart));
      if (dateIdx == -1) {
        dateIdx = dates.indexWhere((d) => d.isAvailable == true);
      }
      if (dateIdx == -1) return;

      final date = dates[dateIdx].date;
      if (date == null) return;
      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      if (mounted) setState(() => selectedDateIndex = dateIdx);
      controller.rescheduleDateController.text = formattedDate;
      _fetchTimes(staffId!, formattedDate);
    });
  }

  // fetch available times for the selected date; selection is always reset
  void _fetchTimes(String staffId, String date) async {
    if (mounted) setState(() => selectedTimeIndex = -1);
    controller.rescheduleTimeController.clear();
    try {
      isFetchingTimes.value = true;
      controller.staffAvailableTimeList.clear();
      await controller.getTime(staffId: staffId, date: date);
    } finally {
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
                  // stays grey until the customer has actively tapped a slot
                  fillColor: hasSelection
                      ? AppColors.primaryColor
                      : Colors.grey.shade400,
                  borderColor: hasSelection
                      ? AppColors.primaryColor
                      : Colors.grey.shade400,
                  onTap: () {
                    if (!hasSelection ||
                        controller.rescheduleDateController.text.isEmpty ||
                        controller.rescheduleTimeController.text.isEmpty) {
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
                            _fetchTimes(staffId ?? "", newDateStr);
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
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: CustomText(
                                      text: 'Booked'.tr,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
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

                // time chips fill row by row (left to right, then next row)
                final int slotCount = controller.staffAvailableTimeList.length;

                return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 2.h,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _slotColumns,
                        crossAxisSpacing: 8.w,
                        mainAxisSpacing: 8.h,
                        mainAxisExtent: 52.h,
                      ),
                      itemCount: slotCount,
                    itemBuilder: (context, index) {
                      final data = controller.staffAvailableTimeList[index];
                      final isSelected = selectedTimeIndex == index;
                      final isPast = isPastSlot(data.time, selectedDate);
                      final isShortNotice =
                          isTooShortNotice(data.time, selectedDate);
                      final isCurrent = isCurrentSlot(data.time, selectedDate);
                      final isAvailable = (data.isBooked == false) &&
                          !isPast &&
                          !isShortNotice &&
                          !isCurrent;
                      final String unavailableLabel = isCurrent
                          ? 'Current'.tr
                          : isPast
                              ? 'Past'.tr
                              : isShortNotice
                                  ? 'Too short notice'.tr
                                  : 'Booked'.tr;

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
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: CustomText(
                                      text: unavailableLabel,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                );
            }),
            ],
          ),
        ),
      ),
    );
  }
}
