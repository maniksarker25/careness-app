import 'package:carenes/app/controller/owner_controller/review_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_message_card/custom_message_card.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PayOnShop extends StatefulWidget {
  const PayOnShop({super.key});

  @override
  State<PayOnShop> createState() => _PayOnShopState();
}

class _PayOnShopState extends State<PayOnShop> {
  final ReviewController reviewController = Get.find<ReviewController>();
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.getProfile();
      reviewController.getPayOnShop(); // Fetch data initially
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.payOnShopDetails.tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        switch (reviewController.rxRequestStatus.value) {
          case Status.loading:
            return const CustomLoader(); // Show loading indicator

          case Status.internetError:
            return NoInternetScreen(
              onTap: () => reviewController.getPayOnShop(),
            );

          case Status.error:
            return GeneralErrorScreen(
              onTap: () => reviewController.getPayOnShop(),
            );

          case Status.completed:
            final payOnShopData = reviewController.payOnShopData.value;

            if (payOnShopData.result == null || payOnShopData.result!.isEmpty) {
              return Center(
                child: CustomText(
                  text: AppStrings.noDataAvailable.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  color: AppColors.black,
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await reviewController.getPayOnShop();
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  children: [
                    /// Total Amount Container with explanation of 20% platform commission
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 18.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gray10,
                        borderRadius: BorderRadius.all(Radius.circular(15.r)),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                text: "${'Total Payable Amount'.tr}:",
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: AppColors.black,
                              ),
                              CustomText(
                                // backend summary first; profile value as fallback for older backends
                                text: DateConverter.formatPrice(
                                  payOnShopData.summary?.totalDueAmount ??
                                      (profileController.profileData.value
                                                  .payOnShopChargeDueAmount ??
                                              0.0)
                                          .toDouble(),
                                ),
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: AppColors.primaryColor,
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          // the platform charges a flat fee per pay-in-shop booking (not a percentage)
                          CustomText(
                            text: "Platform fee: @amount per booking paid at the salon."
                                .trParams({
                              'amount': DateConverter.formatPrice(
                                payOnShopData.summary?.chargePerBooking ?? 5.0,
                              ),
                            }),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.bodyGrayMedium,
                            textAlign: TextAlign.start,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),

                    /// Services List
                    Expanded(
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: payOnShopData.result?.length ?? 0,
                        itemBuilder: (context, resultIndex) {
                          final result = payOnShopData.result?[resultIndex];
                          // Format appointment date and time in German 24h format with local timezone conversion
                          final startTimeFormatted = result?.startTime != null
                              ? DateConverter.formatDateTimeGerman(
                                  result!.startTime!)
                              : "N/A";

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ...?result?.services?.map((service) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4.0),
                                  child: CustomMessageCard(
                                    isDate: true,
                                    isImage: false,
                                    image: AppConstants.profileImage,
                                    title: service.serviceId?.serviceName ?? "",
                                    date: DateConverter.formatPrice(
                                      (service.price ?? 0).toDouble(),
                                    ),
                                    // show the walk-in customer's name when the shop entered one
                                    subtitle: () {
                                      final walkInName = result.walkInCustomerName;
                                      return (walkInName != null && walkInName.trim().isNotEmpty)
                                          ? "$startTimeFormatted · ${walkInName.trim()}"
                                          : startTimeFormatted;
                                    }(),
                                  ),
                                );
                              }),
                            ],
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 20.h),

                    /// Pay Now Button
                    CustomButton(
                      isRadius: true,
                      onTap: () {
                        Get.toNamed(AppRoute.paymentScreen);
                      },
                      title: AppStrings.payNow.tr,
                    ),
                  ],
                ),
              ),
            );
        }
      }),
      );
  }
}
