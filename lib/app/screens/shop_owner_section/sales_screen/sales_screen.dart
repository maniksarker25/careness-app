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
      case 'this-week':
        return 'This week'.tr;
      case 'this-month':
        return 'This month'.tr;
      case 'last-month':
        return 'Last Month'.tr;
      case 'this-year':
        return 'This year'.tr;
      case 'last-year':
        return 'Last Year'.tr;
      default:
        return option.tr;
    }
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
          await salesController.reload();
        },
        child: Obx(() {
          final rxRequestStatus = salesController.rxRequestStatus.value;
          final salesData = salesController.salesDataMap.value;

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
    final realisedDetails = salesData.serviceDetails ?? [];
    final scheduledDetails = salesData.scheduledServiceDetails;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 120.h),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 8.h),
          child: _buildPeriodSelector(),
        ),
        Padding(
          padding: EdgeInsets.all(16.w),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildRevenueCard(
                    title: "Recognised revenue".tr,
                    amount: salesData.realisedTotal,
                    bookingCount: salesData.realisedBookingCount,
                    primary: true,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: _buildRevenueCard(
                    title: "Scheduled revenue".tr,
                    amount: salesData.scheduled?.total ?? 0,
                    bookingCount: salesData.scheduled?.bookingCount ?? 0,
                    primary: false,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (salesData.recognised != null)
          _buildReconciliation(salesData.recognised!),
        _buildFilterChips(),
        _buildTableHeader(),
        if (realisedDetails.isEmpty && scheduledDetails.isEmpty)
          SizedBox(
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
        if (realisedDetails.isNotEmpty) ...[
          _buildSectionTitle("Recognised revenue".tr),
          ...realisedDetails.map(_buildServiceRow),
        ],
        if (scheduledDetails.isNotEmpty) ...[
          _buildSectionTitle("Scheduled revenue".tr),
          ...scheduledDetails.map(_buildServiceRow),
        ],
      ],
    );
  }

  Widget _buildPeriodSelector() {
    final period = salesController.selectedPeriod.value;
    return Container(
      height: 44.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          dropdownColor: Colors.white,
          value: period,
          hint: CustomText(
            text: "All time".tr,
            color: AppColors.black,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.start,
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.black),
          selectedItemBuilder: (_) => SalesController.dropdownOptions
              .map((o) => Align(
                    alignment: Alignment.centerLeft,
                    child: CustomText(
                      text: _getDropdownLabel(o),
                      color: AppColors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ))
              .toList(),
          items: SalesController.dropdownOptions
              .map((option) => DropdownMenuItem(
                    value: option,
                    child: CustomText(
                      text: _getDropdownLabel(option),
                      color: AppColors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              salesController.getSalesTimeRange(timRange: value);
            }
          },
        ),
      ),
    );
  }

  /// Q5: how the recognised revenue is made up, platform fee as its own line.
  Widget _buildReconciliation(RecognisedRevenue r) {
    Widget line(String label, String value,
            {bool bold = false, Color? color}) =>
        Padding(
          padding: EdgeInsets.symmetric(vertical: 3.h),
          child: Row(
            children: [
              Expanded(
                child: CustomText(
                  text: label,
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                  color: color ?? AppColors.black,
                  textAlign: TextAlign.start,
                ),
              ),
              CustomText(
                text: value,
                fontSize: 13,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: color ?? AppColors.black,
              ),
            ],
          ),
        );
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          children: [
            if (r.refunds > 0) ...[
              line("Completed appointments".tr,
                  DateConverter.formatPrice(r.gross.toDouble())),
              line("Refunds".tr,
                  "− ${DateConverter.formatPrice(r.refunds.toDouble())}"),
              Divider(height: 12.h),
            ],
            line("Recognised revenue".tr,
                DateConverter.formatPrice(r.total.toDouble()),
                bold: true),
            line("Platform fees".tr,
                DateConverter.formatPrice(r.platformFee.toDouble()),
                color: AppColors.bodyGrayMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard({
    required String title,
    required num amount,
    required int bookingCount,
    required bool primary,
  }) {
    final fg = primary ? Colors.white : AppColors.black;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: primary
            ? LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.primaryColor.withOpacity(0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: primary ? null : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: primary ? null : Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: (primary ? AppColors.primaryColor : Colors.black)
                .withOpacity(0.08),
            blurRadius: 10.r,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: fg.withOpacity(0.8),
            textAlign: TextAlign.start,
          ),
          SizedBox(height: 8.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: CustomText(
              text: DateConverter.formatPrice(amount.toDouble()),
              fontWeight: FontWeight.bold,
              color: fg,
              fontSize: 22,
            ),
          ),
          SizedBox(height: 8.h),
          CustomText(
            text: "${"Bookings".tr}: $bookingCount",
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: fg.withOpacity(0.8),
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final period = salesController.selectedPeriod.value;
    final hasStaff = salesController.selectedStaffId.value != null;
    if (period == null && !hasStaff) return const SizedBox.shrink();

    Widget chip(IconData icon, String label, VoidCallback onClear) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.r, color: AppColors.primaryColor),
            SizedBox(width: 6.w),
            CustomText(
              text: label,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
            SizedBox(width: 6.w),
            GestureDetector(
              onTap: onClear,
              child: Icon(Icons.close, size: 14.r, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 12.h),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          if (period != null)
            chip(Icons.calendar_today_outlined, _getDropdownLabel(period),
                salesController.clearPeriod),
          if (hasStaff)
            chip(Icons.person_outline,
                "${'Staff'.tr}: ${selectedStaffName.value}", () {
              selectedStaffName.value = "";
              salesController.clearStaff();
            }),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    Widget head(String text, TextAlign align) => CustomText(
          text: text.toUpperCase(),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.bodyGrayMedium,
          textAlign: align,
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
            child: Row(
              children: [
                Expanded(
                    flex: 2,
                    child: head(AppStrings.services.tr, TextAlign.start)),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: head(AppStrings.bookingCount.tr, TextAlign.center),
                  ),
                ),
                Expanded(child: head(AppStrings.sales.tr, TextAlign.end)),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE9ECEF)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
      child: CustomText(
        text: title,
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryColor,
        textAlign: TextAlign.start,
      ),
    );
  }

  Widget _buildServiceRow(ServiceDetail data) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[100]!),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: CustomText(
                text: data.serviceName ?? "Unnamed",
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
                textAlign: TextAlign.start,
              ),
            ),
            Expanded(
              child: Center(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey[100]!),
                  ),
                  child: CustomText(
                    text: "${data.serviceCount ?? 0}",
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
            Expanded(
              child: CustomText(
                text: DateConverter.formatPrice((data.totalSales ?? 0).toDouble()),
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
  }
}
