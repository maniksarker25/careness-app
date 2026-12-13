import 'package:carenes/app/global/helper/rating_text.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/controller/user_controller/user_shop_booking_controller.dart';
import 'package:carenes/app/data/models/user/single_shop_model.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/controller/info_controller.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class UserSummeryScreen extends StatelessWidget {
  UserSummeryScreen({super.key});

  final UserShopBookingController userShopBookingController =
      Get.find<UserShopBookingController>();
  // tracks whether the user accepted the terms and conditions on this summary screen
  final RxBool isTermsAgreed = false.obs;
  // § 356 (5) BGB withdrawal declaration (CR-05), unticked by default
  final RxBool isWithdrawalWaived = false.obs;
  // highlights the consent box after a tap on the disabled booking button
  final RxBool showTermsError = false.obs;
  final GlobalKey _termsKey = GlobalKey();
  // chosen payment method: 'online' or 'shop'; null until the customer picks one
  final RxnString selectedPayment = RxnString();
  // highlights the payment card after a tap on the button without a selection
  final RxBool showPaymentError = false.obs;
  final GlobalKey _paymentKey = GlobalKey();

  // version of the terms the customer accepted: the date the terms document
  // was last updated, when the app has already loaded it
  String? _termsVersion() {
    try {
      if (Get.isRegistered<InfoController>()) {
        final updatedAt = Get.find<InfoController>().termsData.value.updatedAt;
        if (updatedAt != null) {
          return DateFormat('yyyy-MM-dd').format(updatedAt.toLocal());
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments as Map<String, dynamic>;

    final String? staffId = arguments["staffId"];
    final String? staffName = arguments["staffName"];
    final String? staffImage = arguments["staffImage"];
    final dynamic totalRating = arguments["totalRating"];
    final dynamic totalRatingCount = arguments["totalRatingCount"];
    final String? date = arguments["date"];
    final String? time = arguments["time"];
    final Set<String> serviceId = Set<String>.from(arguments["serviceId"]);
    final dynamic shopId = arguments["shopId"];

    final locale = Get.locale?.toString() ?? 'de_DE';

    // Parse the date to display it beautifully (e.g. Samstag, 20. Juni 2026)
    DateTime? parsedDate;
    try {
      if (date != null) {
        parsedDate = DateTime.parse(date);
      }
    } catch (_) {}

    // online payment is not offered inside the 2 hour window (checked
    // server-side as well); pay at the salon stays possible
    bool onlineTooSoon = false;
    try {
      if (parsedDate != null && time != null) {
        final parts = time.split(':');
        final slot = DateTime(parsedDate.year, parsedDate.month,
            parsedDate.day, int.parse(parts[0]), int.parse(parts[1]));
        onlineTooSoon = slot
                .difference(DateConverter.toSalonTime(DateTime.now()))
                .inMinutes <
            120;
      }
    } catch (_) {}

    // the withdrawal declaration is needed when the appointment lies inside
    // the 14-day withdrawal period (practically every booking)
    bool insideWithdrawalPeriod = true;
    if (parsedDate != null) {
      final today = DateConverter.toSalonTime(DateTime.now());
      insideWithdrawalPeriod = parsedDate
              .difference(DateTime(today.year, today.month, today.day))
              .inDays <
          14;
    }
    userShopBookingController.loadCheckoutLegalTexts();

    final formattedDate = parsedDate != null
        ? DateFormat('EEEE, dd. MMMM yyyy', locale).format(parsedDate)
        : date ?? "No Date Selected".tr;

    String formattedTime = "";
    if (time != null && time.trim().isNotEmpty) {
      String trimmedTime = time.trim();
      try {
        if (trimmedTime.contains('T')) {
          final parsedTime = DateTime.parse(trimmedTime);
          trimmedTime = DateFormat('HH:mm').format(DateConverter.toSalonTime(parsedTime));
        } else {
          final parts = trimmedTime.split(':');
          if (parts.length >= 2) {
            trimmedTime =
                "${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}";
          }
        }
      } catch (_) {}

      final uhr = 'hr'.tr.trim();
      formattedTime = uhr.isNotEmpty ? "$trimmedTime $uhr" : trimmedTime;
    } else {
      formattedTime = "No Time Selected".tr;
    }

    // Fetch the selected services' details
    final selectedServices = <Service>[];
    final SavedController savedController = Get.find<SavedController>();
    final categories = savedController.singleShopData.value.categories;
    if (categories != null) {
      for (var category in categories) {
        if (category.services != null) {
          for (var service in category.services!) {
            if (serviceId.contains(service.id)) {
              selectedServices.add(service);
            }
          }
        }
      }
    }

    double totalPrice = 0.0;
    int totalDuration = 0;
    for (var service in selectedServices) {
      final double servicePrice = service.discountPrice != null &&
              service.discountPrice! < (service.price ?? 0)
          ? service.discountPrice!.toDouble()
          : (service.price ?? 0).toDouble();
      totalPrice += servicePrice;
      totalDuration += service.durationMinutes ?? 0;
    }

    final DateTime? compactParsed = parsedDate;
    final String compactDate = compactParsed != null
        ? DateFormat('EEE, dd.MM.yyyy', locale).format(compactParsed)
        : (date ?? "No Date Selected".tr);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      /// ====================== Summary AppBar ====================
      appBar: CustomAppBar(
        appBarContent: AppStrings.summary.tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        // the payment-method card flags a missing selection after a tap on the button
        final bool paymentMissing =
            showPaymentError.value && selectedPayment.value == null;
        final bool isSubmitting = userShopBookingController.isSelfBooking.value ||
            userShopBookingController.isStripeBooking.value;
        final bool needsWaiver = insideWithdrawalPeriod;
        final bool canBook = isTermsAgreed.value &&
            selectedPayment.value != null &&
            (!needsWaiver || isWithdrawalWaived.value);
        final String withdrawalNotice =
            userShopBookingController.withdrawalNotice.value;
        final shop = savedController.singleShopData.value;
        final String ownerName = [shop.ownerFirstName, shop.ownerLastName]
            .where((p) => p != null && p.trim().isNotEmpty)
            .join(' ');
        final String compactServices =
            selectedServices.map((s) => s.serviceName ?? "").join(", ");
        final String compactTime = (time != null && time.trim().isNotEmpty)
            ? formattedTime
            : "No Time Selected".tr;
        final String selectedPaymentLabel = selectedPayment.value == 'online'
            ? "Online payment".tr
            : selectedPayment.value == 'shop'
                ? "Pay on shop".tr
                : "-";

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Review & Confirm Section Heading
                CustomText(
                  text: AppStrings.reviewAndConfirm.tr,
                  color: AppColors.black,
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  textAlign: TextAlign.start,
                ),
                SizedBox(height: 16.h),

                /// Contract partner: the salon, Carenes only brokers (Art. 246a EGBGB)
                _card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Your contract partner".tr,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.bodyGrayMedium,
                        textAlign: TextAlign.start,
                      ),
                      SizedBox(height: 2.h),
                      CustomText(
                        text: shop.shopName ?? "",
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.black,
                        textAlign: TextAlign.start,
                        maxLines: 2,
                      ),
                      if ((shop.address ?? "").trim().isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        CustomText(
                          text: shop.address!.trim(),
                          fontSize: 13,
                          color: AppColors.black,
                          textAlign: TextAlign.start,
                          maxLines: 3,
                        ),
                      ],
                      if (ownerName.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        CustomText(
                          text: "Owner: @name".trParams({'name': ownerName}),
                          fontSize: 13,
                          color: AppColors.black,
                          textAlign: TextAlign.start,
                          maxLines: 2,
                        ),
                      ],
                      SizedBox(height: 6.h),
                      CustomText(
                        text:
                            "Carenes brokers this booking and does not itself become a contract partner."
                                .tr,
                        fontSize: 12,
                        color: AppColors.bodyGrayMedium,
                        textAlign: TextAlign.start,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                /// Staff Details Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.grey[200]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(2.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.2),
                            width: 2.w,
                          ),
                        ),
                        child: ClipOval(
                          child: CustomNetworkImage(
                            border: Border.all(color: Colors.transparent),
                            boxShape: BoxShape.circle,
                            imageUrl: (staffImage != null &&
                                    staffImage.trim().isNotEmpty)
                                ? "${ApiUrl.networkUrl}$staffImage"
                                : "https://ui-avatars.com/api/?name=${staffName ?? 'S'}&color=fff&background=random",
                            height: 54.r,
                            width: 54.r,
                          ),
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: staffName ?? "Unknown Staff".tr,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black,
                              textAlign: TextAlign.start,
                            ),
                            SizedBox(height: 4.h),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12.r)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 14.r,
                                  ),
                                  SizedBox(width: 4.w),
                                  CustomText(
                                    text: RatingText.format(
                                        totalRating, totalRatingCount),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.amber[800]!,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                /// Date & Time Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.grey[200]!),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10.r,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.r),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor
                                  .withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.calendar_today_outlined,
                              color: AppColors.primaryColor,
                              size: 18.r,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Date".tr,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.bodyGrayMedium,
                                  textAlign: TextAlign.start,
                                ),
                                SizedBox(height: 2.h),
                                CustomText(
                                  text: formattedDate,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Divider(color: Colors.grey[100]),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8.r),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor
                                  .withValues(alpha: 0.05),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.access_time_rounded,
                              color: AppColors.primaryColor,
                              size: 18.r,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Time".tr,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.bodyGrayMedium,
                                  textAlign: TextAlign.start,
                                ),
                                SizedBox(height: 2.h),
                                CustomText(
                                  text: formattedTime,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.black,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),

                /// Selected Services Summary Card
                if (selectedServices.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Colors.grey[200]!),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10.r,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Selected Services".tr,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                          textAlign: TextAlign.start,
                        ),
                        SizedBox(height: 16.h),
                        ...selectedServices.map((service) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: service.serviceName ?? "",
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.black,
                                        textAlign: TextAlign.start,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 2.h),
                                      CustomText(
                                        text:
                                            "${service.durationMinutes ?? 0} ${'Min'.tr}",
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.bodyGrayMedium,
                                        textAlign: TextAlign.start,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 16.w),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (service.discountPrice != null &&
                                        service.discountPrice! <
                                            (service.price ?? 0))
                                      Text(
                                        DateConverter.formatPrice(
                                            (service.price ?? 0).toDouble()),
                                        style: TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          fontSize: 11.sp,
                                          color: AppColors.bodyGrayMedium,
                                        ),
                                      ),
                                    CustomText(
                                      text: DateConverter.formatPrice(
                                          (service.discountPrice != null &&
                                                      service.discountPrice! <
                                                          (service.price ?? 0)
                                                  ? service.discountPrice!
                                                  : service.price ?? 0)
                                              .toDouble()),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.black,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          child: Divider(color: Colors.grey[100]),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomText(
                                  text: "Total price".tr,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryColor,
                                  textAlign: TextAlign.start,
                                ),
                                SizedBox(height: 2.h),
                                CustomText(
                                  text: "$totalDuration ${'Min'.tr}",
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.bodyGrayMedium,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                            CustomText(
                              text: DateConverter.formatPrice(totalPrice),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryColor,
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        CustomText(
                          text:
                              "incl. 19 % VAT. No further costs are incurred."
                                  .tr,
                          fontSize: 12,
                          color: AppColors.bodyGrayMedium,
                          textAlign: TextAlign.start,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],

                    // payment method selection (radio options)
                    Container(
                      key: _paymentKey,
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: paymentMissing
                              ? Colors.red
                              : Colors.grey[200]!,
                          width: paymentMissing ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Payment Method".tr,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 8.h),
                          _paymentOption(
                            value: 'online',
                            title: "Online payment".tr,
                            subtitle: onlineTooSoon
                                ? "Online payment is only available for appointments at least 2 hours from now."
                                    .tr
                                : "Pay with Credit or Debit card".tr,
                            icon: Icons.credit_card_rounded,
                            enabled: !onlineTooSoon,
                          ),
                          _paymentOption(
                            value: 'shop',
                            title: "Pay on shop".tr,
                            subtitle:
                                "Complete booking now & pay at the salon".tr,
                            icon: Icons.storefront_outlined,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // cancellation rule of this booking (CR-03)
                    _notice(
                      heading: "Cancellation and changes".tr,
                      text: selectedPayment.value == 'shop'
                          ? "You can cancel this appointment free of charge at any time. Rescheduling is possible up to 2 hours before the start."
                              .tr
                          : selectedPayment.value == 'online'
                              ? "Cancellation and rescheduling are possible up to 2 hours before the start."
                                  .tr
                              : "Pay at the salon: free cancellation at any time. Online payment: cancellation up to 2 hours before the start. Rescheduling is possible up to 2 hours before the start."
                                  .tr,
                      background: const Color(0xFFFFF8E1),
                      border: const Color(0xFFFFE082),
                    ),

                    // withdrawal notice supplied by the client; hidden until available
                    if (withdrawalNotice.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      _notice(
                        heading: "Right of withdrawal".tr,
                        text: withdrawalNotice,
                        background: const Color(0xFFF6F7F7),
                        border: Colors.grey[300]!,
                      ),
                    ],
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
            ),

            // sticky order panel: summary, consent and the order button stay
            // together on screen (§ 312j BGB)
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12.r,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: compactServices,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              CustomText(
                                text: "$compactDate · $compactTime",
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.bodyGrayMedium,
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 2.h),
                              CustomText(
                                text:
                                    "${"Payment".tr}: $selectedPaymentLabel",
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.bodyGrayMedium,
                                textAlign: TextAlign.start,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CustomText(
                              text: DateConverter.formatPrice(totalPrice),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryColor,
                            ),
                            CustomText(
                              text: "Total price".tr,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppColors.bodyGrayMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    CustomText(
                      text: "incl. 19 % VAT. No further costs are incurred.".tr,
                      fontSize: 11,
                      color: AppColors.bodyGrayMedium,
                      textAlign: TextAlign.start,
                      maxLines: 2,
                    ),
                    SizedBox(height: 8.h),

                    // § 356 (5) BGB declaration, only while the appointment is
                    // inside the withdrawal period; both payment methods (CR-05)
                    if (needsWaiver) ...[
                      _consentBox(
                        value: isWithdrawalWaived.value,
                        highlight:
                            showTermsError.value && !isWithdrawalWaived.value,
                        onChanged: (v) => isWithdrawalWaived.value = v,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.black,
                            height: 1.3,
                          ),
                          children: [
                            TextSpan(
                                text:
                                    "I expressly request that the salon begins the service before the withdrawal period ends. I am aware that my right of withdrawal expires once the service has been fully performed."
                                        .tr),
                            if (withdrawalNotice.isNotEmpty) ...[
                              const TextSpan(text: " "),
                              TextSpan(
                                text: "More".tr,
                                style: const TextStyle(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => _showWithdrawalNotice(
                                      withdrawalNotice),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 6.h),
                    ],

                    // terms and conditions consent linking to the full terms screen
                    Container(
                      key: _termsKey,
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: showTermsError.value && !isTermsAgreed.value
                              ? Colors.red
                              : Colors.grey[200]!,
                          width: showTermsError.value && !isTermsAgreed.value
                              ? 1.5
                              : 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: isTermsAgreed.value,
                            checkColor: AppColors.white,
                            activeColor: AppColors.primaryColor,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            onChanged: (value) {
                              isTermsAgreed.value = value ?? false;
                              if (isTermsAgreed.value) {
                                showTermsError.value = false;
                              }
                            },
                          ),
                          SizedBox(width: 4.w),
                          // "I have read and accept the [terms] and the [privacy policy]."
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.black,
                                  height: 1.3,
                                ),
                                children: [
                                  TextSpan(
                                      text: "I have read and accept the".tr),
                                  const TextSpan(text: " "),
                                  TextSpan(
                                    text: "Terms (AGB)".tr,
                                    style: const TextStyle(
                                      color: AppColors.primaryColor,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () =>
                                          Get.toNamed(AppRoute.termsScreen),
                                  ),
                                  const TextSpan(text: " "),
                                  TextSpan(text: "and the".tr),
                                  const TextSpan(text: " "),
                                  TextSpan(
                                    text: "Privacy notice".tr,
                                    style: const TextStyle(
                                      color: AppColors.primaryColor,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () =>
                                          Get.toNamed(AppRoute.privacyScreen),
                                  ),
                                  TextSpan(text: "terms consent suffix".tr),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),

                    // statutory booking action button required by § 312j(3) and (4) BGB
                    SizedBox(
                      width: double.infinity,
                      child: isSubmitting
                          ? const Center(child: CustomLoader())
                          : CustomButton(
                              title: AppStrings.bookWithObligationToPay.tr,
                              isRadius: true,
                              fillColor: canBook
                                  ? AppColors.primaryColor
                                  : Colors.grey.shade400,
                              onTap: () {
                                // Validation
                                if (staffId == null ||
                                    date == null ||
                                    time == null) {
                                  toastMessage(
                                      message:
                                          "Please ensure all selections are complete."
                                              .tr);
                                  return;
                                }

                                // block booking until a payment method is chosen
                                if (selectedPayment.value == null) {
                                  showPaymentError.value = true;
                                  final ctx = _paymentKey.currentContext;
                                  if (ctx != null) {
                                    Scrollable.ensureVisible(ctx,
                                        duration:
                                            const Duration(milliseconds: 300));
                                  }
                                  toastMessage(
                                    message:
                                        "Please choose a payment method.".tr,
                                  );
                                  return;
                                }

                                // block booking until both declarations are ticked
                                if (needsWaiver && !isWithdrawalWaived.value) {
                                  showTermsError.value = true;
                                  toastMessage(
                                    message:
                                        "Please confirm the declaration on the right of withdrawal."
                                            .tr,
                                  );
                                  return;
                                }
                                if (!isTermsAgreed.value) {
                                  showTermsError.value = true;
                                  toastMessage(
                                    message:
                                        'Please accept the terms and conditions and the privacy policy.'
                                            .tr,
                                  );
                                  return;
                                }

                                // record the acceptance; it is sent with the booking request
                                userShopBookingController
                                    .hasAcceptedTerms.value = true;
                                userShopBookingController
                                    .acceptedTermsVersion = _termsVersion();
                                userShopBookingController.hasWaivedWithdrawal =
                                    needsWaiver && isWithdrawalWaived.value;

                                // Set booking preview data for confirmation dialog
                                userShopBookingController
                                        .selectedShopName.value =
                                    savedController
                                            .singleShopData.value.shopName ??
                                        "";
                                userShopBookingController
                                    .selectedServiceNames.value = compactServices;
                                userShopBookingController
                                    .selectedTotalPrice.value = totalPrice;

                                if (selectedPayment.value == 'online') {
                                  userShopBookingController.createStripeBooking(
                                    staffId,
                                    serviceId,
                                    shopId,
                                  );
                                } else {
                                  userShopBookingController.createUserBooking(
                                    staffId,
                                    serviceId,
                                    shopId,
                                    "pay-on-shop",
                                  );
                                }
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: child,
      );

  Widget _notice({
    required String heading,
    required String text,
    required Color background,
    required Color border,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: heading,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
              textAlign: TextAlign.start,
            ),
            SizedBox(height: 4.h),
            CustomText(
              text: text,
              fontSize: 12,
              color: AppColors.black,
              textAlign: TextAlign.start,
              maxLines: 40,
            ),
          ],
        ),
      );

  Widget _consentBox({
    required bool value,
    required bool highlight,
    required ValueChanged<bool> onChanged,
    required TextSpan text,
  }) =>
      Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: highlight ? Colors.red : Colors.grey[200]!,
            width: highlight ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              checkColor: AppColors.white,
              activeColor: AppColors.primaryColor,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: (v) => onChanged(v ?? false),
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: Text.rich(text),
              ),
            ),
          ],
        ),
      );

  void _showWithdrawalNotice(String text) {
    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: EdgeInsets.all(16.w),
          constraints: BoxConstraints(maxHeight: Get.height * 0.8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: "Right of withdrawal".tr,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
              SizedBox(height: 12.h),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(text,
                      style: TextStyle(fontSize: 13.sp, height: 1.4)),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  // single radio row of the payment-method selection
  Widget _paymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    bool enabled = true,
  }) {
    final bool selected = enabled && selectedPayment.value == value;
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: enabled
          ? () {
              selectedPayment.value = value;
              showPaymentError.value = false;
            }
          : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.primaryColor : Colors.grey,
              size: 22.r,
            ),
            SizedBox(width: 12.w),
            Icon(icon, color: AppColors.primaryColor, size: 24.r),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: title,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                    textAlign: TextAlign.start,
                  ),
                  SizedBox(height: 2.h),
                  CustomText(
                    text: subtitle,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.bodyGrayMedium,
                    textAlign: TextAlign.start,
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
