import 'dart:developer';

import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/controller/user_controller/booking_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/pending_request/pending_request_panel.dart';
import 'package:carenes/app/data/models/user/single_booking_model.dart';
import 'package:carenes/app/global/helper/map_launcher_helper.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:carenes/app/data/models/booking_payment_info.dart';
import 'package:carenes/app/global/helper/cancel_info.dart';

class BookingDetails extends StatefulWidget {
  const BookingDetails({super.key});

  @override
  State<BookingDetails> createState() => _BookingDetailsState();
}

class _BookingDetailsState extends State<BookingDetails> {
  final BookingController bookingController = Get.find<BookingController>();

  final bookingId = Get.arguments;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      bookingController.getSingleBooking(bookingId: bookingId);
    });
  }

  // resolve booking address accurately and prevent falling back to salon name
  String _resolveBookingAddress(SingleBookingData booking) {
    // 1. Check shopId.address
    final String? shopAddr = booking.shopId?.address?.trim();
    if (shopAddr != null && shopAddr.isNotEmpty) {
      return shopAddr;
    }
    // 2. Check direct booking address
    final String? directAddr = booking.address?.trim();
    if (directAddr != null && directAddr.isNotEmpty) {
      return directAddr;
    }
    // 3. Fallback to matching booking in controller list where the full address exists
    try {
      final upcomingList = bookingController.bookingData.value.result;
      if (upcomingList != null) {
        for (final b in upcomingList) {
          if (b.sId == booking.id || b.shopId?.sId == booking.shopId?.id) {
            final addr = b.shopId?.address?.trim();
            if (addr != null && addr.isNotEmpty) return addr;
          }
        }
      }
      final prevList = bookingController.previousBookingData.value.result;
      if (prevList != null) {
        for (final b in prevList) {
          if (b.id == booking.id || b.shopId?.id == booking.shopId?.id) {
            final addr = b.shopId?.address?.trim();
            if (addr != null && addr.isNotEmpty) return addr;
          }
        }
      }
    } catch (_) {}
    // Explicitly show address not available rather than printing salon name
    return "Address not available".tr;
  }

  // hand the salon location over to Apple/Google Maps for navigation
  void _openRoute(SingleBookingData booking) {
    final resolved = _resolveBookingAddress(booking);
    MapLauncherHelper.openRoute(
      coordinates: booking.shopId?.location?.coordinates,
      address: resolved == "Address not available".tr ? null : resolved,
      label: booking.shopId?.shopName,
    );
  }

  Widget _cancelInfo(SingleBookingData booking) {
    final reason = booking.cancelReason?.trim() ?? '';
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Cancelled".tr,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: Colors.red[700]!,
            ),
            SizedBox(height: 4.h),
            CustomText(
              text: CancelInfo.line(booking.canceledBy, booking.canceledAt),
              fontSize: 12.sp,
              color: AppColors.black,
              textAlign: TextAlign.start,
              maxLines: 2,
            ),
            // the salon's reason is shown; customers know their own
            if (booking.canceledBy == 'client' && reason.isNotEmpty) ...[
              SizedBox(height: 4.h),
              CustomText(
                text: "Reason: @reason".trParams({'reason': reason}),
                fontSize: 12.sp,
                color: AppColors.black,
                textAlign: TextAlign.start,
                maxLines: 4,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _refundSummary(BookingPaymentInfo payment) {
    final succeeded = payment.refunds.where((r) => r.succeeded).toList();
    final inProgress =
        payment.refunds.where((r) => !r.succeeded && !r.failed).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.green.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Refund".tr,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
            SizedBox(height: 4.h),
            if (succeeded.isNotEmpty)
              CustomText(
                text: "@amount have been refunded to your original payment method."
                    .trParams({
                  'amount': DateConverter.formatPrice(
                      succeeded.fold<double>(0, (sum, r) => sum + r.amount))
                }),
                fontSize: 12.sp,
                color: AppColors.black,
                textAlign: TextAlign.start,
                maxLines: 3,
              ),
            if (inProgress.isNotEmpty)
              CustomText(
                text: "A refund of @amount is being processed.".trParams({
                  'amount': DateConverter.formatPrice(
                      inProgress.fold<double>(0, (sum, r) => sum + r.amount))
                }),
                fontSize: 12.sp,
                color: AppColors.black,
                textAlign: TextAlign.start,
                maxLines: 3,
              ),
            SizedBox(height: 4.h),
            CustomText(
              text: "It can take a few business days until the amount appears on your account."
                  .tr,
              fontSize: 11.sp,
              color: AppColors.bodyGrayMedium,
              textAlign: TextAlign.start,
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    if (status.trim().isEmpty || status.trim().toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }
    Color bgColor;
    Color textColor;
    String label = status;
    switch (status.toLowerCase()) {
      case 'completed':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green;
        label = 'Completed'.tr;
        break;
      case 'pending':
        bgColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange;
        label = 'Pending'.tr;
        break;
      case 'confirmed':
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue;
        label = 'Confirmed'.tr;
        break;
      case 'cancelled':
      case 'canceled':
        bgColor = Colors.red.withValues(alpha: 0.1);
        textColor = Colors.red;
        label = 'Cancelled'.tr;
        break;
      case 'booked':
        bgColor = AppColors.primaryColor.withValues(alpha: 0.1);
        textColor = AppColors.primaryColor;
        label = 'Booked (status)'.tr;
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey[800]!;
        label = status.capitalizeFirst ?? status;
    }
    if (label.trim().isEmpty || label.trim().toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: CustomText(
        text: label,
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
  }

  Widget _buildPaymentBadge(String status) {
    if (status.trim().isEmpty || status.trim().toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }
    Color bgColor;
    Color textColor;
    String label = status;
    switch (status.toLowerCase()) {
      case 'paid':
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue;
        label = 'Paid'.tr;
        break;
      case 'unpaid':
        bgColor = Colors.red.withValues(alpha: 0.1);
        textColor = Colors.red;
        label = 'Unpaid'.tr;
        break;
      case 'pay-on-shop':
      case 'pay on shop':
        bgColor = Colors.purple.withValues(alpha: 0.1);
        textColor = Colors.purple;
        label = 'Pay on shop'.tr;
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey[800]!;
        label = status.capitalizeFirst ?? status;
    }
    if (label.trim().isEmpty || label.trim().toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: CustomText(
        text: label,
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: CustomText(
            text: AppStrings.booking.tr,
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
            color: AppColors.black,
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: AppColors.black),
          actions: [
            // direct messaging action button to contact shop owner regarding this booking
            Obx(() {
              final booking = bookingController.singleBookingData.value;
              final shop = booking.shopId;
              final String effectiveShopId =
                  (shop?.id != null && shop!.id!.isNotEmpty)
                      ? shop.id!
                      : (shop?.shopIdId ?? "");
              if (effectiveShopId.isEmpty) return const SizedBox.shrink();

              return IconButton(
                icon: Icon(
                  Icons.message_rounded,
                  color: AppColors.black,
                  size: 22.r,
                ),
                onPressed: () {
                  // pre-initialize socket chat conversation state before navigating to messaging screen
                  final String firstImage =
                      (shop?.shopImages != null && shop!.shopImages!.isNotEmpty)
                          ? shop.shopImages!.first
                          : "";
                  final String shopTitle = shop?.shopName ?? "";

                  final chatController =
                      Get.isRegistered<SocketChatController>()
                          ? Get.find<SocketChatController>()
                          : Get.put(SocketChatController());
                  log("ajay : receiverProfileId : $effectiveShopId Name: $shopTitle Image : $firstImage isFromShopBooking : true ");

                  chatController.openConversation(
                    receiverProfileId: effectiveShopId,
                    receiverName: shopTitle,
                    receiverImage: firstImage,
                    isFromShopBooking: true,
                  );
// [log] ajay : receiverProfileId : 6ae076e4870c33d230680d3d Name: Stylist Salon Image : uploads/images/shop_image/1793095453407-scaled_1000010018.jpg isFromShopBooking : true
//[log] ajay : receiverProfileId : 6ae076e4870c33d230680d3d Name: Stylist Salon Image : uploads/images/shop_image/1793095453407-scaled_1000010018.jpg isFromShopBooking : true
// [log] ajay : receiverProfileId : 6ae2d22c8134a4d8069fa06b Name: Nice Customer Image :  isFromShopBooking : true
//[log] ajay : receiverProfileId : 6ae2d22c8134a4d8069fa06b Name: Nice Customer Image :  isFromShopBooking : true
//
                  Get.toNamed(
                    AppRoute.messagingScreen,
                    arguments: {
                      "receiverProfileId": effectiveShopId,
                      "receiverName": shopTitle,
                      "receiverImage": firstImage,
                      "isFromShopBooking": true,
                    },
                  );
                },
              );
            }),
          ],
        ),
        body: Obx(() {
          switch (bookingController.rxRequestStatus.value) {
            case Status.loading:
              return const CustomLoader(); // Show loading indicator

            case Status.internetError:
              return NoInternetScreen(onTap: () {
                bookingController.getSingleBooking(bookingId: bookingId);
              });

            case Status.error:
              return GeneralErrorScreen(
                onTap: () {
                  bookingController.getSingleBooking(bookingId: bookingId);
                },
              );

            case Status.completed:
              final booking = bookingController.singleBookingData.value;
              // Customer rules (checked server-side too): free cancellation
              // and rescheduling up to 24 hours before the start. Later a
              // cancellation is still possible until the start: online-paid
              // 50 % refund, pay-at-salon amount owed per T&C.
              final bool isPayOnShop =
                  booking.bookingPaymentType == 'pay-on-shop';
              final int minutesToStart = booking.startTime == null
                  ? 0
                  : booking.startTime!.difference(DateTime.now()).inMinutes;
              final bool started =
                  booking.startTime != null && minutesToStart <= 0;
              final bool withinCutoff = minutesToStart < 24 * 60;
              final bool cancelBlocked = started;
              final bool isCanceled =
                  booking.status?.toLowerCase() == 'canceled' ||
                      booking.status?.toLowerCase() == 'cancelled';
              final bool rescheduleBlocked = withinCutoff;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header Image with Gradient Overlay
                    Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 10.h),
                      height: 180.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomNetworkImage(
                              imageUrl:
                                  '${ApiUrl.networkUrl}${(booking.shopId?.shopImages != null && booking.shopId!.shopImages!.isNotEmpty ? booking.shopId!.shopImages![0] : "").toString()}',
                              height: 180.h,
                              width: double.infinity,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.7),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 16.h,
                              left: 16.w,
                              right: 16.w,
                              child: CustomText(
                                text: booking.shopId?.shopName ?? "",
                                fontWeight: FontWeight.bold,
                                fontSize: 20.sp,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// Status & Payment Badges
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      child: Wrap(
                        spacing: 8.w,
                        runSpacing: 4.h,
                        children: [
                          if ((booking.status ?? "").trim().isNotEmpty &&
                              (booking.status ?? "").trim().toLowerCase() !=
                                  "null")
                            (booking.pendingRequest != null &&
                                    (booking.displayStatus ==
                                            'reschedule_requested' ||
                                        booking.displayStatus ==
                                            'cancellation_requested'))
                                ? pendingStatusChip(booking.displayStatus)
                                : _buildStatusBadge(booking.status!),
                          if ((booking.paymentStatus ?? "").trim().isNotEmpty &&
                              (booking.paymentStatus ?? "")
                                      .trim()
                                      .toLowerCase() !=
                                  "null")
                            _buildPaymentBadge(booking.paymentStatus!),
                        ],
                      ),
                    ),

                    /// Appointment Details Box
                    Container(
                      margin:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.grey[200]!),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Date & Time Row
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Icon(Icons.calendar_today_outlined,
                                    color: AppColors.primaryColor, size: 20.sp),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: "Date & Time".tr,
                                      fontSize: 12.sp,
                                      color: Colors.grey[600]!,
                                    ),
                                    SizedBox(height: 2.h),
                                    CustomText(
                                      text: booking.startTime != null
                                          ? DateConverter.formatDateTimeGerman(
                                              booking.startTime!)
                                          : "No Time".tr,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.sp,
                                      color: AppColors.black,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Divider(height: 24.h, color: Colors.grey[100]),
                          // Duration Row
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Icon(Icons.access_time,
                                    color: Colors.blue, size: 20.sp),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: "Duration".tr,
                                      fontSize: 12.sp,
                                      color: Colors.grey[600]!,
                                    ),
                                    SizedBox(height: 2.h),
                                    CustomText(
                                      text:
                                          "${booking.totalDuration ?? 0} ${'Min'.tr}",
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14.sp,
                                      color: AppColors.black,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Divider(height: 24.h, color: Colors.grey[100]),
                          // Location / Live Location Button Row
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: Colors.teal.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Icon(Icons.location_on_outlined,
                                    color: Colors.teal, size: 20.sp),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                // tapping the address hands the route to the maps app
                                child: InkWell(
                                  onTap: () => _openRoute(booking),
                                  borderRadius: BorderRadius.circular(6.r),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Location".tr,
                                        fontSize: 12.sp,
                                        color: Colors.grey[600]!,
                                      ),
                                      SizedBox(height: 2.h),
                                      CustomText(
                                        text: _resolveBookingAddress(booking),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.sp,
                                        color: AppColors.black,
                                        textAlign: TextAlign.start,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _openRoute(booking),
                                icon: Icon(Icons.directions_rounded,
                                    size: 14.sp, color: Colors.white),
                                label: Text("Route".tr,
                                    style:
                                        const TextStyle(color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r)),
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12.w, vertical: 6.h),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    /// Stylist/Staff Card
                    if (booking.staffId != null) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.h),
                        child: CustomText(
                          text: "Stylist".tr,
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                          color: AppColors.black,
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 4.h),
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20.r,
                              backgroundColor:
                                  AppColors.primaryColor.withValues(alpha: 0.1),
                              child: Icon(Icons.person,
                                  color: AppColors.primaryColor, size: 20.sp),
                            ),
                            SizedBox(width: 12.w),
                            Flexible(
                              child: CustomText(
                                text: booking.staffId?.name ?? "",
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
                                color: AppColors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    /// Cancellation Policy Notice (only while the booking can still change)
                    if (!isCanceled &&
                        booking.status?.toLowerCase() != 'completed')
                    Container(
                      margin:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                            color:
                                const Color(0xFFFFD54F).withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline,
                              color: const Color(0xFFF57F17), size: 18.sp),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: CustomText(
                              text: isPayOnShop
                                  ? "policy_pay_on_shop".tr
                                  : "policy_online".tr,
                              fontSize: 11.sp,
                              color: const Color(0xFF5D4037),
                              textAlign: TextAlign.start,
                              maxLines: 3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Q7a: who cancelled, when and (salon) why
                    if (isCanceled) _cancelInfo(booking),

                    // N-01: refunds the customer received for this booking
                    if (booking.payment != null &&
                        booking.payment!.refunds.isNotEmpty)
                      _refundSummary(booking.payment!),

                    /// Selected Services Section
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 12.h),
                      child: CustomText(
                        text: AppStrings.selectedService.tr,
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        color: AppColors.black,
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        children: List.generate(
                          booking.services?.length ?? 0,
                          (index) {
                            var data = booking.services?[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 10.h),
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: data?.serviceId?.serviceName ??
                                              "",
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.sp,
                                          color: AppColors.black,
                                        ),
                                        SizedBox(height: 4.h),
                                        Row(
                                          children: [
                                            Icon(Icons.access_time,
                                                size: 14.sp,
                                                color: Colors.grey[600]),
                                            SizedBox(width: 4.w),
                                            CustomText(
                                              text:
                                                  "${data?.serviceId?.durationMinutes ?? 0} ${'Min'.tr}",
                                              fontSize: 12.sp,
                                              color: Colors.grey[600]!,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  CustomText(
                                    text: DateConverter.formatPrice(
                                        (data?.serviceId?.price ?? 0)
                                            .toDouble()),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15.sp,
                                    color: AppColors.primaryColor,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    /// Pricing Total Card
                    Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 12.h),
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Total Price".tr,
                            fontWeight: FontWeight.bold,
                            fontSize: 15.sp,
                            color: AppColors.black,
                          ),
                          CustomText(
                            text: DateConverter.formatPrice(
                                (booking.totalPrice ?? 0).toDouble()),
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                            color: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// Customer Action Buttons based on status
                    // Only completed appointments are eligible for review in the backend
                    if (booking.status?.toLowerCase() == 'completed') ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: CustomButton(
                          fillColor: AppColors.primaryColor,
                          isRadius: true,
                          onTap: () {
                            Get.toNamed(AppRoute.ratingScreen, arguments: [
                              booking.shopId?.id ?? "",
                              booking.staffId?.id ?? "",
                              booking.shopId?.shopName ?? ""
                            ]);
                          },
                          title: "Write a Review".tr,
                        ),
                      ),
                    ] else if (isCanceled) ...[
                      // Q7a: the one place a cancellation can recover revenue
                      if ((booking.shopId?.id ?? '').isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: CustomButton(
                            fillColor: AppColors.primaryColor,
                            isRadius: true,
                            onTap: () => Get.toNamed(AppRoute.userShopBooking,
                                arguments: booking.shopId!.id),
                            title: "Book again".tr,
                          ),
                        ),
                    ] else if (booking.pendingRequest != null &&
                        booking.status?.toLowerCase() != 'cancelled' &&
                        booking.status?.toLowerCase() != 'canceled') ...[
                      PendingRequestPanel(
                        bookingId: bookingId,
                        request: booking.pendingRequest!,
                        viewerIsCustomer: true,
                        onChanged: () => bookingController.getSingleBooking(
                            bookingId: bookingId),
                      ),
                    ] else if (booking.status?.toLowerCase() != 'cancelled' &&
                        booking.status?.toLowerCase() != 'canceled') ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Row(
                          children: [
                            /// Cancel Button
                            Expanded(
                              flex: 5,
                              child: bookingController.isCancelBooking.value
                                  ? const CustomLoader()
                                  : CustomButton(
                                      fillColor: Colors.white,
                                      textColor: cancelBlocked
                                          ? Colors.grey
                                          : Colors.red,
                                      borderColor: cancelBlocked
                                          ? Colors.grey.shade400
                                          : Colors.red,
                                      isRadius: true,
                                      onTap: () async {
                                        if (cancelBlocked) return;
                                        if (withinCutoff) {
                                          // inside 24h: allowed, recorded for
                                          // the salon; online 50 % refund,
                                          // pay-at-salon amount owed
                                          final ok = await Get.dialog<bool>(
                                            AlertDialog(
                                              title: Text(
                                                  "Short-notice cancellation"
                                                      .tr),
                                              content: Text(isPayOnShop
                                                  ? "short_notice_cancel_text"
                                                      .tr
                                                  : "short_notice_cancel_online_text"
                                                      .tr),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Get.back(result: false),
                                                  child: Text("Back".tr),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Get.back(result: true),
                                                  child: Text(
                                                    AppStrings.cancelBooking.tr,
                                                    style: const TextStyle(
                                                        color: Colors.red),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (ok != true) return;
                                        }
                                        bookingController.cancelBooking(
                                            id: bookingId);
                                      },
                                      title: AppStrings.cancelBooking.tr,
                                    ),
                            ),
                            SizedBox(width: 16.w),

                            /// Reschedule Button
                            Expanded(
                              flex: 5,
                              child: CustomButton(
                                fillColor: rescheduleBlocked
                                    ? Colors.grey.shade400
                                    : AppColors.black,
                                isRadius: true,
                                onTap: () async {
                                  if (rescheduleBlocked) return;
                                  var staffId = booking.staffId?.id;
                                  await Get.toNamed(
                                      AppRoute.userRescheduleScreen,
                                      arguments: [
                                        bookingId,
                                        staffId,
                                        booking.startTime,
                                        booking.totalDuration ??
                                            (booking.startTime != null &&
                                                    booking.endTime != null
                                                ? booking.endTime!
                                                    .difference(
                                                        booking.startTime!)
                                                    .inMinutes
                                                : 0),
                                      ]);
                                  // show the new request state right away
                                  bookingController.getSingleBooking(
                                      bookingId: bookingId);
                                },
                                title: AppStrings.reschedule.tr,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (withinCutoff && !started)
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
                          child: CustomText(
                            text: isPayOnShop
                                ? "Rescheduling is no longer possible less than 24 hours before the appointment. You can still cancel it, but the full amount remains owed to the salon."
                                    .tr
                                : "Rescheduling is no longer possible less than 24 hours before the appointment. If you cancel now, 50 % of the amount is refunded."
                                    .tr,
                            fontSize: 12.sp,
                            color: Colors.red,
                            maxLines: 4,
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],

                    const SizedBox(height: kBottomNavigationBarHeight),
                  ],
                ),
              );
          }
        }));
  }
}
