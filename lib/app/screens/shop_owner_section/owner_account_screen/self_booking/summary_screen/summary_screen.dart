import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/controller/owner_controller/self_booking_controller.dart';
import 'package:carenes/app/data/models/service_model.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SummaryScreen extends StatelessWidget {
  SummaryScreen({super.key});

  final SelfBookingController selfBookingController =
      Get.find<SelfBookingController>();

  @override
  Widget build(BuildContext context) {
    // Receive arguments from the previous screen
    final arguments = Get.arguments as Map<String, dynamic>;

    final String? staffId = arguments["staffId"];
    final String staffName = arguments["staffName"];
    final String? staffImage = arguments["staffImage"];
    final String? rating = arguments["rating"];
    // only display rating badge if the staff member has received actual reviews (> 0)
    final double? parsedRating = rating != null
        ? double.tryParse(rating.trim().replaceAll(',', '.'))
        : null;
    final bool hasValidRating = parsedRating != null && parsedRating > 0;
    final String? date = arguments["date"];
    final String? time = arguments["time"];
    final Set<String> serviceIds = Set<String>.from(arguments["serviceId"]);
    final dynamic shopId = arguments["shopId"];

    final locale = Get.locale?.toString() ?? 'de_DE';

    // Parse the date to display it beautifully (e.g. Samstag, 20. Juni 2026)
    DateTime? parsedDate;
    try {
      if (date != null) {
        parsedDate = DateTime.parse(date);
      }
    } catch (_) {}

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

    // Fetch selected services from OwnerServiceController
    final selectedServices = <Service>[];
    final OwnerServiceController ownerServiceController =
        Get.find<OwnerServiceController>();
    final categories = ownerServiceController.myServiceList;
    if (categories.isNotEmpty) {
      for (var category in categories) {
        if (category.services != null) {
          for (var service in category.services!) {
            if (serviceIds.contains(service.id)) {
              selectedServices.add(service);
            }
          }
        }
      }
    }

    double totalPrice = 0.0;
    int totalDuration = 0;
    for (var service in selectedServices) {
      totalPrice += (service.price ?? 0).toDouble();
      totalDuration += service.durationMinutes ?? 0;
    }

    return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),

        /// ====================== Summary AppBar ====================
        appBar: CustomAppBar(
          appBarContent: AppStrings.summary.tr,
          iconData: Icons.arrow_back,
        ),
        body: Obx(() {
          return Padding(
            padding: EdgeInsets.all(16.w),
            child: SingleChildScrollView(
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
                              color: AppColors.primaryColor.withValues(alpha: 0.2),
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
                                  : "https://ui-avatars.com/api/?name=$staffName&color=fff&background=random",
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
                                text: staffName,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                                textAlign: TextAlign.start,
                              ),
                              if (hasValidRating) ...[
                                SizedBox(height: 4.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                      color:
                                          Colors.amber.withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(12.r)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 14,
                                      ),
                                      SizedBox(width: 4.w),
                                      CustomText(
                                        text: parsedRating.toStringAsFixed(1),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.amber[800]!,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
                                color: AppColors.primaryColor.withValues(alpha: 0.05),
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
                                color: AppColors.primaryColor.withValues(alpha: 0.05),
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

                  // walk-in customer details card allows the shop owner to record customer identity and notes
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
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.r),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withValues(alpha: 0.05),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: AppColors.primaryColor,
                                size: 18.r,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: CustomText(
                                text: "Customer Information".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.black,
                                textAlign: TextAlign.start,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),
                        _requiredLabel("Customer Name".tr),
                        SizedBox(height: 6.h),
                        CustomTextField(
                          textEditingController:
                              selfBookingController.customerNameController,
                          hintText: "Customer Name (e.g. John Doe)".tr,
                          // backend limit for walkInCustomerName
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(100),
                          ],
                          fieldBorderColor: Colors.grey[300]!,
                          fillColor: const Color(0xFFF9FAFB),
                          fieldBorderRadius: 10.r,
                        ),
                        SizedBox(height: 12.h),
                        _requiredLabel("Phone Number".tr),
                        SizedBox(height: 6.h),
                        CustomTextField(
                          textEditingController:
                              selfBookingController.customerPhoneController,
                          hintText: "Phone number".tr,
                          keyboardType: TextInputType.phone,
                          // backend limit for walkInCustomerPhone
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(30),
                          ],
                          fieldBorderColor: Colors.grey[300]!,
                          fillColor: const Color(0xFFF9FAFB),
                          fieldBorderRadius: 10.r,
                        ),
                        SizedBox(height: 12.h),
                        _plainLabel("E-mail (optional)".tr),
                        SizedBox(height: 6.h),
                        CustomTextField(
                          textEditingController:
                              selfBookingController.customerEmailController,
                          hintText: "For a notice if the appointment is cancelled".tr,
                          keyboardType: TextInputType.emailAddress,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(254),
                          ],
                          fieldBorderColor: Colors.grey[300]!,
                          fillColor: const Color(0xFFF9FAFB),
                          fieldBorderRadius: 10.r,
                        ),
                        SizedBox(height: 12.h),
                        _plainLabel("Notes".tr),
                        SizedBox(height: 6.h),
                        CustomTextField(
                          textEditingController:
                              selfBookingController.customerNotesController,
                          hintText: "Notes / Details".tr,
                          maxLines: 2,
                          fieldBorderColor: Colors.grey[300]!,
                          fillColor: const Color(0xFFF9FAFB),
                          fieldBorderRadius: 10.r,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                  CustomText(
                                    // format individual service price using German/European currency conventions
                                    text: DateConverter.formatPrice(
                                      (service.price ?? 0).toDouble(),
                                    ),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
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
                                    text: "Total".tr,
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
                                // format total booking sum adhering to European currency formatting
                                text: DateConverter.formatPrice(totalPrice),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],

                  /// =================== Confirm Button ===================
                  SizedBox(
                    width: double.infinity,
                    child: selfBookingController.isSelfBooking.value
                        ? const CustomLoader()
                        : CustomButton(
                            // comply with § 312j(3) BGB requiring clear formulation of payment obligation
                            title: AppStrings.bookWithObligationToPay.tr,
                            isRadius: true,
                            onTap: () {
                              if (staffId == null ||
                                  date == null ||
                                  time == null) {
                                toastMessage(
                                  message:
                                      "Please ensure all selections are complete."
                                          .tr,
                                );
                                return;
                              }
                              // walk-in name and phone are mandatory, notes are optional
                              if (selfBookingController.customerNameController.text.trim().isEmpty ||
                                  selfBookingController.customerPhoneController.text.trim().isEmpty) {
                                toastMessage(
                                  message:
                                      "Please enter the customer's name and phone number."
                                          .tr,
                                );
                                return;
                              }
                              // submit self booking with complete customer attribution and summary context
                              selfBookingController.createSelfBooking(
                                staffId,
                                serviceIds,
                                shopId.toString(),
                                "pay-on-shop",
                                staffName: staffName,
                                formattedDate: formattedDate,
                                formattedTime: formattedTime,
                                serviceNames: selectedServices
                                    .map((service) => service.serviceName ?? "")
                                    .where((name) => name.isNotEmpty)
                                    .toList(),
                                totalPrice: totalPrice,
                              );
                            },
                          ),
                  ),
                  SizedBox(height: kBottomNavigationBarHeight.h),
                ],
              ),
            ),
          );
        }),
      );
  }

  /// Field label with a red asterisk marking it as required
  Widget _plainLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.w,
        fontWeight: FontWeight.w500,
        color: AppColors.bodyGrayHigh,
      ),
    );
  }

  Widget _requiredLabel(String text) {
    return Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 12.w,
          fontWeight: FontWeight.w500,
          color: AppColors.bodyGrayHigh,
        ),
        children: const [
          TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
