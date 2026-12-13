import 'package:carenes/app/data/models/user/staff_available_date_model.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Shared date strip + time grid for booking and reschedule screens.
///
/// Rules (client CR-01 / CR-02):
/// * every day stays in the strip; closed days and days without a free start
///   are greyed out, not tappable and carry no label;
/// * only free start times are listed, row by row, nothing preselected;
/// * an empty day explains itself and offers the next day with free times.

/// First bookable day after [fromIndex], or null.
int? nextAvailableDateIndex(List<StaffDateList> dates, int fromIndex) {
  for (var i = fromIndex + 1; i < dates.length; i++) {
    if (dates[i].isAvailable == true && dates[i].date != null) return i;
  }
  return null;
}

/// "HH:mm" of a slot (the API may send "HH:mm:ss").
String slotLabel(String? time) {
  if (time == null) return "";
  final parts = time.split(':');
  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : time;
}

class SlotDateStrip extends StatelessWidget {
  const SlotDateStrip({
    super.key,
    required this.dates,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<StaffDateList> dates;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final String locale = Get.locale?.toString() ?? 'de_DE';
    final now = DateConverter.toSalonTime(DateTime.now());

    return SizedBox(
      height: 80.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: dates.length,
        separatorBuilder: (context, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final data = dates[index];
          final date = data.date ?? now;
          final bool enabled = data.isAvailable == true;
          final bool isSelected = enabled && selectedIndex == index;
          final bool isToday = date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;

          final Color textColor = !enabled
              ? Colors.grey.shade400
              : (isSelected ? AppColors.white : AppColors.black);
          final Color subColor = !enabled
              ? Colors.grey.shade400
              : (isSelected ? AppColors.white : Colors.grey.shade600);

          return Semantics(
            button: enabled,
            enabled: enabled,
            selected: isSelected,
            child: GestureDetector(
              onTap: enabled ? () => onSelect(index) : null,
              child: Container(
                width: 62.w,
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: !enabled
                      ? Colors.grey.shade100
                      : isSelected
                          ? AppColors.primaryColor
                          : isToday
                              ? AppColors.primaryColor.withValues(alpha: 0.08)
                              : AppColors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: !enabled
                        ? Colors.grey.shade200
                        : isSelected
                            ? AppColors.primaryColor
                            : AppColors.gray10,
                    width: isSelected ? 1.8 : 1.0,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: DateFormat('EEE', locale).format(date),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: subColor,
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      text: DateFormat('dd', locale).format(date),
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: textColor,
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      text: DateFormat('MMM', locale).format(date),
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                      color: subColor,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class FreeSlotGrid extends StatelessWidget {
  const FreeSlotGrid({
    super.key,
    required this.freeTimes,
    required this.selectedTime,
    required this.onSelect,
    this.currentTime,
    this.nextFreeDate,
    this.onNextFreeDate,
  });

  /// Free start times ("HH:mm"), already in chronological order.
  final List<String> freeTimes;
  final String? selectedTime;
  final ValueChanged<String> onSelect;

  /// Reschedule only: the booking's own time on this day, shown as a
  /// non-selectable "Current appointment" tile in its place.
  final String? currentTime;

  final DateTime? nextFreeDate;
  final VoidCallback? onNextFreeDate;

  @override
  Widget build(BuildContext context) {
    final List<String> tiles = [...freeTimes];
    if (currentTime != null && !tiles.contains(currentTime)) {
      tiles
        ..add(currentTime!)
        ..sort();
    }

    if (freeTimes.isEmpty) {
      return _EmptyDay(
        currentTile: currentTime == null ? null : _tile(currentTime!),
        nextFreeDate: nextFreeDate,
        onNextFreeDate: onNextFreeDate,
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 8.h,
        mainAxisExtent: 48.h,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, index) => _tile(tiles[index]),
    );
  }

  Widget _tile(String time) {
    final bool isCurrent = time == currentTime;
    final bool isSelected = !isCurrent && time == selectedTime;

    return GestureDetector(
      onTap: isCurrent ? null : () => onSelect(time),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isCurrent
              ? AppColors.primaryColor.withValues(alpha: 0.06)
              : isSelected
                  ? AppColors.primaryColor
                  : AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isCurrent || isSelected
                ? AppColors.primaryColor
                : AppColors.gray10,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              text: time,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isSelected ? AppColors.white : AppColors.black,
            ),
            if (isCurrent)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: CustomText(
                  text: "Current appointment".tr,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({
    this.currentTile,
    this.nextFreeDate,
    this.onNextFreeDate,
  });

  final Widget? currentTile;
  final DateTime? nextFreeDate;
  final VoidCallback? onNextFreeDate;

  @override
  Widget build(BuildContext context) {
    final String locale = Get.locale?.toString() ?? 'de_DE';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (currentTile != null) ...[
          SizedBox(width: 80.w, height: 48.h, child: currentTile),
          SizedBox(height: 12.h),
        ],
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: "No free appointments left on this day.".tr,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.black,
                textAlign: TextAlign.start,
                maxLines: 3,
              ),
              if (nextFreeDate != null && onNextFreeDate != null) ...[
                SizedBox(height: 10.h),
                InkWell(
                  onTap: onNextFreeDate,
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: AppColors.primaryColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: CustomText(
                            text: "Next free day: @date".trParams({
                              'date': DateFormat('EEE, dd.MM.', locale)
                                  .format(nextFreeDate!),
                            }),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryColor,
                            maxLines: 2,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        const Icon(Icons.arrow_forward,
                            size: 16, color: AppColors.primaryColor),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
