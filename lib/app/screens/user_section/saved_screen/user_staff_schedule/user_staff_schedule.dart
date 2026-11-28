import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'dart:developer';
import 'package:carenes/app/controller/user_controller/user_shop_booking_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/global/widgets/wheel_horizontal_scroll/wheel_horizontal_scroll.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/staff_schedule/inner_widgets/staff_card.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class UserStaffSchedule extends StatefulWidget {
  const UserStaffSchedule({super.key});

  @override
  State<UserStaffSchedule> createState() => _UserStaffScheduleState();
}

class _UserStaffScheduleState extends State<UserStaffSchedule> {
  final UserShopBookingController userShopBookingController =
      Get.find<UserShopBookingController>();

  int selectedStaffIndex = 0;
  String? selectedStaffId;
  int selectedDateIndex = -1;
  int selectedTimeIndex = -1;
  final RxBool isFetchingDates = false.obs;
  final RxBool isFetchingTimes = false.obs;
  String shopId = "";
  List<String> selectedServiceIds = [];

  // checks whether a time slot is in the past relative to the selected date
  bool isPastSlot(String? timeStr, DateTime? date) {
    if (timeStr == null || date == null) return false;
    final now = DateConverter.toSalonTime(DateTime.now());
    // only slots on today can be "past"; future dates are always valid
    if (date.year != now.year ||
        date.month != now.month ||
        date.day != now.day) {
      return false;
    }
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final slotDateTime =
            DateTime(date.year, date.month, date.day, hour, minute);
        return slotDateTime.isBefore(now);
      }
    } catch (_) {}
    return false;
  }

  // initialize available staff, dates, and times on screen mount
  @override
  void initState() {
    super.initState();

    // safely extract navigation arguments once on initialization
    if (Get.arguments != null && Get.arguments is Map<String, dynamic>) {
      final Map<String, dynamic> arguments =
          Get.arguments as Map<String, dynamic>;
      shopId = arguments["data"]?.toString() ?? "";
      final dynamic rawServiceIds = arguments["selectedServiceIds"];
      if (rawServiceIds is List) {
        selectedServiceIds = rawServiceIds.map((e) => e.toString()).toList();
      }
      // sync selected services to the booking controller once without duplicate accumulation
      userShopBookingController.serviceList.assignAll(selectedServiceIds);
    } else {
      log("No Arguments Passed");
      // scheduling navigation back after the current build frame completes prevents overlay mutation crashes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Get.back();
        }
      });
      return;
    }

    // load initial staff data for the shop after the initial layout phase
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || shopId.isEmpty) return;

      // fetch staff list for the selected shop and services
      await userShopBookingController.getStaffAvailable(shopId: shopId);

      if (!mounted) return;

      // automatically pre-select the first available staff and their available date and time
      if (userShopBookingController.staffAvailableList.isNotEmpty) {
        selectedStaffId = userShopBookingController.staffAvailableList[0].id;
        selectedStaffIndex = 0;

        // load dates for the first staff member
        isFetchingDates.value = true;
        await userShopBookingController.getAvailableDate(
          staffId: selectedStaffId!,
        );
        isFetchingDates.value = false;

        if (!mounted) return;

        // select the first date that is genuinely open for booking
        if (userShopBookingController.staffDateList.isNotEmpty) {
          int firstAvailableDateIdx =
              userShopBookingController.staffDateList.indexWhere(
            (d) => d.isAvailable == true,
          );
          if (firstAvailableDateIdx == -1) {
            firstAvailableDateIdx = 0;
          }

          selectedDateIndex = firstAvailableDateIdx;
          final firstDate = userShopBookingController
              .staffDateList[firstAvailableDateIdx].date;
          final String formattedDate =
              DateFormat('yyyy-MM-dd').format(firstDate ?? DateTime.now());
          userShopBookingController.dateController.text = formattedDate;

          // fetch matching time slots for the pre-selected date
          _fetchTimes(selectedStaffId!, formattedDate, firstDate);
          if (mounted) setState(() {});
        }
      }
    });
  }

  // fetch available dates and synchronize time slots when changing selected staff
  void _fetchStaffDates(String staffId) async {
    try {
      isFetchingDates.value = true;
      // stale time slots from the previous staff must be cleared immediately so they are not rendered
      userShopBookingController.staffAvailableTimeList.clear();
      userShopBookingController.startTimeController.clear();
      selectedTimeIndex = -1;

      // preserve currently chosen date string to maintain selection continuity across staff if possible
      final String prevDateStr =
          userShopBookingController.dateController.text.trim();

      await userShopBookingController.getAvailableDate(staffId: staffId);
      isFetchingDates.value = false;

      if (!mounted) return;

      if (userShopBookingController.staffDateList.isNotEmpty) {
        // attempt to find the previously selected date in the newly chosen staff's calendar
        int targetDateIndex = -1;
        if (prevDateStr.isNotEmpty) {
          targetDateIndex =
              userShopBookingController.staffDateList.indexWhere((item) {
            if (item.date == null || item.isAvailable != true) return false;
            final String itemDateStr =
                DateFormat('yyyy-MM-dd').format(item.date!);
            return itemDateStr == prevDateStr;
          });
        }

        // if previous date is not available with this staff, pick the first available date
        if (targetDateIndex == -1) {
          targetDateIndex = userShopBookingController.staffDateList.indexWhere(
            (item) => item.isAvailable == true,
          );
        }

        // fallback to first entry if none explicitly marked available
        if (targetDateIndex == -1) {
          targetDateIndex = 0;
        }

        final DateTime? selectedDate =
            userShopBookingController.staffDateList[targetDateIndex].date;
        final String selectedDateStr =
            DateFormat('yyyy-MM-dd').format(selectedDate ?? DateTime.now());

        setState(() {
          selectedDateIndex = targetDateIndex;
          userShopBookingController.dateController.text = selectedDateStr;
        });

        // automatically fetch times for the selected date to keep the booking flow continuous
        _fetchTimes(staffId, selectedDateStr, selectedDate);
      } else {
        setState(() {
          selectedDateIndex = -1;
          selectedTimeIndex = -1;
        });
        userShopBookingController.dateController.clear();
        userShopBookingController.startTimeController.clear();
      }
    } catch (e) {
      isFetchingDates.value = false;
    }
  }

  // fetch available times for staff and date, and auto-select the first valid slot
  void _fetchTimes(String staffId, String date,
      [DateTime? selectedDate]) async {
    try {
      isFetchingTimes.value = true;
      userShopBookingController.staffAvailableTimeList.clear();
      await userShopBookingController.getTime(staffId: staffId, date: date);
      isFetchingTimes.value = false;

      // auto-select first slot that is unbooked and in the future
      int firstAvailable = -1;
      final timeList = userShopBookingController.staffAvailableTimeList;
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
        userShopBookingController.startTimeController.text =
            timeList[firstAvailable].time ?? "";
      } else {
        userShopBookingController.startTimeController.clear();
      }
    } catch (e) {
      isFetchingTimes.value = false;
    }
  }

  // build widget tree for user staff and schedule selection
  @override
  Widget build(BuildContext context) {
    if (shopId.isEmpty) {
      // return a blank scaffold while the scheduled pop callback executes to prevent rendering broken layouts
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: SizedBox.shrink(),
      );
    }

    final String locale = Get.locale?.toString() ?? 'de_DE';

    // total usable width after screen padding (16px × 2 sides)
    final double screenWidth = MediaQuery.of(context).size.width - 32;
    const double gridSpacing = 12.0;

    // --- staff grid ---
    // each cell needs ~90px wide for avatar + name; clamp between 3-6 columns
    final int staffColumns = (screenWidth / 90).floor().clamp(3, 6);
    // fixed row height: avatar (52px) + border ring (3px) + gap (6px)
    //   + name text (18px) + top/bottom padding (12px) + safety (19px) = 110px
    // using mainAxisExtent avoids brittle aspect-ratio arithmetic entirely
    const double staffRowHeight = 110.0;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.staffAndSchedule.tr,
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
        child: CustomButton(
          isRadius: true,
          onTap: () {
            if (selectedStaffId == null) {
              toastMessage(message: "Please select a staff member.".tr);
              return;
            }
            if (selectedDateIndex == -1) {
              toastMessage(message: "Please select a date.".tr);
              return;
            }
            if (selectedTimeIndex == -1) {
              toastMessage(message: "Please select a time.".tr);
              return;
            }

            Get.toNamed(
              AppRoute.userSummeryScreen,
              arguments: {
                "staffId": selectedStaffId,
                "staffName": userShopBookingController
                    .staffAvailableList[selectedStaffIndex].name,
                "staffImage": userShopBookingController
                    .staffAvailableList[selectedStaffIndex].profileImage,
                "totalRating": userShopBookingController
                    .staffAvailableList[selectedStaffIndex].totalRating,
                "totalRatingCount": userShopBookingController
                    .staffAvailableList[selectedStaffIndex].totalRatingCount,
                "date": userShopBookingController.dateController.text,
                "time": userShopBookingController.startTimeController.text,
                "serviceId": selectedServiceIds,
                "shopId": shopId,
              },
            );
          },
          title: AppStrings.continues.tr,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          // only show full-screen loader on initial mount before staff list is loaded
          if (userShopBookingController.staffAvailableList.isEmpty &&
              userShopBookingController.rxRequestStatus.value ==
                  Status.loading) {
            return const CustomLoader();
          }

          switch (userShopBookingController.rxRequestStatus.value) {
            case Status.internetError:
              return NoInternetScreen(onTap: () {
                userShopBookingController.getStaffAvailable(
                  shopId: shopId,
                );
              });

            case Status.error:
              return GeneralErrorScreen(
                onTap: () {
                  userShopBookingController.getStaffAvailable(
                    shopId: shopId,
                  );
                },
              );

            default:
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(bottom: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ///========✅ select staff section ==============

                    CustomText(
                      text: AppStrings.selectStaff.tr,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                      bottom: 10,
                    ),

                    // staff grid — shrinkWrap so it sizes to its content
                    // inside the outer SingleChildScrollView
                    userShopBookingController.staffAvailableList.isEmpty
                        ? Center(
                            child: CustomText(
                              text: 'No Staff Available'.tr,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black,
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            // nested inside SingleChildScrollView so own
                            // scrolling must be disabled
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: staffColumns,
                              crossAxisSpacing: gridSpacing,
                              mainAxisSpacing: gridSpacing,
                              // mainAxisExtent gives an exact pixel height so the
                              // Column inside StaffCard can never overflow
                              mainAxisExtent: staffRowHeight,
                            ),
                            itemCount: userShopBookingController
                                .staffAvailableList.length,
                            itemBuilder: (context, index) {
                              final data = userShopBookingController
                                  .staffAvailableList[index];
                              return GestureDetector(
                                onTap: () {
                                  if (selectedStaffIndex != index) {
                                    setState(() {
                                      selectedStaffIndex = index;
                                      selectedStaffId = data.id;
                                    });

                                    if (selectedStaffId != null) {
                                      _fetchStaffDates(selectedStaffId!);
                                    }
                                  }
                                },
                                child: StaffCard(
                                  staffName: data.name ?? 'Unknown',
                                  staffImage: (data.profileImage != null &&
                                          data.profileImage!.isNotEmpty)
                                      ? "${ApiUrl.networkUrl}${data.profileImage}"
                                      : AppConstants.profileImage,
                                  isSelected: selectedStaffIndex == index,
                                ),
                              );
                            },
                          ),

                    const SizedBox(height: 24),

                    ///========✅ select date section ==============

                    CustomText(
                      text: AppStrings.selectDateAnd.tr,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                    const SizedBox(height: 16),

                    Obx(() {
                      if (isFetchingDates.value) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (userShopBookingController.staffDateList.isEmpty) {
                        return Center(
                          child: CustomText(
                            text: "No available dates.".tr,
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
                          itemCount:
                              userShopBookingController.staffDateList.length,
                          separatorBuilder: (context, _) =>
                              SizedBox(width: 8.w),
                          itemBuilder: (context, index) {
                            final data =
                                userShopBookingController.staffDateList[index];
                            final isSelected = selectedDateIndex == index;

                            final now = DateConverter.toSalonTime(DateTime.now());
                            final isToday = data.date != null &&
                                data.date!.year == now.year &&
                                data.date!.month == now.month &&
                                data.date!.day == now.day;

                            return GestureDetector(
                              onTap: () {
                                if (data.isAvailable == true) {
                                  final String newDateStr =
                                      DateFormat('yyyy-MM-dd')
                                          .format(data.date ?? DateTime.now());
                                  setState(() {
                                    selectedDateIndex = index;
                                    selectedTimeIndex = -1;
                                    userShopBookingController
                                        .dateController.text = newDateStr;
                                    userShopBookingController
                                        .startTimeController
                                        .clear();
                                  });

                                  // fetch times for the selected date
                                  _fetchTimes(
                                    selectedStaffId!,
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
                                          borderRadius:
                                              BorderRadius.circular(8.r),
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
                                        text: DateFormat('MMM', locale).format(
                                            data.date ?? DateTime.now()),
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

                    const SizedBox(height: 24),

                    ///========✅ select time section ==============

                    CustomText(
                      text: AppStrings.selectTime.tr,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                    const SizedBox(height: 16),

                    Obx(() {
                      if (isFetchingTimes.value) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (userShopBookingController
                          .staffAvailableTimeList.isEmpty) {
                        return Center(
                          child: CustomText(
                            text: "No available times.".tr,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.black,
                          ),
                        );
                      }

                      final selectedDate = (selectedDateIndex >= 0 &&
                              selectedDateIndex <
                                  userShopBookingController
                                      .staffDateList.length)
                          ? userShopBookingController
                              .staffDateList[selectedDateIndex].date
                          : null;

                      // horizontal scrollable time chips: compact, 2 rows if >4 slots, smooth horizontal scrolling
                      final int slotCount = userShopBookingController
                          .staffAvailableTimeList.length;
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
                          // vertical mouse wheel scrolls the slots sideways (macOS)
                          child: WheelHorizontalScroll(
                            builder: (wheelController) => GridView.builder(
                            controller: wheelController,
                            clipBehavior: Clip.none,
                            padding: EdgeInsets.symmetric(
                              horizontal: 2.w,
                              vertical: 2.h,
                            ),
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: timeRowCount,
                              crossAxisSpacing: 8.h,
                              mainAxisSpacing: 8.w,
                              mainAxisExtent: 96.w,
                            ),
                            itemCount: slotCount,
                          itemBuilder: (context, index) {
                            final data = userShopBookingController
                                .staffAvailableTimeList[index];
                            final isSelected = selectedTimeIndex == index;
                            final isPast = isPastSlot(data.time, selectedDate);
                            final isAvailable =
                                (data.isBooked == false) && !isPast;

                            final String displayTime =
                                data.time != null && data.time!.contains(':')
                                    ? data.time!.split(':').take(2).join(':')
                                    : data.time ?? "";

                            return GestureDetector(
                              onTap: () {
                                if (!isAvailable) return;
                                if (selectedDateIndex == -1) {
                                  toastMessage(
                                      message:
                                          "Please select a date first.".tr);
                                  return;
                                }
                                setState(() {
                                  selectedTimeIndex = index;
                                  userShopBookingController.startTimeController
                                      .text = data.time ?? "";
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
                                          borderRadius:
                                              BorderRadius.circular(8.r),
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
                      ),
                    );
                  }),
                  ],
                ),
              );
          }
        }),
      ),
    );
  }
}
