import 'package:carenes/app/controller/owner_controller/sales_controller.dart';
import 'package:carenes/app/controller/owner_controller/staff_controller.dart';
import 'package:carenes/app/data/models/sales_model.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/owner_nav_bar/owner_nav_bar.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final SalesController salesController = Get.find<SalesController>();
  final StaffController staffController = Get.find<StaffController>();
  final RxBool showStaffSales = false.obs;
  final RxBool showTimeRangeSales = false.obs;
  final RxString selectedStaffName = "".obs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      salesController.getSales();
    });
  }

  String _getDropdownLabel(String option) {
    switch (option) {
      case 'today':
        return 'Today'.tr;
      case 'last-month':
        return 'Last Month'.tr;
      case 'last-year':
        return 'Last Year'.tr;
      default:
        return option.tr;
    }
  }

  void _resetFilters() {
    salesController.getSales();
    showStaffSales.value = false;
    showTimeRangeSales.value = false;
    selectedStaffName.value = "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF8F9FA),
      bottomNavigationBar: const OwnerNavBar(currentIndex: 2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: CustomText(
          text: AppStrings.sales.tr,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.black,
        ),
        actions: [
          PopupMenuButton<String>(
            color: Colors.white,
            elevation: 3,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r)),
            icon: Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey[100]!),
                ),
                child: Assets.icons.filter.svg(
                  width: 20.r,
                  height: 20.r,
                  colorFilter:
                      const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                ),
              ),
            ),
            itemBuilder: (BuildContext context) => List.generate(
              staffController.myStaffList.length,
              (index) {
                final staff = staffController.myStaffList[index];
                return PopupMenuItem(
                  value: staff.name ?? "",
                  child: CustomText(
                    text: staff.name ?? "Unnamed",
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                  onTap: () {
                    final staffId = staff.id;
                    if (staffId != null) {
                      salesController.getStaffSales(staffId: staffId);
                      showStaffSales.value = true;
                      showTimeRangeSales.value = false;
                      selectedStaffName.value = staff.name ?? "Unnamed";
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
      // pull-to-refresh re-queries latest financial performance and sales numbers
      body: RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: () async {
          await salesController.getSales();
        },
        child: Obx(() {
          final rxRequestStatus = salesController.rxRequestStatus.value;
          final salesData = showTimeRangeSales.value
              ? salesController.salesTimeRange.value
              : showStaffSales.value
                  ? salesController.salesStaffData.value
                  : salesController.salesDataMap.value;

          switch (rxRequestStatus) {
            case Status.loading:
              return const Center(child: CustomLoader());
            case Status.internetError:
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 500.h,
                  child: NoInternetScreen(onTap: salesController.getSales),
                ),
              );
            case Status.error:
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 500.h,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48.r, color: Colors.red[300]),
                        SizedBox(height: 12.h),
                        CustomText(
                          text: "Failed to load sales data.".tr,
                          color: AppColors.bodyGrayMedium,
                          fontSize: 16,
                        ),
                        SizedBox(height: 12.h),
                        ElevatedButton(
                          onPressed: salesController.getSales,
                          child: Text("Retry".tr),
                        )
                      ],
                    ),
                  ),
                ),
              );
            case Status.completed:
              return buildSalesUI(salesData);
          }
        }),
      ),
    );
  }

  Widget buildSalesUI(SalesDataMap salesData) {
    return Column(
      children: [
        // Total Sales Dashboard Card
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.primaryColor.withOpacity(0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.15),
                  blurRadius: 10.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      text: "Total Earnings".tr.toUpperCase(),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    // Dropdown filter overlay
                    Container(
                      height: 36.h,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          dropdownColor: AppColors.primaryColor,
                          value: showTimeRangeSales.value
                              ? salesController.salesTimeRange.value ==
                                      salesData
                                  ? null
                                  : null
                              : null,
                          hint: CustomText(
                            text: showTimeRangeSales.value
                                ? "Filtered".tr
                                : "Select Range".tr,
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white),
                          items: SalesController.dropdownOptions
                              .map((option) => DropdownMenuItem(
                                    value: option,
                                    child: CustomText(
                                      text: _getDropdownLabel(option),
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              salesController.getSalesTimeRange(
                                  timRange: value);
                              showTimeRangeSales.value = true;
                              showStaffSales.value = false;
                              selectedStaffName.value = "";
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                // Recognized Revenue vs Pending Sales (Pay-in-Shop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: DateConverter.formatPrice(
                                (salesData.totalSales ?? 0).toDouble()),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 28,
                          ),
                          CustomText(
                            text: "Recognized Revenue".tr,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.75),
                          ),
                        ],
                      ),
                    ),
                    if (salesData.pendingSales != null &&
                        (salesData.pendingSales ?? 0) > 0) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CustomText(
                              text: DateConverter.formatPrice(
                                  (salesData.pendingSales ?? 0).toDouble()),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 16,
                            ),
                            CustomText(
                              text: "Pending Sales".tr,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 12.h),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: CustomText(
                    text:
                        '${AppStrings.totalService.tr} ${salesData.serviceDetails?.length ?? 0}',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Active Filter chips
        Obx(() {
          if (showStaffSales.value || showTimeRangeSales.value) {
            return Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 12.h),
              child: Row(
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          showStaffSales.value
                              ? Icons.person_outline
                              : Icons.calendar_today_outlined,
                          size: 14.r,
                          color: AppColors.primaryColor,
                        ),
                        SizedBox(width: 6.w),
                        CustomText(
                          text: showStaffSales.value
                              ? "${'Staff'.tr}: ${selectedStaffName.value}"
                              : "Time Range Active".tr,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                        SizedBox(width: 6.w),
                        GestureDetector(
                          onTap: _resetFilters,
                          child: Icon(Icons.close,
                              size: 14.r, color: Colors.grey[600]),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        }),

        // Table Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: CustomText(
                        text: AppStrings.services.tr.toUpperCase(),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bodyGrayMedium,
                        textAlign: TextAlign.start,
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: CustomText(
                          text: AppStrings.bookingCount.tr.toUpperCase(),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.bodyGrayMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: CustomText(
                        text: AppStrings.sales.tr.toUpperCase(),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.bodyGrayMedium,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE9ECEF)),
            ],
          ),
        ),

        // Services Table List
        Expanded(
          child: salesData.serviceDetails == null ||
                  salesData.serviceDetails!.isEmpty
              ? SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 250.h,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bar_chart_outlined,
                              size: 48.r, color: Colors.grey[300]),
                          SizedBox(height: 12.h),
                          CustomText(
                            text: "No sales details available.".tr,
                            color: AppColors.bodyGrayMedium,
                            fontSize: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: salesData.serviceDetails?.length ?? 0,
                  padding: EdgeInsets.only(top: 8.h, bottom: 120.h),
                  itemBuilder: (context, index) {
                    final data = salesData.serviceDetails?[index];
                    return Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 6.h, horizontal: 16.w),
                      child: Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[100]!),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.01),
                              blurRadius: 4.r,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomText(
                                text: data?.serviceName ?? "Unnamed",
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black,
                                textAlign: TextAlign.start,
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(8.r),
                                    border:
                                        Border.all(color: Colors.grey[100]!),
                                  ),
                                  child: CustomText(
                                    text: "${data?.serviceCount ?? 0}",
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.black,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: CustomText(
                                text: DateConverter.formatPrice(
                                    (data?.totalSales ?? 0).toDouble()),
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
