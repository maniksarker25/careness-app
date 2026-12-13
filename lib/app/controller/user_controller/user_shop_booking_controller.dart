import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'package:carenes/app/data/models/staff_available_model.dart';
import 'package:carenes/app/data/models/staff_available_time.dart';
import 'package:carenes/app/data/models/user/staff_available_date_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:intl/intl.dart';
import 'package:carenes/app/screens/user_section/saved_screen/user_payment_screen/paypal_booking_web.dart';
import 'package:carenes/app/screens/user_section/saved_screen/user_payment_screen/stripe_booking_web.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserShopBookingController extends GetxController {
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;
  final dateController = TextEditingController();
  final startTimeController = TextEditingController();

  RxBool isSelfBooking = false.obs;
  RxString selectedShopName = "".obs;
  RxString selectedServiceNames = "".obs;
  RxDouble selectedTotalPrice = 0.0.obs;

  // set on the summary screen once the customer ticks the terms/privacy checkbox;
  // sent with the booking so the backend can record when the terms were accepted
  RxBool hasAcceptedTerms = false.obs;
  String? acceptedTermsVersion;
  // § 356 (5) BGB declaration ticked in the checkout (CR-05)
  bool hasWaivedWithdrawal = false;

  // withdrawal notice supplied by the client (empty = not available yet)
  final RxString withdrawalNotice = "".obs;
  bool _legalTextsRequested = false;

  Future<void> loadCheckoutLegalTexts() async {
    if (_legalTextsRequested) return;
    _legalTextsRequested = true;
    final response = await ApiClient.getData(ApiUrl.checkoutLegalTexts);
    if (response.statusCode == 200 && response.body is Map) {
      withdrawalNotice.value =
          (response.body['data']?['withdrawalNotice'] ?? '').toString().trim();
    } else {
      _legalTextsRequested = false; // try again next time
    }
  }

  // Reads the acceptance once and clears it, so every booking needs a fresh
  // tick on the summary screen.
  Map<String, dynamic> _termsFields() {
    final fields = hasAcceptedTerms.value
        ? <String, dynamic>{
            "termsAccepted": true,
            if (acceptedTermsVersion != null)
              "termsVersion": acceptedTermsVersion,
            if (hasWaivedWithdrawal) "withdrawalWaiver": true,
          }
        : <String, dynamic>{};
    hasAcceptedTerms.value = false;
    acceptedTermsVersion = null;
    hasWaivedWithdrawal = false;
    return fields;
  }

  Future<void> createUserBooking(String staffId, Set<String> serviceIds,
      String shopId, String paymentType) async {
    if (serviceIds.isEmpty) {
      toastMessage(message: "Please select at least one service.".tr);
      return;
    }

    // ignore a second tap while the first request is still running
    if (isSelfBooking.value) return;
    isSelfBooking.value = true;

    Map<String, dynamic> body = {
      "shopId": shopId,
      "staffId": staffId,
      "serviceIds": serviceIds.toList(), // Convert Set to List
      "date":
          dateController.text.trim().isEmpty ? "" : dateController.text.trim(),
      "startTime": startTimeController.text.trim().isEmpty
          ? ""
          : startTimeController.text.trim(),
      "paymentType": paymentType,
      "timezone": "Europe/Berlin",
      ..._termsFields(),
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.createBooking, jsonEncode(body));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final bookedDate = dateController.text.trim();
        final bookedTime = startTimeController.text.trim();
        final salon = selectedShopName.value;
        final services = selectedServiceNames.value;
        final price = selectedTotalPrice.value;
        dateController.clear();
        startTimeController.clear();
        Get.dialog(
          BookingConfirmationDialog(
            date: bookedDate.isNotEmpty ? bookedDate : "Confirmed".tr,
            time: bookedTime.isNotEmpty ? bookedTime : "Confirmed".tr,
            salonName: salon.isNotEmpty ? salon : null,
            serviceName: services.isNotEmpty ? services : null,
            price: price > 0 ? DateConverter.formatPrice(price) : null,
            paymentMethod: "Pay on shop".tr,
          ),
          barrierDismissible: false,
        );
      } else {
        if (response.statusCode == 401) {
          ApiChecker.checkApi(response);
        } else {
          String errorMessage = ApiErrorMessage.fromBody(response.body,
              fallback: response.statusText ?? "Something went wrong. Please try again.".tr);
          toastMessage(message: errorMessage);
        }
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isSelfBooking.value = false;
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getStaffAvailable💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxList<StaffAvailableList> staffAvailableList = <StaffAvailableList>[].obs;
  RxList<String> serviceList = <String>[].obs;

  getStaffAvailable({
    required String shopId,
  }) async {
    setRxRequestStatus(Status.loading);
    refresh();
    Map<String, dynamic> body = {
      "shopId": shopId,
      "services": serviceList.toList()
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.getAvailableStaff, jsonEncode(body));
      if (response.statusCode == 200) {
        staffAvailableList.value = List<StaffAvailableList>.from(
            response.body["data"].map((x) => StaffAvailableList.fromJson(x)));
        setRxRequestStatus(Status.completed);
      } else {
        if (response.statusText == ApiClient.noInternetMessage) {
          setRxRequestStatus(Status.internetError);
        } else {
          setRxRequestStatus(Status.error);
        }
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      setRxRequestStatus(Status.error);
    } finally {
      refresh();
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getAvailableDate💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxList<StaffDateList> staffDateList = <StaffDateList>[].obs;

  getAvailableDate({required String staffId, int? durationMinutes}) async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getAvailableDates(staffId,
        durationMinutes: durationMinutes));

    if (response.statusCode == 200) {
      staffDateList.value = List<StaffDateList>.from(
          response.body["data"].map((x) => StaffDateList.fromJson(x)));

      setRxRequestStatus(Status.completed);
      refresh();
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getTime Available💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxList<StaffAvailableTimeList> staffAvailableTimeList =
      <StaffAvailableTimeList>[].obs;

  getTime(
      {required String staffId,
      required String date,
      int? durationMinutes}) async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getAvailableTime(
        staffId, date,
        durationMinutes: durationMinutes));

    if (response.statusCode == 200) {
      staffAvailableTimeList.value =
          StaffAvailableTimeList.parseRawData(response.body["data"]);

      setRxRequestStatus(Status.completed);
      refresh();
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

//=======================Stripe =========================
  RxBool isStripeBooking = false.obs;

  Future<void> createStripeBooking(
    String staffId,
    Set<String> serviceIds,
    String shopId,
  ) async {
    if (serviceIds.isEmpty) {
      toastMessage(message: "Please select at least one service.".tr);
      return;
    }

    if (isStripeBooking.value) return;
    isStripeBooking.value = true;

    Map<String, dynamic> body = {
      "shopId": shopId,
      "staffId": staffId,
      "serviceIds": serviceIds.toList(), // Convert Set to List
      "date":
          dateController.text.trim().isEmpty ? "" : dateController.text.trim(),
      "startTime": startTimeController.text.trim().isEmpty
          ? ""
          : startTimeController.text.trim(),
      "paymentType": "online",
      "timezone": "Europe/Berlin",
      ..._termsFields(),
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.createBooking, jsonEncode(body));
      if (response.statusCode == 200) {
        String generatedLink =
            response.body["data"]["url"]; // Get the link from response

        Get.to(() => StripeBookingWeb(url: generatedLink));
      } else {
        if (response.statusCode == 401) {
          ApiChecker.checkApi(response);
        } else {
          String errorMessage = ApiErrorMessage.fromBody(response.body,
              fallback: response.statusText ?? "Something went wrong. Please try again.".tr);
          toastMessage(message: errorMessage);
        }
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isStripeBooking.value = false;
    }
  }

  // presents booking confirmation dialog after stripe online checkout succeeds
  void onOnlinePaymentSuccess() {
    final bookedDate = dateController.text.trim();
    final bookedTime = startTimeController.text.trim();
    final salon = selectedShopName.value;
    final services = selectedServiceNames.value;
    final price = selectedTotalPrice.value;
    dateController.clear();
    startTimeController.clear();
    Get.dialog(
      BookingConfirmationDialog(
        date: bookedDate.isNotEmpty ? bookedDate : "Confirmed".tr,
        time: bookedTime.isNotEmpty ? bookedTime : "Confirmed".tr,
        salonName: salon.isNotEmpty ? salon : null,
        serviceName: services.isNotEmpty ? services : null,
        price: price > 0 ? DateConverter.formatPrice(price) : null,
        paymentMethod: "Online payment".tr,
      ),
      barrierDismissible: false,
    );
  }

  //=======================Paypal =========================
  RxBool isPaypalBooking = false.obs;

  Future<void> createPaypalBooking(
    String staffId,
    Set<String> serviceIds,
    String shopId,
  ) async {
    if (serviceIds.isEmpty) {
      toastMessage(message: "Please select at least one service.".tr);
      return;
    }

    if (isPaypalBooking.value) return;
    isPaypalBooking.value = true;

    Map<String, dynamic> body = {
      "shopId": shopId,
      "staffId": staffId,
      "serviceIds": serviceIds.toList(), // Convert Set to List
      "date":
          dateController.text.trim().isEmpty ? "" : dateController.text.trim(),
      "startTime": startTimeController.text.trim().isEmpty
          ? ""
          : startTimeController.text.trim(),
      "paymentType": "online",
      "paymentMethod": "paypal",
      "timezone": "Europe/Berlin",
      ..._termsFields(),
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.createBooking, jsonEncode(body));
      if (response.statusCode == 200) {
        String generatedLink =
            response.body["data"]["url"]; // Get the link from response

        Get.to(() => PaypalBookingWeb(url: generatedLink));
      } else {
        if (response.statusCode == 401) {
          ApiChecker.checkApi(response);
        } else {
          String errorMessage = ApiErrorMessage.fromBody(response.body,
              fallback: response.statusText ?? "Something went wrong. Please try again.".tr);
          toastMessage(message: errorMessage);
        }
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isPaypalBooking.value = false;
    }
  }

  ///================================PaypalOrderId===============================

  RxBool isPaypalId = false.obs;

  paypalOrder({required String orderId}) async {
    isPaypalId.value = true;
    refresh();

    Map<String, String> body = {"orderId": orderId};
    var response = await ApiClient.postData(
      ApiUrl.userPaymentBooking,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
      Get.back();
    } else {
      ApiChecker.checkApi(response);
    }

    isPaypalId.value = false;
    refresh();
  }
}

class BookingConfirmationDialog extends StatelessWidget {
  final String date;
  final String time;
  final String? salonName;
  final String? serviceName;
  final String? price;
  final String? paymentMethod;

  const BookingConfirmationDialog({
    super.key,
    required this.date,
    required this.time,
    this.salonName,
    this.serviceName,
    this.price,
    this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    // Format date in German if parseable
    String displayDate = date;
    try {
      final parsed = DateTime.parse(date);
      // A plain "yyyy-MM-dd" is already the salon's calendar day: no timezone shift.
      displayDate = date.length == 10
          ? DateFormat('dd.MM.yyyy').format(parsed)
          : DateConverter.formatDateGerman(parsed);
    } catch (_) {}

    // Format time (ensure 24h format with optional "Uhr")
    String displayTime = time;
    try {
      if (time.contains(':')) {
        final parts = time.split(':');
        if (parts.length >= 2) {
          displayTime =
              "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')} ${'hr'.tr}"
                  .trim();
        }
      }
    } catch (_) {}

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: Colors.green, size: 44),
            ),
            const SizedBox(height: 16),
            CustomText(
              text: "Booking Confirmed!".tr,
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.black,
            ),
            const SizedBox(height: 8),
            CustomText(
              text: "Your appointment has been successfully booked.".tr,
              fontSize: 13,
              color: Colors.grey[600]!,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children: [
                  if (salonName != null && salonName!.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                            text: "Salon".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomText(
                              text: salonName!,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              color: AppColors.black),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (serviceName != null && serviceName!.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                            text: "Service".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomText(
                              text: serviceName!,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              color: AppColors.black),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                          text: "Date".tr,
                          fontSize: 13,
                          color: Colors.grey[600]!),
                      CustomText(
                          text: displayDate,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                          text: "Time".tr,
                          fontSize: 13,
                          color: Colors.grey[600]!),
                      CustomText(
                          text: displayTime,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black),
                    ],
                  ),
                  if (price != null && price!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                            text: "Total".tr,
                            fontSize: 13,
                            color: Colors.grey[600]!),
                        CustomText(
                            text: price!,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryColor),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                          text: "Payment Method".tr,
                          fontSize: 13,
                          color: Colors.grey[600]!),
                      const SizedBox(width: 8),
                      CustomText(
                          text: paymentMethod ?? "Pay on shop".tr,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              title: "View My Bookings".tr,
              isRadius: true,
              onTap: () {
                Get.offAllNamed(AppRoute.homeScreen);
                Get.toNamed(AppRoute.bookingScreen);
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Get.offAllNamed(AppRoute.homeScreen);
              },
              child: CustomText(
                text: "Back to Home".tr,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700]!,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
