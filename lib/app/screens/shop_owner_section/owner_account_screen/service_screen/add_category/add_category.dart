import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AddCategory extends StatefulWidget {
  const AddCategory({super.key});

  @override
  State<AddCategory> createState() => _AddCategoryState();
}

class _AddCategoryState extends State<AddCategory> {
  final OwnerServiceController ownerServiceController =
      Get.find<OwnerServiceController>();

  final formKey = GlobalKey<FormState>();

  late final bool isEdit;
  late final String? serviceId;
  late final String? categoryName;
  late final String? existingColor;

  /// Tracks the currently selected color option in the dropdown
  Map<String, dynamic>? selectedColorOption;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;
    isEdit = args != null && args[0] == 'edit';
    serviceId = args != null ? args[1] as String? : null;
    categoryName = args != null ? args[2] as String? : null;
    existingColor = args != null && args.length > 3 ? args[3] as String? : null;

    // Pre-fill category name
    if (isEdit && categoryName != null) {
      ownerServiceController.categoryController.text = categoryName!;
    } else {
      ownerServiceController.categoryController.clear();
    }

    // Pre-select the colour that matches the stored hex, or fall back to first
    if (isEdit && existingColor != null && existingColor!.isNotEmpty) {
      selectedColorOption =
          ownerServiceController.colorOptions.firstWhereOrNull(
        (option) {
          final optionHex =
              '#${(option['color'] as Color).value.toRadixString(16).substring(2).toUpperCase()}';
          return optionHex.toUpperCase() == existingColor!.toUpperCase();
        },
      );
    }

    // Fall back to first option if nothing matched
    selectedColorOption ??= ownerServiceController.colorOptions.first;

    // Sync the controller text with the selected option
    ownerServiceController.colorController.text =
        '#${(selectedColorOption!['color'] as Color).value.toRadixString(16).substring(2).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      //: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Add And Edit Category💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
      appBar: CustomAppBar(
        appBarContent:
            isEdit ? AppStrings.editCategory.tr : AppStrings.addCategory.tr,
        iconData: Icons.arrow_back,
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Obx(
            () {
              return Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // form fields start with comfortable spacing below the appbar without redundant title heading
                    const SizedBox(height: 16),

                    //: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Category Name💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomFromCard(
                      hinText: AppStrings.enterName.tr,
                      title: AppStrings.categoryName.tr,
                      controller: ownerServiceController.categoryController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.fieldCantBeEmpty.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    //: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Appointment Color💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: AppStrings.appointmentColor.tr,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryDark,
                      fontSize: 16.sp,
                      bottom: 10.h,
                    ),
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: selectedColorOption,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12.0,
                          horizontal: 12.0,
                        ),
                      ),
                      icon: const Icon(Icons.arrow_drop_down),
                      items: ownerServiceController.colorOptions.map((option) {
                        return DropdownMenuItem<Map<String, dynamic>>(
                          value: option,
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: option['color'] as Color,
                                radius: 10,
                              ),
                              const SizedBox(width: 10),
                              Text((option['label'] as String).tr),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedColorOption = value);
                          final colorHex =
                              '#${(value['color'] as Color).value.toRadixString(16).substring(2).toUpperCase()}';
                          ownerServiceController.colorController.text =
                              colorHex;
                        }
                      },
                      validator: (value) {
                        if (value == null) {
                          return AppStrings.fieldCantBeEmpty.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 30.h),

                    /// Save Button
                    isEdit
                        ? ownerServiceController.isUpdateCategory.value
                            ? const CustomLoader()
                            : CustomButton(
                                isRadius: true,
                                onTap: () {
                                  if (formKey.currentState!.validate()) {
                                    ownerServiceController.categoryUpdate(
                                      id: serviceId.toString(),
                                    );
                                  }
                                },
                                title: AppStrings.save.tr,
                                fillColor: AppColors.primaryColor,
                              )
                        : ownerServiceController.isCategoryLoading.value
                            ? const CustomLoader()
                            : CustomButton(
                                isRadius: true,
                                onTap: () {
                                  if (formKey.currentState!.validate()) {
                                    ownerServiceController.categoryCreate();
                                  }
                                },
                                title: AppStrings.save.tr,
                                fillColor: AppColors.primaryColor,
                              ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
