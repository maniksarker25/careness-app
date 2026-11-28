import 'dart:io';
import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/controller/owner_controller/staff_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/my_staff_model.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController shopCategoryController = TextEditingController();

  bool isDropdownVisible = false;
  final StaffController staffController = Get.find<StaffController>();
  final OwnerServiceController serviceController =
      Get.find<OwnerServiceController>();

  String phoneCode = "+1";
  String phoneFlag = "🇺🇸";
  bool isDetectingCountry = true;

  void saveShopId() async {
    final staffIds = staffId;
    if (staffIds.isNotEmpty) {
      await SharePrefsHelper.setString(AppConstants.staffId, staffIds);
    }
  }

  late bool isEdit;
  late String staffId;
  late String staffName;
  late String speciality;
  late String contact;

  @override
  void initState() {
    final Map<String, dynamic> args = Get.arguments ?? {};
    isEdit = args['isEdit'] ?? false;
    staffId = args['staffId']?.toString() ?? '';
    staffName = args['staffName']?.toString() ?? '';
    speciality = args['speciality']?.toString() ?? '';
    contact = args['contact']?.toString() ?? '';
    super.initState();
    saveShopId();

    String? existingPhone;
    if (isEdit) {
      // Find the correct staff member by ID to populate details reliably
      final staff = staffController.myStaffList.firstWhere(
        (element) => element.id == staffId,
        orElse: () => MyStaffData(),
      );

      if (staff.id != null) {
        staffController.nameController.text = staff.name ?? "";
        staffController.specialityController.text = staff.specialty ?? "";
        staffController.phoneNumberController.text = staff.phoneNumber ?? "";
        existingPhone = staff.phoneNumber;
        staffController.emailController.text = staff.email ?? "";

        if (staff.employmentStartDate != null) {
          staffController.startDateController.text =
              DateFormat('yyyy-MM-dd').format(staff.employmentStartDate!);
        } else {
          staffController.startDateController.text = "";
        }

        // Parse services safely
        if (staff.services == "all-services") {
          staffController.selectedServiceId = "all-services";
          staffController.isAllSelected = true;
        } else if (staff.services is List &&
            (staff.services as List).isNotEmpty) {
          staffController.selectedServiceId =
              (staff.services as List)[0].toString();
          staffController.isAllSelected = false;
        } else if (staff.services is String &&
            (staff.services as String).isNotEmpty) {
          staffController.selectedServiceId = staff.services as String;
          staffController.isAllSelected = false;
        } else {
          staffController.selectedServiceId = "";
          staffController.isAllSelected = false;
        }

        // Parse color safely
        if (staff.appointmentColor != null) {
          staffController.colorController.text = staff.appointmentColor!;
        } else {
          staffController.colorController.text = "#C7DCA7";
        }

        staffController.image.value = staff.profileImage ?? "";
      }
    } else {
      // Prefill default color for new staff creation
      staffController.colorController.text = "#C7DCA7";
      // Prefill all-services so new staff has all services initially selected
      staffController.selectedServiceId = "all-services";
      staffController.serviceController.text = "all-services";
      staffController.isAllSelected = true;
    }

    // Ensure shop owner service list is loaded so dropdown has items
    serviceController.getMyService();

    _detectInitialCountry(existingPhone: existingPhone);
  }

  Future<void> _detectInitialCountry({String? existingPhone}) async {
    setState(() {
      isDetectingCountry = true;
    });
    final result = await CountryDetectorHelper.detectCountry(
      existingPhone:
          existingPhone ?? staffController.phoneNumberController.text,
    );

    if (mounted) {
      setState(() {
        isDetectingCountry = false;
        phoneCode = result.phoneCode;
        phoneFlag = result.flagEmoji;
        if (result.localNumber.isNotEmpty) {
          staffController.phoneNumberController.text = result.localNumber;
        }
      });
    }
  }

  @override
  void dispose() {
    // Clean up controller fields on leaving screen to prevent prefill issues
    staffController.clearField();
    staffController.image.value = "";
    super.dispose();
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
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      setState(() {
        controller.text = formattedDate;
      });
    }
  }

  // build widget tree for add/edit staff screen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent:
            isEdit ? AppStrings.editStaffDetails.tr : AppStrings.addStaff.tr,
        iconData: Icons.arrow_back,
      ),
      // SafeArea prevents system navigation bar overlap on physical devices
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Obx(() {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // omit duplicate heading since the appbar already displays the screen title
                    const Gap(16),

                    /// Image Selection
                    Align(
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () {
                          staffController.selectImage();
                        },
                        child: staffController.image.isNotEmpty
                            ? Container(
                                height: 94.h,
                                width: 94.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primaryColor
                                        .withValues(alpha: 0.2),
                                    width: 2,
                                  ),
                                  image: DecorationImage(
                                    image: File(staffController.image.value)
                                            .existsSync()
                                        ? FileImage(
                                            File(staffController.image.value))
                                        : NetworkImage(
                                            "${ApiUrl.networkUrl}${staffController.image.value}",
                                          ) as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            : Stack(
                                children: [
                                  CustomNetworkImage(
                                    boxShape: BoxShape.circle,
                                    imageUrl: AppConstants.profileImage,
                                    height: 94.h,
                                    width: 94.w,
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      height: 30.h,
                                      width: 30.w,
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.1),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: Assets.icons.camera.svg(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const Gap(24),

                    /// Full Name
                    CustomFromCard(
                      hinText: AppStrings.enterFullName.tr,
                      title: AppStrings.fullName.tr,
                      controller: staffController.nameController,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "Full name is required".tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(16),

                    /// Speciality
                    CustomFromCard(
                      hinText: AppStrings.typeHere.tr,
                      title: AppStrings.specialityTo.tr,
                      controller: staffController.specialityController,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "Speciality is required".tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(16),

                    /// Contact
                    CustomFromCard(
                      hinText: AppStrings.typeHere.tr,
                      title: AppStrings.contact.tr,
                      controller: staffController.phoneNumberController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: CountryCodePrefix(
                        phoneCode: phoneCode,
                        flagEmoji: phoneFlag,
                        isLoading: isDetectingCountry,
                        onTap: () {
                          CountryDetectorHelper.showCountryPickerModal(
                            context,
                            onSelect: (Country country) {
                              setState(() {
                                phoneCode = "+${country.phoneCode}";
                                phoneFlag = country.flagEmoji;
                              });
                            },
                          );
                        },
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "Contact number is required".tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(16),

                    /// Email
                    CustomFromCard(
                      hinText: AppStrings.enterYourEmail.tr,
                      title: AppStrings.email.tr,
                      controller: staffController.emailController,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "Email address is required".tr;
                        }
                        if (!GetUtils.isEmail(v.trim())) {
                          return "Enter a valid email address".tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(16),

                    /// Start Date
                    CustomText(
                      text: AppStrings.employeeStartDate.tr,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryDark,
                      fontSize: 16,
                      bottom: 8,
                    ),
                    CustomTextField(
                      readOnly: true,
                      hintText: AppStrings.selectDate.tr,
                      suffixIcon: const Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.bodyGrayMedium,
                        size: 20,
                      ),
                      onTap: () => _selectDate(
                          context, staffController.startDateController),
                      textEditingController:
                          staffController.startDateController,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "Employment start date is required".tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(16),

                    /// Services
                    CustomText(
                      text: AppStrings.servicesThisStaff.tr,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryDark,
                      fontSize: 16,
                      bottom: 8,
                    ),

                    DropdownButtonFormField<String>(
                      initialValue: () {
                        final selectedId = staffController.selectedServiceId;
                        if (selectedId.isEmpty) return null;
                        if (selectedId == "all-services") return "all-services";

                        // Prevent runtime crashes by verifying if selectedId is in the list
                        bool exists = false;
                        for (var category in serviceController.myServiceList) {
                          if (category.services != null) {
                            for (var service in category.services!) {
                              if (service.id == selectedId) {
                                exists = true;
                                break;
                              }
                            }
                          }
                        }
                        return exists ? selectedId : null;
                      }(),
                      dropdownColor: AppColors.white,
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
                        DropdownMenuItem<String>(
                          value: "all-services",
                          child: Text(AppStrings.allServices.tr),
                        ),
                        ...serviceController.myServiceList.expand((category) {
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
                          staffController.selectedServiceId = value ?? '';
                          staffController.serviceController.text = value ?? '';
                          staffController.isAllSelected =
                              value == "all-services";
                        });
                      },
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            staffController.selectedServiceId.isEmpty) {
                          return "Please select a service".tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(16),

                    /// Appointment Color
                    CustomText(
                      text: AppStrings.appointmentColor.tr,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryDark,
                      fontSize: 16,
                      bottom: 8,
                    ),
                    DropdownButtonFormField<Map<String, dynamic>>(
                      initialValue: () {
                        final currentColor =
                            staffController.colorController.text;
                        if (currentColor.isEmpty) {
                          return staffController.colorOptions[0];
                        }
                        return staffController.colorOptions.firstWhere(
                          (option) {
                            String optionHex =
                                '#${option['color'].value.toRadixString(16).substring(2).toUpperCase()}';
                            return optionHex == currentColor;
                          },
                          orElse: () => staffController.colorOptions[0],
                        );
                      }(),
                      dropdownColor: AppColors.white,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              const BorderSide(color: AppColors.bodyGrayLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              const BorderSide(color: AppColors.bodyGrayLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide:
                              const BorderSide(color: AppColors.primaryColor),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12.0,
                          horizontal: 12.0,
                        ),
                      ),
                      icon: const Icon(Icons.arrow_drop_down),
                      items: staffController.colorOptions.map((option) {
                        return DropdownMenuItem<Map<String, dynamic>>(
                          value: option,
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: option['color'],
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
                          String colorHex =
                              '#${value['color'].value.toRadixString(16).substring(2).toUpperCase()}';
                          staffController.colorController.text = colorHex;
                        }
                      },
                      validator: (value) {
                        if (value == null ||
                            staffController.colorController.text.isEmpty) {
                          return AppStrings.fieldCantBeEmpty.tr;
                        }
                        return null;
                      },
                    ),
                    const Gap(24),

                    /// View Schedule Button (only in Edit mode)
                    if (isEdit) ...[
                      CustomButton(
                        fillColor: AppColors.black,
                        isRadius: true,
                        onTap: () {
                          Get.toNamed(AppRoute.staffBusinessHour);
                        },
                        title: 'View Schedule'.tr,
                      ),
                      const Gap(16),
                    ],

                    /// Submit Add/Save Button
                    staffController.isStaffCreate.value ||
                            staffController.isStaffUpdate.value
                        ? const Center(child: CustomLoader())
                        : CustomButton(
                            isRadius: true,
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                if (isEdit) {
                                  staffController.staffUpdate(
                                    staffId: staffId,
                                    phoneCode: phoneCode,
                                  );
                                } else {
                                  staffController.staffCreate(
                                    phoneCode: phoneCode,
                                  );
                                }
                              }
                            },
                            title:
                                isEdit ? AppStrings.save.tr : AppStrings.add.tr,
                          ),

                    const Gap(32),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
