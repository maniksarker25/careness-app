import 'dart:convert';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// manages appointment creation and customer attribution for walk-in self-bookings
class SelfBookingController extends GetxController {
  final dateController = TextEditingController();
  final startTimeController = TextEditingController();

  // walk-in customer attribution controllers
  final customerNameController = TextEditingController();
  final customerPhoneController = TextEditingController();
  // optional: lets the salon send a cancellation e-mail later (Q7b)
  final customerEmailController = TextEditingController();
  final customerNotesController = TextEditingController();

  RxBool isSelfBooking = false.obs;

  @override
  void onClose() {
    dateController.dispose();
    startTimeController.dispose();
    customerNameController.dispose();
    customerPhoneController.dispose();
    customerEmailController.dispose();
    customerNotesController.dispose();
    super.onClose();
  }

  // submits self booking payload with customer attribution and displays immediate confirmation dialog
  Future<void> createSelfBooking(
    String staffId,
    Set<String> serviceIds,
    String shopId,
    String paymentType, {
    String? staffName,
    String? formattedDate,
    String? formattedTime,
    List<String>? serviceNames,
    double? totalPrice,
  }) async {
    if (serviceIds.isEmpty) {
      toastMessage(message: "Please select at least one service.".tr);
      return;
    }

    // ignore a second tap while the first request is still running
    if (isSelfBooking.value) return;
    isSelfBooking.value = true;

    final customerName = customerNameController.text.trim();
    final customerPhone = customerPhoneController.text.trim();
    final customerEmail = customerEmailController.text.trim();
    if (customerEmail.isNotEmpty &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(customerEmail)) {
      toastMessage(
          message: "Please enter a valid e-mail address for the customer.".tr);
      isSelfBooking.value = false;
      return;
    }
    final customerNotes = customerNotesController.text.trim();

    // build payload with customer contact info so the appointment is attributed to the walk-in customer
    final Map<String, dynamic> body = {
      "shopId": shopId,
      "staffId": staffId,
      "serviceIds": serviceIds.toList(),
      "date":
          dateController.text.trim().isEmpty ? "" : dateController.text.trim(),
      "startTime": startTimeController.text.trim().isEmpty
          ? ""
          : startTimeController.text.trim(),
      "paymentType": paymentType.isNotEmpty ? paymentType : "pay-on-shop",
      // fields the backend stores on the booking (max 100 / 30 characters)
      if (customerName.isNotEmpty) "walkInCustomerName": customerName,
      if (customerPhone.isNotEmpty) "walkInCustomerPhone": customerPhone,
      if (customerEmail.isNotEmpty) "walkInCustomerEmail": customerEmail,
      if (customerNotes.isNotEmpty) "note": customerNotes,
    };

    try {
      final response =
          await ApiClient.postData(ApiUrl.createBooking, jsonEncode(body));
      if (response.statusCode == 200) {
        // display statutory confirmation dialog so shop owner knows immediately the booking is created
        _showBookingConfirmedDialog(
          staffName: staffName ?? "",
          date: formattedDate ?? dateController.text.trim(),
          time: formattedTime ?? startTimeController.text.trim(),
          serviceNames: serviceNames ?? [],
          totalPrice: totalPrice ?? 0.0,
          customerName:
              customerName.isNotEmpty ? customerName : "Walk-in Customer".tr,
        );

        // clear input fields upon successful booking
        customerNameController.clear();
        customerPhoneController.clear();
        customerEmailController.clear();
        customerNotesController.clear();
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isSelfBooking.value = false;
    }
  }

  // presents confirmation dialog summarizing appointment details before navigating to home dashboard
  void _showBookingConfirmedDialog({
    required String staffName,
    required String date,
    required String time,
    required List<String> serviceNames,
    required double totalPrice,
    required String customerName,
  }) {
    Get.dialog(
      Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68.r,
                height: 68.r,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 44,
                ),
              ),
              SizedBox(height: 16.h),
              CustomText(
                text: "Booking Confirmed!".tr,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.black,
              ),
              SizedBox(height: 8.h),
              CustomText(
                text: "Your appointment has been successfully booked.".tr,
                fontSize: 13,
                color: Colors.grey[600]!,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
              SizedBox(height: 20.h),
              Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    if (customerName.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Customer".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!,
                          ),
                          CustomText(
                            text: customerName,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (staffName.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Staff".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!,
                          ),
                          CustomText(
                            text: staffName,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (date.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Date".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!,
                          ),
                          CustomText(
                            text: date,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (time.isNotEmpty) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Time".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!,
                          ),
                          CustomText(
                            text: time,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: "Total Price".tr,
                          fontSize: 13,
                          color: Colors.grey[600]!,
                        ),
                        CustomText(
                          text: DateConverter.formatPrice(totalPrice),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              CustomButton(
                isRadius: true,
                onTap: () {
                  Get.offAllNamed(AppRoute.ownerHomeScreen);
                },
                title: AppStrings.backToHome.tr,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}
