import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/controller/owner_controller/reschedule_controller.dart';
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

/// Salon-side reschedule request: same date strip and free-slot grid as the
/// customer screens; the salon has no 2-hour limit, only future starts.
class RescheduleScreen extends StatefulWidget {
  const RescheduleScreen({super.key});

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  final RescheduleController controller = Get.find<RescheduleController>();

  final String bookingId = Get.arguments[0];
  final String? staffId = Get.arguments[1]?.toString();

  /// Current appointment start in salon time, if passed.
  final DateTime? currentStart =
      Get.arguments.length > 2 && Get.arguments[2] is DateTime
          ? DateConverter.toSalonTime(Get.arguments[2] as DateTime)
          : null;

  /// Length of the booking in minutes (0 = unknown).
  final int durationMinutes =
      Get.arguments.length > 3 && Get.arguments[3] is int
          ? Get.arguments[3] as int
          : 0;

  int selectedDateIndex = -1;
  bool hasTime = false;

  final RxBool isFetchingDates = false.obs;
  final RxBool isFetchingTimes = false.obs;

  bool _isSameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  bool _isPast(String? time, DateTime? date) {
    if (time == null || date == null) return false;
    final parts = time.split(':');
    if (parts.length < 2) return false;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return false;
    return DateTime(date.year, date.month, date.day, h, m)
        .isBefore(DateConverter.toSalonTime(DateTime.now()));
  }

  @override
  void initState() {
    super.initState();
    // the controller outlives this screen; never reuse an old selection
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
      int idx = dates.indexWhere(
          (d) => d.isAvailable == true && _isSameDay(d.date, currentStart));
      if (idx == -1) idx = dates.indexWhere((d) => d.isAvailable == true);
      if (idx != -1) _selectDate(idx);
    });
  }

  void _selectDate(int index) {
    final dates = controller.staffDateList;
    if (index < 0 || index >= dates.length) return;
    final data = dates[index];
    if (data.isAvailable != true || data.date == null) return;
    final String dateStr = DateFormat('yyyy-MM-dd').format(data.date!);
    setState(() {
      selectedDateIndex = index;
      hasTime = false;
    });
    controller.rescheduleDateController.text = dateStr;
    controller.rescheduleTimeController.clear();
    _fetchTimes(dateStr);
  }

  void _fetchTimes(String date) async {
    try {
      isFetchingTimes.value = true;
      controller.staffAvailableTimeList.clear();
      await controller.getTime(
          staffId: staffId ?? "",
          date: date,
          durationMinutes: durationMinutes,
          excludeBookingId: bookingId);
    } finally {
      isFetchingTimes.value = false;
    }
  }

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
        color: Colors.white,
        child: Obx(() {
          return controller.isReschedule.value
              ? const CustomLoader()
              : CustomButton(
                  isRadius: true,
                  // stays grey until the owner has actively tapped a slot
                  fillColor:
                      hasTime ? AppColors.primaryColor : Colors.grey.shade400,
                  borderColor:
                      hasTime ? AppColors.primaryColor : Colors.grey.shade400,
                  onTap: () {
                    if (!hasTime ||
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
              CustomText(
                text: AppStrings.selectDate.tr,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              SizedBox(height: 16.h),
              Obx(() {
                if (isFetchingDates.value) {
                  return const Center(child: CustomLoader());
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
              CustomText(
                text: AppStrings.selectTime.tr,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              SizedBox(height: 16.h),
              Obx(() {
                if (isFetchingTimes.value) {
                  return const Center(child: CustomLoader());
                }
                if (selectedDateIndex < 0) return const SizedBox.shrink();

                final dates = controller.staffDateList;
                final selectedDate = selectedDateIndex < dates.length
                    ? dates[selectedDateIndex].date
                    : null;
                final String? currentTime =
                    _isSameDay(currentStart, selectedDate)
                        ? DateFormat('HH:mm').format(currentStart!)
                        : null;
                final freeTimes = controller.staffAvailableTimeList
                    .where((t) =>
                        t.isBooked == false && !_isPast(t.time, selectedDate))
                    .map((t) => slotLabel(t.time))
                    .where((t) => t != currentTime)
                    .toList();
                final nextIdx =
                    nextAvailableDateIndex(dates, selectedDateIndex);

                return FreeSlotGrid(
                  freeTimes: freeTimes,
                  currentTime: currentTime,
                  selectedTime: hasTime
                      ? controller.rescheduleTimeController.text
                      : null,
                  onSelect: (time) {
                    setState(() {
                      hasTime = true;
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
