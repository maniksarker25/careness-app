import 'package:carenes/app/controller/owner_controller/dicount_controller.dart';
import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/discount_screen/discount_field_error.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class EditDiscountScreen extends StatefulWidget {
  const EditDiscountScreen({super.key});

  @override
  State<EditDiscountScreen> createState() => _DiscountScreenState();
}

class _DiscountScreenState extends State<EditDiscountScreen> {
  final DiscountController discountController = Get.find<DiscountController>();
  final OwnerServiceController ownerServiceController =
      Get.find<OwnerServiceController>();

  @override
  void initState() {
    super.initState();
    _prefillData();
  }

  void _prefillData() {
    final data = discountController.discountDataMap.value;

    discountController.clearErrors();
    // Prefill text fields
    discountController.discountPercentageController.text =
        data.discountPercentage?.toString() ?? '';
    discountController.startDateController.text =
        data.discountStartDate == null
            ? ''
            : DiscountController.formatDisplayDate(data.discountStartDate!);
    discountController.endController.text = data.discountEndDate == null
        ? ''
        : DiscountController.formatDisplayDate(data.discountEndDate!);

    // Prefill service dropdown
    final dynamic services = data.services;
    if (services is String && services == "all-services") {
      discountController.selectedServiceId = "all-services";
      discountController.isAllSelected = true;
      discountController.serviceController.text = "all-services";
    } else if (services is List && services.isNotEmpty) {
      final firstService = services.first;
      final String serviceId = firstService is String
          ? firstService
          : (firstService.id ?? '').toString();
      discountController.selectedServiceId = serviceId;
      discountController.isAllSelected = false;
      discountController.serviceController.text = serviceId;
    } else {
      discountController.selectedServiceId = '';
      discountController.isAllSelected = false;
      discountController.serviceController.clear();
    }
  }

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      String formattedDate = DiscountController.formatPickedDate(pickedDate);
      setState(() {
        controller.text = formattedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.discounts.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Obx(() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // start form fields directly below appbar without redundant title heading
                const SizedBox(height: 16),
                CustomFromCard(
                  hinText: AppStrings.discountPercentage.tr,
                  title: AppStrings.discountPercentage.tr,
                  controller: discountController.discountPercentageController,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Discount Percentage is required.".tr;
                    }
                    return null;
                  },
                ),
                DiscountFieldError(
                    message: discountController.percentError.value),
                const SizedBox(height: 15),
                CustomText(
                  text: AppStrings.applyDiscountTo.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: AppColors.black,
                  bottom: 8,
                ),

                // ✅ Dropdown with pre-selected value guard
                DropdownButtonFormField<String>(
                  value: discountController.selectedServiceId.isEmpty
                      ? null
                      : discountController.selectedServiceId == "all-services"
                          ? "all-services"
                          : ownerServiceController.myServiceList
                                  .expand((c) => c.services ?? [])
                                  .any((s) =>
                                      s.id ==
                                      discountController.selectedServiceId)
                              ? discountController.selectedServiceId
                              : null,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                          const BorderSide(color: AppColors.bodyGrayLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                          const BorderSide(color: AppColors.bodyGrayLight),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                          const BorderSide(color: AppColors.primaryColor),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                  ),
                  hint: Text(AppStrings.selectAService.tr),
                  items: [
                    // "All Services" option
                    DropdownMenuItem<String>(
                      value: "all-services",
                      child: Text(AppStrings.allServices.tr),
                    ),
                    // Individual services
                    ...ownerServiceController.myServiceList.expand((category) {
                      final services = category.services;
                      if (services == null || services.isEmpty) {
                        return <DropdownMenuItem<String>>[];
                      }
                      return services.map((service) {
                        return DropdownMenuItem<String>(
                          value: service.id ?? '',
                          child: Text(service.serviceName ?? ''),
                        );
                      });
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      discountController.selectedServiceId = value ?? '';
                      discountController.serviceController.text = value ?? '';
                      discountController.isAllSelected =
                          value == "all-services";
                    });
                    discountController.onServiceChanged();
                  },
                ),
                DiscountFieldError(
                    message: discountController.serviceError.value),

                const SizedBox(height: 15),
                CustomText(
                  text: AppStrings.discountStartDate.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  bottom: 8,
                ),
                CustomTextField(
                  hintText: AppStrings.selectStartDate.tr,
                  readOnly: true,
                  textEditingController: discountController.startDateController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.startDateRequired.tr;
                    }
                    return null;
                  },
                  onTap: () => _selectDate(
                      context, discountController.startDateController),
                ),
                DiscountFieldError(
                    message: discountController.startError.value),
                const Gap(15),
                CustomText(
                  text: AppStrings.discountEndDate.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 18,
                  bottom: 8,
                ),
                CustomTextField(
                  hintText: AppStrings.selectEndDate.tr,
                  readOnly: true,
                  textEditingController: discountController.endController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppStrings.endDateRequired.tr;
                    }
                    return null;
                  },
                  onTap: () =>
                      _selectDate(context, discountController.endController),
                ),
                DiscountFieldError(message: discountController.endError.value),
                const Gap(15),
                discountController.isDiscountUpdateLoading.value
                    ? const CustomLoader()
                    : CustomButton(
                        isRadius: true,
                        onTap: () {
                          if (!discountController.validateForm()) {
                            return;
                          }
                          discountController.discountUpdate();
                        },
                        title: AppStrings.update.tr,
                      ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
