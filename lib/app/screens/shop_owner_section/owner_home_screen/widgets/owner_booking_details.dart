import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'dart:developer';

import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/controller/owner_controller/owner_home_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/owner_booking_model.dart';
import 'package:carenes/app/data/models/pending_request.dart';
import 'package:carenes/app/global/widgets/pending_request/pending_request_panel.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_home_screen/widgets/owner_payment_panel.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingBottomShet extends StatelessWidget {
  final String date;
  final String time;
  final String id;
  final String customerId;
  final String staffName;
  final List<Service> services;
  final VoidCallback? onTap;
  final CustomerInfo? customerInfo;
  // walk-in customer details on self-bookings (entered by the shop)
  final String? walkInCustomerName;
  final String? walkInCustomerPhone;
  final String? walkInCustomerEmail;
  final PendingRequest? pendingRequest;
  final int customerNoShows;
  final int customerShortNoticeCancellations;
  // called after a pending request was accepted, declined or withdrawn
  final VoidCallback? onChanged;
  // booking status ('booked' / 'completed') and payment type ('online' / 'pay-on-shop')
  final String? status;
  final String? paymentType;

  BookingBottomShet({
    super.key,
    required this.date,
    required this.time,
    required this.staffName,
    required this.services,
    required this.id,
    this.onTap,
    required this.customerId,
    this.customerInfo,
    this.walkInCustomerName,
    this.walkInCustomerPhone,
    this.walkInCustomerEmail,
    this.customerNoShows = 0,
    this.customerShortNoticeCancellations = 0,
    this.pendingRequest,
    this.onChanged,
    this.status,
    this.paymentType,
  });

  bool get isCompleted => status == 'completed';
  bool get isPayOnShop => paymentType == 'pay-on-shop';

  // N-02: optional reason, then the booking is cancelled at once (no money
  // passed through the platform) and the customer is informed
  bool get _hasWalkInPhone => walkInCustomerPhone?.trim().isNotEmpty ?? false;
  bool get _hasWalkInEmail => walkInCustomerEmail?.trim().isNotEmpty ?? false;

  Future<void> _confirmMarkCanceled() async {
    final reason = TextEditingController();
    final isWalkIn = customerId.isEmpty;
    // Q7b: walk-in without any contact data → required warning (verbatim)
    final noContact = isWalkIn && !_hasWalkInPhone && !_hasWalkInEmail;
    final confirmed = await Get.dialog<bool>(AlertDialog(
      title: Text("Mark as cancelled".tr),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(!isWalkIn
              ? "The appointment will be cancelled and the customer will be informed. The time slot becomes free again."
                  .tr
              : _hasWalkInEmail
                  ? "The appointment will be cancelled and the customer will be informed by e-mail. The time slot becomes free again."
                      .tr
                  : "The appointment will be cancelled and the time slot becomes free again."
                      .tr),
          if (noContact) ...[
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.orange.withOpacity(0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orange[800], size: 18.r),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text("walkin_no_contact_warning".tr,
                        style: TextStyle(
                            color: Colors.orange[900], fontSize: 13.sp)),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 8.h),
          TextField(
            controller: reason,
            maxLength: 300,
            decoration: InputDecoration(labelText: "Reason (optional)".tr),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false), child: Text("Back".tr)),
        TextButton(
          onPressed: () => Get.back(result: true),
          child: Text("Mark as cancelled".tr,
              style: const TextStyle(color: Colors.red)),
        ),
      ],
    ));
    final text = reason.text;
    reason.dispose();
    if (confirmed != true) return;
    final notified = await ownerHomeController.markBookingCanceled(
        bookingId: id, reason: text);
    if (notified == null) return;
    (onChanged ?? () => Get.back())();
    // walk-in with contact data but no e-mail sent (e.g. phone only; there
    // is no SMS): the salon has to tell them
    if (isWalkIn && !noContact && notified["email"] != true) {
      await Get.dialog(AlertDialog(
        title: Text("Please inform the customer".tr),
        content: Text(_hasWalkInPhone
            ? "The customer could not be notified automatically. Please call them: @phone"
                .trParams({'phone': walkInCustomerPhone!.trim()})
            : "The customer could not be notified automatically. Please inform them yourself."
                .tr),
        actions: [
          if (_hasWalkInPhone)
            TextButton(
              onPressed: () {
                Get.back();
                _callPhone(walkInCustomerPhone!);
              },
              child: Text("Call".tr),
            ),
          TextButton(onPressed: () => Get.back(), child: Text("OK".tr)),
        ],
      ));
    }
  }

  final OwnerHomeController ownerHomeController =
      Get.find<OwnerHomeController>();

  // the salon may mark a no-show once the appointment has started; cancel /
  // reschedule requests are possible until then (no 2 hour limit for salons)
  bool hasStarted() {
    try {
      return DateTime.now().isAfter(DateTime.parse(date));
    } catch (_) {
      return false;
    }
  }

  // checks whether booking end time has already elapsed
  bool isEndTimeOver() {
    try {
      final DateTime currentTime = DateTime.now();
      final DateTime endTime = DateTime.parse(time);
      return currentTime.isAfter(endTime);
    } catch (_) {
      // fallback to prevent false positives if time format parsing fails
      return false;
    }
  }

  // opens the phone dialer for a customer number
  Future<void> _callPhone(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleaned.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (!await launchUrl(uri)) {
        toastMessage(message: "Could not open the phone app".tr);
      }
    } catch (_) {
      toastMessage(message: "Could not open the phone app".tr);
    }
  }

  // opens messaging conversation screen with the customer
  void _openChatWithCustomer() {
    final String effectiveCustomerId =
        (customerInfo?.id != null && customerInfo!.id!.isNotEmpty)
            ? customerInfo!.id!
            : customerId;

    if (effectiveCustomerId.isEmpty) {
      toastMessage(
        message: "Customer chat is not available for this booking".tr,
      );
      return;
    }

    final String customerName = customerInfo?.fullName.isNotEmpty == true
        ? customerInfo!.fullName
        : "Customer";
    final String customerImage = customerInfo?.profileImage ?? "";

    final chatController = Get.isRegistered<SocketChatController>()
        ? Get.find<SocketChatController>()
        : Get.put(SocketChatController());
    log("ajay : receiverProfileId : $effectiveCustomerId Name: $customerName Image : $customerImage isFromShopBooking : true ");
    chatController.openConversation(
      receiverProfileId: effectiveCustomerId,
      receiverName: customerName,
      receiverImage: customerImage,
      isFromShopBooking: true,
    );

    Get.toNamed(
      AppRoute.messagingScreen,
      arguments: {
        "receiverProfileId": effectiveCustomerId,
        "receiverName": customerName,
        "receiverImage": customerImage,
        "isFromShopBooking": true,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Get.locale?.toString() ?? 'de_DE';
    final DateTime parsedDate = DateConverter.toSalonTime(DateTime.parse(date));
    final DateTime parsedEnd = DateConverter.toSalonTime(DateTime.parse(time));
    final String formattedDate =
        DateFormat('EEEE, dd. MMMM yyyy', locale).format(parsedDate);
    final String formattedStart = DateFormat('HH:mm').format(parsedDate);
    final String formattedEnd = DateFormat('HH:mm').format(parsedEnd);
    final bool isSelf = customerId.isEmpty;
    final String effectiveCustomerId =
        (customerInfo?.id != null && customerInfo!.id!.isNotEmpty)
            ? customerInfo!.id!
            : customerId;

    final num totalPrice = services.fold(0, (sum, s) => sum + (s.price ?? 0));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12.h, bottom: 4.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              child: Obx(() {
                // read every flag up front: Obx needs an observable on each
                // build, also for completed bookings that show no buttons
                ownerHomeController.isMarkComplete.value;
                ownerHomeController.isMarkCanceled.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      children: [
                        CustomText(
                          text: AppStrings.bookingDetails.tr,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: AppColors.black,
                        ),
                        const Spacer(),
                        if (!isSelf && effectiveCustomerId.isNotEmpty) ...[
                          IconButton(
                            icon: Icon(
                              Icons.message_rounded,
                              color: AppColors.black,
                              size: 22.r,
                            ),
                            tooltip: "Chat with Customer".tr,
                            onPressed: _openChatWithCustomer,
                          ),
                          SizedBox(width: 4.w),
                        ],
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: Container(
                            padding: EdgeInsets.all(8.r),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.close,
                                size: 18.r, color: AppColors.black),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),

                    // Booking type chip
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: isSelf
                            ? Colors.teal.withOpacity(0.1)
                            : Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: CustomText(
                        text:
                            isSelf ? "Self Booking".tr : "Customer Booking".tr,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelf ? Colors.teal[700]! : Colors.blue[700]!,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // ═══════ Walk-in Customer (self-booking) ═══════
                    if (isSelf &&
                        ((walkInCustomerName?.trim().isNotEmpty ?? false) ||
                            (walkInCustomerPhone?.trim().isNotEmpty ??
                                false))) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.teal.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12.r),
                          border:
                              Border.all(color: Colors.teal.withOpacity(0.12)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.person_outline,
                                    size: 16.r, color: Colors.teal[700]),
                                SizedBox(width: 8.w),
                                CustomText(
                                  text: "Customer Information".tr,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.teal[700]!,
                                ),
                              ],
                            ),
                            if (walkInCustomerName?.trim().isNotEmpty ??
                                false) ...[
                              SizedBox(height: 8.h),
                              CustomText(
                                text: walkInCustomerName!.trim(),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                                textAlign: TextAlign.start,
                              ),
                            ],
                            if (walkInCustomerPhone?.trim().isNotEmpty ??
                                false) ...[
                              SizedBox(height: 4.h),
                              GestureDetector(
                                onTap: () => _callPhone(walkInCustomerPhone!),
                                child: Row(
                                  children: [
                                    Icon(Icons.phone_outlined,
                                        size: 14.r, color: Colors.teal[700]),
                                    SizedBox(width: 6.w),
                                    Flexible(
                                      child: CustomText(
                                        text: walkInCustomerPhone!.trim(),
                                        fontSize: 13,
                                        color: Colors.teal[700]!,
                                        textAlign: TextAlign.start,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                    ],

                    // ═══════ Customer Information Section ═══════
                    if (!isSelf && customerInfo != null) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12.r),
                          border:
                              Border.all(color: Colors.blue.withOpacity(0.12)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.person_outline,
                                    size: 16.r, color: Colors.blue[700]),
                                SizedBox(width: 8.w),
                                CustomText(
                                  text: "Customer Information".tr,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Colors.blue[700]!,
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: _openChatWithCustomer,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor,
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.message_rounded,
                                          size: 14.r,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 4.w),
                                        CustomText(
                                          text: "Chat".tr,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            // Customer Name
                            _CustomerInfoRow(
                              icon: Icons.badge_outlined,
                              label: "Name".tr,
                              value: customerInfo!.fullName,
                            ),
                            // Phone
                            if (customerInfo!.phoneNumber != null &&
                                customerInfo!.phoneNumber!.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(top: 6.h),
                                child: _CustomerInfoRow(
                                  icon: Icons.phone_outlined,
                                  label: "Phone Number".tr,
                                  value: customerInfo!.phoneNumber!,
                                  onTap: () =>
                                      _callPhone(customerInfo!.phoneNumber!),
                                ),
                              ),
                            // Email
                            if (customerInfo!.email != null &&
                                customerInfo!.email!.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(top: 6.h),
                                child: _CustomerInfoRow(
                                  icon: Icons.email_outlined,
                                  label: "Email".tr,
                                  value: customerInfo!.email!,
                                ),
                              ),
                            if (customerNoShows > 0 ||
                                customerShortNoticeCancellations > 0)
                              Padding(
                                padding: EdgeInsets.only(top: 10.h),
                                child: Wrap(
                                  spacing: 6.w,
                                  runSpacing: 6.h,
                                  children: [
                                    if (customerNoShows > 0)
                                      _ReliabilityChip(
                                        text: (customerNoShows == 1
                                                ? "1 no-show"
                                                : "@count no-shows")
                                            .trParams({
                                          'count': '$customerNoShows'
                                        }),
                                      ),
                                    if (customerShortNoticeCancellations > 0)
                                      _ReliabilityChip(
                                        text: (customerShortNoticeCancellations ==
                                                    1
                                                ? "1 short-notice cancellation"
                                                : "@count short-notice cancellations")
                                            .trParams({
                                          'count':
                                              '$customerShortNoticeCancellations'
                                        }),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                    ] else if (!isSelf) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                              color: Colors.orange.withOpacity(0.15)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                size: 16.r, color: Colors.orange[700]),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: CustomText(
                                text: "No customer information available".tr,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.orange[800]!,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                    ],

                    // Info Cards Row
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.calendar_today_outlined,
                            label: "Date".tr,
                            value: formattedDate,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.access_time,
                            label: "Time".tr,
                            value: "$formattedStart → $formattedEnd",
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.person_outline,
                            label: "Staff".tr,
                            value: staffName.isNotEmpty ? staffName : "N/A".tr,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),

                    // Services Section Header
                    Row(
                      children: [
                        Icon(Icons.content_cut,
                            size: 16.r, color: AppColors.primaryColor),
                        SizedBox(width: 8.w),
                        CustomText(
                          text: AppStrings.services.tr,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.black,
                        ),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 3.h),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: CustomText(
                            text: services.length == 1
                                ? "1 ${'item'.tr}"
                                : "${services.length} ${'items'.tr}",
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.bodyGrayMedium,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),

                    // Services list
                    ...services.map((service) {
                      final serviceName = service.serviceId?.serviceName ??
                          'Unknown Service'.tr;
                      final price = service.price ?? 0;
                      return Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 14.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[100]!),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: CustomText(
                                text: serviceName,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.black,
                              ),
                            ),
                            CustomText(
                              text:
                                  '${price.toDouble().toStringAsFixed(2).replaceAll('.', ',')} €',
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.primaryColor,
                            ),
                          ],
                        ),
                      );
                    }),

                    // Total Row
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 14.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor.withOpacity(0.08),
                            AppColors.primaryColor.withOpacity(0.04),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.primaryColor.withOpacity(0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          CustomText(
                            text: "Total".tr,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.black,
                          ),
                          const Spacer(),
                          CustomText(
                            text:
                                '${totalPrice.toDouble().toStringAsFixed(2).replaceAll('.', ',')} €',
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // ═══════ Action Buttons ═══════

                    // completed: no actions, only the payment / refund block
                    if (isCompleted) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: CustomText(
                          text: "status_done".tr,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[700]!,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      if (!isPayOnShop) OwnerPaymentPanel(bookingId: id),
                    ] else ...[
                    // mark as complete button (always visible; styled disabled if end time has not arrived)
                    ownerHomeController.isMarkComplete.value
                        ? const Center(child: CustomLoader())
                        : SizedBox(
                            width: double.infinity,
                            child: _ActionButton(
                              label: AppStrings.markAsComplete.tr,
                              icon: Icons.check_circle_outline,
                              // visual cue indicating button availability based on scheduled appointment timing
                              backgroundColor: isEndTimeOver()
                                  ? Colors.green.withValues(alpha: 0.08)
                                  : AppColors.gray10,
                              foregroundColor: isEndTimeOver()
                                  ? Colors.green[700]!
                                  : AppColors.bodyGrayMedium,
                              borderColor: isEndTimeOver()
                                  ? Colors.green.withValues(alpha: 0.2)
                                  : AppColors.bodyGrayLight,
                              onTap: () async {
                                if (isEndTimeOver()) {
                                  // mark complete because the scheduled booking end time has passed
                                  final ok = await ownerHomeController
                                      .markComplete(bookingId: id);
                                  if (ok) (onChanged ?? () => Get.back())();
                                } else {
                                  // alert shop owner that appointment must reach its scheduled time first
                                  toastMessage(
                                    message: AppStrings
                                        .markCompleteTimeNotReached.tr,
                                  );
                                }
                              },
                            ),
                          ),
                    SizedBox(height: 10.h),

                    // Pending change request: accept / decline / withdraw
                    if (!isSelf && pendingRequest != null) ...[
                      pendingStatusChip(pendingRequest!.isCancel
                          ? 'cancellation_requested'
                          : 'reschedule_requested'),
                      PendingRequestPanel(
                        bookingId: id,
                        request: pendingRequest!,
                        viewerIsCustomer: false,
                        onChanged: onChanged ?? () {},
                      ),
                    ] else if (!isSelf && !hasStarted()) ...[
                      // stacked full width so long German labels never truncate
                      ownerHomeController.isCancelBooking.value
                          ? const Center(child: CustomLoader())
                          : SizedBox(
                              width: double.infinity,
                              child: _ActionButton(
                                label: AppStrings.requestCancel.tr,
                                icon: Icons.cancel_outlined,
                                backgroundColor: Colors.red.withOpacity(0.08),
                                foregroundColor: Colors.red[700]!,
                                borderColor: Colors.red.withOpacity(0.2),
                                onTap: () {
                                  ownerHomeController.cancelBooking(
                                      bookingId: id);
                                },
                              ),
                            ),
                      SizedBox(height: 10.h),
                      SizedBox(
                        width: double.infinity,
                        child: _ActionButton(
                          label: AppStrings.requestReschedule.tr,
                          icon: Icons.event_repeat_outlined,
                          backgroundColor:
                              AppColors.primaryColor.withOpacity(0.08),
                          foregroundColor: AppColors.primaryColor,
                          borderColor: AppColors.primaryColor.withOpacity(0.2),
                          onTap: onTap ?? () {},
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],

                    // Mark No-Show Button
                    Visibility(
                      visible: hasStarted(),
                      child: ownerHomeController.isMark.value
                          ? const Center(child: CustomLoader())
                          : SizedBox(
                              width: double.infinity,
                              child: _ActionButton(
                                label: AppStrings.markNo.tr,
                                icon: Icons.person_off_outlined,
                                backgroundColor:
                                    Colors.orange.withOpacity(0.08),
                                foregroundColor: Colors.orange[800]!,
                                borderColor: Colors.orange.withOpacity(0.2),
                                onTap: () async {
                                  final ok =
                                      await ownerHomeController.markAdd(id: id);
                                  if (ok) (onChanged ?? () => Get.back())();
                                },
                              ),
                            ),
                    ),

                    // N-02: pay-at-salon (incl. walk-ins): cancel directly
                    if (isPayOnShop) ...[
                      SizedBox(height: 10.h),
                      ownerHomeController.isMarkCanceled.value
                          ? const Center(child: CustomLoader())
                          : SizedBox(
                              width: double.infinity,
                              child: _ActionButton(
                                label: "Mark as cancelled".tr,
                                icon: Icons.event_busy_outlined,
                                backgroundColor: Colors.red.withOpacity(0.04),
                                foregroundColor: Colors.red[700]!,
                                borderColor: Colors.red.withOpacity(0.15),
                                onTap: _confirmMarkCanceled,
                              ),
                            ),
                    ],

                    if (isEndTimeOver()) ...[
                      SizedBox(height: 8.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: CustomText(
                          text: "Auto-Complete Notice".tr,
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.bodyGrayMedium,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ],
                    ],
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

/// Orange chip with a customer reliability count (no-shows, short-notice cancellations)
class _ReliabilityChip extends StatelessWidget {
  final String text;
  const _ReliabilityChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning_amber_rounded,
              size: 13.r, color: Colors.orange[800]),
          SizedBox(width: 4.w),
          CustomText(
            text: text,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.orange[900]!,
          ),
        ],
      ),
    );
  }
}

/// Row showing a customer info field
class _CustomerInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _CustomerInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14.r, color: AppColors.bodyGrayMedium),
        SizedBox(width: 8.w),
        SizedBox(
          width: 96.w,
          child: CustomText(
            text: label,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.bodyGrayMedium,
            textAlign: TextAlign.start,
            maxLines: 2,
          ),
        ),
        Expanded(
          child: CustomText(
            text: value,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: onTap != null ? AppColors.primaryColor : AppColors.black,
            decoration: onTap != null ? TextDecoration.underline : null,
            maxLines: 2,
          ),
        ),
      ],
    );
    return onTap == null
        ? row
        : GestureDetector(
            behavior: HitTestBehavior.opaque, onTap: onTap, child: row);
  }
}

/// Reusable info card widget
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14.r, color: AppColors.primaryColor),
              SizedBox(width: 6.w),
              CustomText(
                text: label,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.bodyGrayMedium,
              ),
            ],
          ),
          SizedBox(height: 6.h),
          CustomText(
            text: value,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

/// Reusable action button widget
class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16.r, color: foregroundColor),
            SizedBox(width: 6.w),
            Flexible(
              child: CustomText(
                text: label,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: foregroundColor,
                maxLines: 3,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
