import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class AddService extends StatefulWidget {
  const AddService({super.key});

  @override
  State<AddService> createState() => _AddServiceState();
}

class _AddServiceState extends State<AddService> {
  final OwnerServiceController ownerServiceController =
      Get.find<OwnerServiceController>();

  final bool isEdit = Get.arguments != null && Get.arguments[0] == 'edit';
  final String? serviceId = Get.arguments != null ? Get.arguments[1] : null;
  final String? serviceName = Get.arguments != null ? Get.arguments[2] : null;
  final int? duration = Get.arguments != null ? Get.arguments[3] : null;
  final int? price = Get.arguments != null ? Get.arguments[4] : null;
  final String? available = Get.arguments != null ? Get.arguments[5] : null;
  final String? existingCategoryId =
      Get.arguments != null && Get.arguments.length > 6
          ? Get.arguments[6]
          : null;
  final String? existingCategoryName =
      Get.arguments != null && Get.arguments.length > 7
          ? Get.arguments[7]
          : null;
  final formKey = GlobalKey<FormState>();
  String? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ownerServiceController.getMyServiceCategory();
      ownerServiceController.getMyService();
    });

    if (isEdit && serviceName != null) {
      ownerServiceController.serviceNameController.text = serviceName!;
      ownerServiceController.durationController.text = duration.toString();
      // Format price for the field (e.g. 25 → "25,00")
      if (price != null) {
        ownerServiceController.priceController.text =
            price.toString().replaceAll('.', ',');
      }
      ownerServiceController.serviceController.text = available.toString();

      // Pre-fill the category details
      if (existingCategoryId != null) {
        selectedCategoryId = existingCategoryId;
        ownerServiceController.shopCategoryController.text =
            existingCategoryName ?? '';
      }
    } else {
      ownerServiceController.serviceClear();
    }
  }

  List<Map<String, String>> _getCategories() {
    final Map<String, String> map = {};
    for (var c in ownerServiceController.myServiceCategoryList) {
      if (c.id != null && c.id!.isNotEmpty && c.categoryName != null) {
        map[c.id!] = c.categoryName!;
      }
    }
    for (var c in ownerServiceController.myServiceList) {
      if (c.id != null && c.id!.isNotEmpty && c.categoryName != null) {
        map[c.id!] = c.categoryName!;
      }
    }
    if (existingCategoryId != null && existingCategoryName != null) {
      map[existingCategoryId!] = existingCategoryName!;
    }
    return map.entries.map((e) => {'id': e.key, 'name': e.value}).toList();
  }

  @override
  void dispose() {
    // Clear controller fields when leaving to prevent leftover values next time
    ownerServiceController.serviceClear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent:
            isEdit ? AppStrings.editService.tr : AppStrings.addService.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Obx(() {
            final categories = _getCategories();
            return Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // form fields start with comfortable spacing below the appbar without redundant title heading
                  const Gap(16),

                  /// Service Name
                  CustomFromCard(
                    hinText: AppStrings.enterName.tr,
                    title: AppStrings.serviceName.tr,
                    controller: ownerServiceController.serviceNameController,
                    validator: (value) {
                      if (value == null || value.toString().trim().isEmpty) {
                        return AppStrings.fieldCantBeEmpty.tr;
                      }
                      return null;
                    },
                  ),
                  const Gap(16),

                  /// Service Category Dropdown
                  CustomText(
                    text: AppStrings.serviceCategory.tr,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryDark,
                    fontSize: 16,
                    bottom: 8,
                  ),
                  if (categories.isEmpty &&
                      ownerServiceController.rxCategoryStatus.value !=
                          Status.loading) ...[
                    InkWell(
                      onTap: () {
                        Get.toNamed(AppRoute.addCategory)?.then((_) {
                          ownerServiceController.getMyServiceCategory();
                          ownerServiceController.getMyService();
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.add_circle_outline,
                              color: AppColors.primaryColor,
                              size: 20,
                            ),
                            const Gap(8),
                            Expanded(
                              child: CustomText(
                                text: AppStrings.createCategoryFirst.tr,
                                color: AppColors.primaryColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                textAlign: TextAlign.start,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.primaryColor,
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    DropdownButtonFormField<String>(
                      value: () {
                        if (selectedCategoryId == null) return null;
                        bool exists = categories
                            .any((c) => c['id'] == selectedCategoryId);
                        return exists ? selectedCategoryId : null;
                      }(),
                      dropdownColor: AppColors.white,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.bodyGrayLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.bodyGrayLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.primaryColor),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                      ),
                      hint: Text(AppStrings.selectServiceCategory.tr),
                      items: categories.map((category) {
                        return DropdownMenuItem<String>(
                          value: category['id']!,
                          child: Text(category['name'] ?? ""),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                          final selectedCat = categories
                              .firstWhereOrNull((c) => c['id'] == value);
                          if (selectedCat != null) {
                            ownerServiceController.shopCategoryController.text =
                                selectedCat['name'] ?? "";
                          }
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.createCategoryFirst.tr;
                        }
                        return null;
                      },
                    ),
                  ],

                  const Gap(16),

                  /// Service Available For Dropdown
                  CustomText(
                    text: AppStrings.serviceAvailableFor.tr,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryDark,
                    fontSize: 16,
                    bottom: 8,
                  ),
                  DropdownButtonFormField<String>(
                    value: () {
                      final val =
                          ownerServiceController.serviceController.text.trim();
                      if (val.isEmpty) return null;
                      for (final option in ownerServiceController.serviceList) {
                        if (option.toLowerCase() == val.toLowerCase()) {
                          return option;
                        }
                      }
                      return null;
                    }(),
                    dropdownColor: AppColors.white,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.bodyGrayLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.bodyGrayLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.primaryColor),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                    ),
                    hint: Text(AppStrings.serviceAvailable.tr),
                    items: ownerServiceController.serviceList.map((option) {
                      return DropdownMenuItem<String>(
                        value: option,
                        child: Text(option.tr),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        ownerServiceController.serviceController.text =
                            value ?? "";
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.fieldCantBeEmpty.tr;
                      }
                      return null;
                    },
                  ),
                  const Gap(24),

                  /// Pricing & Duration Header
                  CustomText(
                    text: AppStrings.priceingAndDuration.tr,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                    bottom: 16,
                  ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Duration Field
                      // flex: 6 gives adequate width to display the duration placeholder and Min. suffix without truncation
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: AppStrings.durations.tr,
                              fontWeight: FontWeight.w500,
                              color: AppColors.secondaryDark,
                              fontSize: 16,
                              bottom: 8,
                            ),
                            TextFormField(
                              controller:
                                  ownerServiceController.durationController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(
                                  color: AppColors.secondaryDark),
                              decoration: InputDecoration(
                                hintText: 'Dauer (in Minuten)'.tr,
                                hintStyle: const TextStyle(
                                    color: AppColors.bodyGrayMedium,
                                    fontSize: 12),
                                suffixText: 'Min.',
                                suffixStyle: const TextStyle(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                                filled: true,
                                fillColor: AppColors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.bodyGrayLight),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.bodyGrayLight),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.primaryColor),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.warning),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.warning),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppStrings.fieldCantBeEmpty.tr;
                                }
                                final minutes = int.tryParse(value.trim());
                                if (minutes == null || minutes <= 0) {
                                  return 'Enter a positive number'.tr;
                                }
                                if (minutes > 480) {
                                  return 'Max. 480 Min. (8h)'.tr;
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const Gap(12),

                      /// Price Field
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: AppStrings.price.tr,
                              fontWeight: FontWeight.w500,
                              color: AppColors.secondaryDark,
                              fontSize: 16,
                              bottom: 8,
                            ),
                            TextFormField(
                              controller:
                                  ownerServiceController.priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9,.]')),
                              ],
                              style: const TextStyle(
                                  color: AppColors.secondaryDark),
                              decoration: InputDecoration(
                                hintText: '0,00',
                                hintStyle: const TextStyle(
                                    color: AppColors.bodyGrayMedium),
                                prefixIcon: const Padding(
                                  padding: EdgeInsets.only(left: 12, right: 4),
                                  child: Text(
                                    '€',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: AppColors.secondaryDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                prefixIconConstraints:
                                    const BoxConstraints(minWidth: 0),
                                filled: true,
                                fillColor: AppColors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.bodyGrayLight),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.bodyGrayLight),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.primaryColor),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.warning),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                      color: AppColors.warning),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppStrings.fieldCantBeEmpty.tr;
                                }
                                final normalized = value.replaceAll(',', '.');
                                if (double.tryParse(normalized) == null) {
                                  return 'Enter a valid price'.tr;
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(32),

                  /// Save / Edit Buttons
                  isEdit
                      ? ownerServiceController.isServiceUpdateLoading.value
                          ? const Center(child: CustomLoader())
                          : CustomButton(
                              isRadius: true,
                              onTap: () {
                                if (formKey.currentState!.validate()) {
                                  if (serviceId != null) {
                                    ownerServiceController.serviceUpdate(
                                      id: serviceId.toString(),
                                      categoryId: (selectedCategoryId ??
                                              existingCategoryId)
                                          .toString(),
                                    );
                                  }
                                }
                              },
                              title: AppStrings.save.tr,
                              fillColor: AppColors.primaryColor,
                            )
                      : ownerServiceController.isServiceLoading.value
                          ? const Center(child: CustomLoader())
                          : CustomButton(
                              isRadius: true,
                              onTap: () {
                                if (formKey.currentState!.validate()) {
                                  if (selectedCategoryId != null) {
                                    ownerServiceController.serviceCreate(
                                      id: selectedCategoryId.toString(),
                                    );
                                  } else {
                                    Get.snackbar(
                                      "Error".tr,
                                      "Please select a category.".tr,
                                    );
                                  }
                                }
                              },
                              title: AppStrings.save.tr,
                              fillColor: AppColors.primaryColor,
                            ),
                  const Gap(32),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
