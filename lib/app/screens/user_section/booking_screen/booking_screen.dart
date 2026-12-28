import 'package:carenes/app/controller/user_controller/booking_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/helper/cancel_info.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/booking_card/booking_card.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/nav_bar/nav_bar.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final BookingController controller = Get.find<BookingController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getUpcomingBooking();
      controller.getPreviousBooking();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.white,
      bottomNavigationBar: const NavBar(currentIndex: 1),

        ///: <<<<<<======booking Appbar======>>>>>>
        appBar: CustomAppBar(
          appBarContent: AppStrings.booking.tr,
          iconData: Icons.arrow_back,
        ),
        body: Column(
          children: [
            ///: <<<<<<======Booking Tab======>>>>>>
            Obx(() {
              return Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey[200]!,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    _buildTextTab(
                      label: "Upcoming".tr,
                      isSelected: controller.isUpcoming.value,
                      onTap: () {
                        controller.isUpcoming.value = true;
                        controller.getUpcomingBooking();
                      },
                    ),
                    _buildTextTab(
                      label: "Previous".tr,
                      isSelected: !controller.isUpcoming.value,
                      onTap: () {
                        controller.isUpcoming.value = false;
                        controller.getPreviousBooking();
                      },
                    ),
                  ],
                ),
              );
            }),

            ///: <<<<<<======List======>>>>>>
            Expanded(
              child: Obx(
                () {
                  if (controller.rxRequestStatus.value == Status.loading) {
                    return const CustomLoader();
                  } else if (controller.rxRequestStatus.value == Status.error) {
                    return GeneralErrorScreen(
                      onTap: () {
                        if (controller.isUpcoming.value) {
                          controller.getUpcomingBooking();
                        } else {
                          controller.getPreviousBooking();
                        }
                      },
                    );
                  } else if (controller.rxRequestStatus.value ==
                      Status.internetError) {
                    return NoInternetScreen(
                      onTap: () {
                        if (controller.isUpcoming.value) {
                          controller.getUpcomingBooking();
                        } else {
                          controller.getPreviousBooking();
                        }
                      },
                    );
                  }

                  if (controller.isUpcoming.value) {
                    final bookings = controller.bookingData.value.result;
                    if (bookings == null || bookings.isEmpty) {
                      return _buildEmptyState(context);
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await controller.getUpcomingBooking();
                      },
                      child: ListView.builder(
                        padding: EdgeInsets.only(top: 12, bottom: 120.h),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: bookings.length,
                        itemBuilder: (context, index) {
                          final data = bookings[index];
                          final shopImages = data.shopId?.shopImages;
                          final imageUrl = (shopImages != null &&
                                  shopImages.isNotEmpty)
                              ? "${ApiUrl.networkUrl}${shopImages[0].toString().replaceAll('\\', '/')}"
                              : "";

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: BookingCard(
                              onComment: () {
                                Get.toNamed(AppRoute.ratingScreen, arguments: [
                                  data.shopId?.id ?? "",
                                  data.staffId ?? "",
                                  data.shopId?.shopName ?? ""
                                ]);
                              },
                              onTap: () {
                                Get.toNamed(AppRoute.bookingDetails,
                                    arguments: data.sId ?? "");
                              },
                              title: (data.shopId?.shopName ?? "").toString(),
                              date: () {
                                try {
                                  final dt = DateTime.parse(
                                      (data.startTime ?? "").toString());
                                  return DateConverter.formatDateTimeGerman(dt);
                                } catch (_) {
                                  return (data.startTime ?? "").toString();
                                }
                              }(),
                              address: (data.shopId?.address != null &&
                                      data.shopId!.address!.isNotEmpty)
                                  ? data.shopId!.address!
                                  : (data.shopId?.shopName ?? ""),
                              price: DateConverter.formatPrice(
                                  data.totalPrice?.toDouble() ?? 0.0),
                              imagePath: imageUrl,
                              isComment: false,
                            ),
                          );
                        },
                      ),
                    );
                  } else {
                    final bookings =
                        controller.previousBookingData.value.result;
                    if (bookings == null || bookings.isEmpty) {
                      return _buildEmptyState(context);
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await controller.getPreviousBooking();
                      },
                      child: ListView.builder(
                        padding: EdgeInsets.only(top: 12, bottom: 120.h),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: bookings.length,
                        itemBuilder: (context, index) {
                          final data = bookings[index];
                          final shopImages = data.shopId?.shopImages;
                          final imageUrl = (shopImages != null &&
                                  shopImages.isNotEmpty)
                              ? "${ApiUrl.networkUrl}${shopImages[0].toString().replaceAll('\\', '/')}"
                              : "";

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: BookingCard(
                              onComment: () {
                                Get.toNamed(AppRoute.ratingScreen, arguments: [
                                  data.shopId?.id ?? "",
                                  data.staffId ?? "",
                                  data.shopId?.shopName ?? ""
                                ]);
                              },
                              onTap: () {
                                Get.toNamed(AppRoute.bookingDetails,
                                    arguments: data.id ?? "");
                              },
                              title: (data.shopId?.shopName ?? "").toString(),
                              date: () {
                                try {
                                  final dt = DateTime.parse(
                                      (data.startTime ?? "").toString());
                                  return DateConverter.formatDateTimeGerman(dt);
                                } catch (_) {
                                  return (data.startTime ?? "").toString();
                                }
                              }(),
                              address: (data.shopId?.address != null &&
                                      data.shopId!.address!.isNotEmpty)
                                  ? data.shopId!.address!
                                  : (data.shopId?.shopName ?? ""),
                              price: DateConverter.formatPrice(
                                  data.totalPrice?.toDouble() ?? 0.0),
                              imagePath: imageUrl,
                              isComment: (data.status ?? "").toLowerCase() == "completed",
                              statusLabel:
                                  data.isCanceled ? "Cancelled".tr : null,
                              statusDetail: data.isCanceled
                                  ? CancelInfo.line(
                                      data.canceledBy, data.canceledAt)
                                  : null,
                            ),
                          );
                        },
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildEmptyState(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        if (controller.isUpcoming.value) {
          await controller.getUpcomingBooking();
        } else {
          await controller.getPreviousBooking();
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 64,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  CustomText(
                    text: controller.isUpcoming.value
                        ? "No upcoming bookings".tr
                        : "No booking history".tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[500]!,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.primaryColor : Colors.grey[500],
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: 80,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
