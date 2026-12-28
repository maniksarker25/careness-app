import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/controller/user_controller/user_reschedule_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/slot_picker/slot_picker.dart';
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

  /// Length of the booking: the new start must fit the whole appointment.
  final int durationMinutes =
      Get.arguments.length > 3 && Get.arguments[3] is int
          ? Get.arguments[3] as int
          : 0;

  int selectedDateIndex = -1;
  int selectedTimeIndex = -1;

  final RxBool isFetchingDates = false.obs;
  final RxBool isFetchingTimes = false.obs;

  bool get hasSelection => selectedDateIndex != -1 && selectedTimeIndex != -1;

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
      await controller.getAvailableDate(
          staffId: staffId!,
          durationMinutes: durationMinutes,
          excludeBookingId: bookingId);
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
      await controller.getTime(
          staffId: staffId,
          date: date,
          durationMinutes: durationMinutes,
          excludeBookingId: bookingId);
    } finally {
      isFetchingTimes.value = false;
    }
  }

  void _selectDate(int index) {
    final dates = controller.staffDateList;
    if (index < 0 || index >= dates.length) return;
    final data = dates[index];
    if (data.isAvailable != true || data.date == null) return;
    final String newDateStr = DateFormat('yyyy-MM-dd').format(data.date!);
    setState(() {
      selectedDateIndex = index;
      selectedTimeIndex = -1;
      controller.rescheduleDateController.text = newDateStr;
      controller.rescheduleTimeController.clear();
    });
    _fetchTimes(staffId ?? "", newDateStr);
  }

  // build widget tree for reschedule screen
  @override
  Widget build(BuildContext context) {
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
                            "Appointments can only be rescheduled up to 24 hours before the start time."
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

                return SlotDateStrip(
                  dates: controller.staffDateList,
                  selectedIndex: selectedDateIndex,
                  onSelect: _selectDate,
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

                if (selectedDateIndex < 0) return const SizedBox.shrink();

                final dates = controller.staffDateList;
                final selectedDate = selectedDateIndex < dates.length
                    ? dates[selectedDateIndex].date
                    : null;
                // own appointment on this day: shown as "Current", not offered
                final String? currentTime = _isSameDay(currentStart, selectedDate)
                    ? DateFormat('HH:mm').format(currentStart!)
                    : null;
                final freeTimes = controller.staffAvailableTimeList
                    .where((t) =>
                        t.isBooked == false &&
                        !isPastSlot(t.time, selectedDate) &&
                        !isTooShortNotice(t.time, selectedDate) &&
                        !isCurrentSlot(t.time, selectedDate))
                    .map((t) => slotLabel(t.time))
                    .toList();
                final nextIdx = nextAvailableDateIndex(dates, selectedDateIndex);

                return FreeSlotGrid(
                  freeTimes: freeTimes,
                  currentTime: currentTime,
                  selectedTime: selectedTimeIndex >= 0
                      ? controller.rescheduleTimeController.text
                      : null,
                  onSelect: (time) {
                    setState(() {
                      selectedTimeIndex = 0;
                      controller.rescheduleTimeController.text = time;
                    });
                  },
                  nextFreeDate: nextIdx == null ? null : dates[nextIdx].date,
                  onNextFreeDate:
                      nextIdx == null ? null : () => _selectDate(nextIdx),
                );
            }),
            ],
          ),
        ),
      ),
    );
  }
}
