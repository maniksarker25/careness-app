import 'package:carenes/app/controller/owner_controller/dicount_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class DiscountScreen extends StatelessWidget {
  DiscountScreen({super.key});

  final DiscountController discountController = Get.find<DiscountController>();

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: CustomText(
            text: "Delete Discount?".tr,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.black,
          ),
          content: CustomText(
            text:
                "Are you sure you want to delete this discount? This action cannot be undone."
                    .tr,
            fontSize: 14,
            maxLines: 3,
            color: AppColors.secondaryDark,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: CustomText(
                text: "Cancel".tr,
                fontWeight: FontWeight.w600,
                color: AppColors.bodyGrayMedium,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                discountController.discountDelete();
              },
              child: CustomText(
                text: "Delete".tr,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'expired':
        return "Expired".tr;
      case 'scheduled':
        return "Scheduled".tr;
      default:
        return "Active".tr;
    }
  }

  Widget _buildDateDetailTile(
      {required String title, required DateTime? dateString}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: title,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.bodyGrayMedium,
          bottom: 4,
        ),
        CustomText(
          text: dateString != null
              ? DateConverter.formatDate(dateString.toString())
              : "N/A",
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryDark,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: AppColors.white,
          elevation: 0,
          title: CustomText(
            text: AppStrings.discounts.tr,
            fontWeight: FontWeight.w500,
            fontSize: 20,
          ),
          actions: [
            Obx(() =>
                discountController.rxRequestStatus.value == Status.completed
                    ? Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: IconButton(
                          onPressed: () => _showDeleteConfirmation(context),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.warning,
                          ),
                        ),
                      )
                    : const SizedBox.shrink()),
          ],
        ),
        // pull-to-refresh queries latest discounts and promotion status
        body: RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: () async {
            await discountController.getDiscount();
          },
          child: Obx(() {
            switch (discountController.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader(); // Show loading indicator

              case Status.internetError:
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500.h,
                    child: NoInternetScreen(onTap: () {
                      discountController.getDiscount();
                    }),
                  ),
                );

            case Status.error:
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 500.h,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(
                            color: AppColors.chatBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_offer_outlined,
                            size: 64,
                            color: AppColors.bodyGrayMedium,
                          ),
                        ),
                        const Gap(24),
                        CustomText(
                          text: "No Active Discount".tr,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                        const Gap(10),
                        CustomText(
                          text:
                              "You don't have any active discount for your salon. Create one to attract more clients!"
                                  .tr,
                          fontSize: 14,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          color: AppColors.bodyGrayHigh,
                        ),
                        const Gap(32),
                        CustomButton(
                          isRadius: true,
                          title: AppStrings.addDiscount.tr,
                          onTap: () {
                            Get.toNamed(AppRoute.addDiscountScreen);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );

            case Status.completed:
              var data = discountController.discountDataMap.value;
              bool appliesToAll =
                  data.services == null || data.services!.isEmpty;

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // active discount ticket card without redundant title below appbar
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryColor.withOpacity(0.08),
                              AppColors.primaryColor.withOpacity(0.03),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primaryColor.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.primaryColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.local_offer_rounded,
                                    color: AppColors.primaryColor,
                                    size: 24,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: CustomText(
                                    text: _statusLabel(data.scheduleStatus),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const Gap(16),
                            CustomText(
                              text: "${data.discountPercentage}% ${'OFF'.tr}",
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryColor,
                            ),
                            CustomText(
                              text: "Discount Value".tr,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.bodyGrayHigh,
                            ),
                          ],
                        ),
                      ),
                      const Gap(24),

                      // Details Info Section Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: AppColors.gray10,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Validity Dates Header
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  color: AppColors.primaryColor,
                                  size: 18,
                                ),
                                const Gap(8),
                                CustomText(
                                  text: "Validity Period".tr,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                              ],
                            ),
                            const Gap(12),
                            // Date range fields
                            Row(
                              children: [
                                Expanded(
                                  child: _buildDateDetailTile(
                                    title: AppStrings.discountStartDate.tr,
                                    dateString: data.discountStartDate,
                                  ),
                                ),
                                Container(
                                  height: 30,
                                  width: 1,
                                  color: AppColors.gray10,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                ),
                                Expanded(
                                  child: _buildDateDetailTile(
                                    title: AppStrings.discountEndDate.tr,
                                    dateString: data.discountEndDate,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                                height: 32,
                                thickness: 1,
                                color: AppColors.gray10),

                            // Applied services header
                            Row(
                              children: [
                                const Icon(
                                  Icons.layers_outlined,
                                  color: AppColors.primaryColor,
                                  size: 18,
                                ),
                                const Gap(8),
                                CustomText(
                                  text: AppStrings.serviceName.tr,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                              ],
                            ),
                            const Gap(12),

                            // Services list
                            appliesToAll
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor
                                          .withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: AppColors.primaryColor
                                              .withOpacity(0.15)),
                                    ),
                                    child: CustomText(
                                      text: "All Services".tr,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryColor,
                                    ),
                                  )
                                : Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: List.generate(
                                      data.services!.length,
                                      (index) {
                                        final service = data.services![index];
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: AppColors.chatBg,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: AppColors.veryLightGray
                                                  .withOpacity(0.5),
                                              width: 1,
                                            ),
                                          ),
                                          child: CustomText(
                                            text: service.serviceName ?? "",
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.secondaryDark,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ],
                        ),
                      ),
                      const Gap(32),

                      // Edit Button
                      CustomButton(
                        isRadius: true,
                        onTap: () {
                          Get.toNamed(AppRoute.editDiscountScreen);
                        },
                        title: AppStrings.edit.tr,
                      ),
                    ],
                  ),
                ),
              );
          }
        }),
      ),
    );
  }
}
