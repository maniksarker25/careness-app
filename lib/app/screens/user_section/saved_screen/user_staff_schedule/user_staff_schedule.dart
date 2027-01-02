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
import 'package:carenes/app/global/widgets/slot_picker/slot_picker.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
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
  // Total duration of chosen services (0 = unknown, one slot)
  int durationMinutes = 0;

  bool isPastSlot(String? timeStr, DateTime? date) {
    if (timeStr == null || date == null) return false;
    final now = DateConverter.toSalonTime(DateTime.now());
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

  @override
  void initState() {
    super.initState();

    if (Get.arguments != null && Get.arguments is Map<String, dynamic>) {
      final Map<String, dynamic> arguments =
          Get.arguments as Map<String, dynamic>;
      shopId = arguments["data"]?.toString() ?? "";
      final dynamic rawServiceIds = arguments["selectedServiceIds"];
      if (rawServiceIds is List) {
        selectedServiceIds = rawServiceIds.map((e) => e.toString()).toList();
      }
      final dynamic rawDuration = arguments["durationMinutes"];
      if (rawDuration is int) durationMinutes = rawDuration;
      // Add selected services once, without duplicates
      userShopBookingController.serviceList.assignAll(selectedServiceIds);
    } else {
      log("No Arguments Passed");
      // Pop after the frame to avoid overlay mutation errors
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Get.back();
        }
      });
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || shopId.isEmpty) return;

      await userShopBookingController.getStaffAvailable(shopId: shopId);

      if (!mounted) return;

      if (userShopBookingController.staffAvailableList.isNotEmpty) {
        selectedStaffId = userShopBookingController.staffAvailableList[0].id;
        selectedStaffIndex = 0;

        isFetchingDates.value = true;
        await userShopBookingController.getAvailableDate(
          staffId: selectedStaffId!,
          durationMinutes: durationMinutes,
        );
        isFetchingDates.value = false;

        if (!mounted) return;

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

          _fetchTimes(selectedStaffId!, formattedDate, firstDate);
          if (mounted) setState(() {});
        }
      }
    });
  }

  void _fetchStaffDates(String staffId) async {
    try {
      isFetchingDates.value = true;
      // Clear stale slots of the previous staff member
      userShopBookingController.staffAvailableTimeList.clear();
      userShopBookingController.startTimeController.clear();
      selectedTimeIndex = -1;

      // Keep the selected date across staff changes if possible
      final String prevDateStr =
          userShopBookingController.dateController.text.trim();

      await userShopBookingController.getAvailableDate(
          staffId: staffId, durationMinutes: durationMinutes);
      isFetchingDates.value = false;

      if (!mounted) return;

      if (userShopBookingController.staffDateList.isNotEmpty) {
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

        if (targetDateIndex == -1) {
          targetDateIndex = userShopBookingController.staffDateList.indexWhere(
            (item) => item.isAvailable == true,
          );
        }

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

  void _fetchTimes(String staffId, String date,
      [DateTime? selectedDate]) async {
    if (mounted) setState(() => selectedTimeIndex = -1);
    userShopBookingController.startTimeController.clear();
    try {
      isFetchingTimes.value = true;
      userShopBookingController.staffAvailableTimeList.clear();
      await userShopBookingController.getTime(
          staffId: staffId, date: date, durationMinutes: durationMinutes);
    } finally {
      isFetchingTimes.value = false;
    }
  }

  void _selectDate(int index) {
    final dates = userShopBookingController.staffDateList;
    if (index < 0 || index >= dates.length) return;
    final data = dates[index];
    if (data.isAvailable != true || selectedStaffId == null) return;
    final String newDateStr =
        DateFormat('yyyy-MM-dd').format(data.date ?? DateTime.now());
    setState(() {
      selectedDateIndex = index;
      selectedTimeIndex = -1;
      userShopBookingController.dateController.text = newDateStr;
      userShopBookingController.startTimeController.clear();
    });
    _fetchTimes(selectedStaffId!, newDateStr, data.date);
  }

  @override
  Widget build(BuildContext context) {
    if (shopId.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: SizedBox.shrink(),
      );
    }


    final double screenWidth = MediaQuery.of(context).size.width - 32;
    const double gridSpacing = 12.0;

    final int staffColumns = (screenWidth / 90).floor().clamp(3, 6);
    // Fixed row height so StaffCard cannot overflow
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
          fillColor: selectedTimeIndex >= 0
              ? AppColors.primaryColor
              : Colors.grey.shade400,
          borderColor: selectedTimeIndex >= 0
              ? AppColors.primaryColor
              : Colors.grey.shade400,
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

                    CustomText(
                      text: AppStrings.selectStaff.tr,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: AppColors.black,
                      bottom: 10,
                    ),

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
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: staffColumns,
                              crossAxisSpacing: gridSpacing,
                              mainAxisSpacing: gridSpacing,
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

                      return SlotDateStrip(
                        dates: userShopBookingController.staffDateList,
                        selectedIndex: selectedDateIndex,
                        onSelect: _selectDate,
                      );
                    }),

                    const SizedBox(height: 24),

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

                      if (selectedDateIndex < 0) return const SizedBox.shrink();

                      final dates = userShopBookingController.staffDateList;
                      final selectedDate = selectedDateIndex < dates.length
                          ? dates[selectedDateIndex].date
                          : null;
                      // CR-01: only free start times are offered
                      final freeTimes = userShopBookingController
                          .staffAvailableTimeList
                          .where((t) =>
                              t.isBooked == false &&
                              !isPastSlot(t.time, selectedDate))
                          .map((t) => slotLabel(t.time))
                          .toList();
                      final nextIdx =
                          nextAvailableDateIndex(dates, selectedDateIndex);

                      return FreeSlotGrid(
                        freeTimes: freeTimes,
                        selectedTime: selectedTimeIndex >= 0
                            ? userShopBookingController.startTimeController.text
                            : null,
                        onSelect: (time) {
                          setState(() {
                            selectedTimeIndex = 0;
                            userShopBookingController.startTimeController
                                .text = time;
                          });
                        },
                        nextFreeDate:
                            nextIdx == null ? null : dates[nextIdx].date,
                        onNextFreeDate:
                            nextIdx == null ? null : () => _selectDate(nextIdx),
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
