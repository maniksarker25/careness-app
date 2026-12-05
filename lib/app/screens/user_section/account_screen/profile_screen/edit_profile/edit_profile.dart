import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/data/models/place_search_model.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/google_places_service.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class UserEditProfile extends StatefulWidget {
  const UserEditProfile({super.key});

  @override
  State<UserEditProfile> createState() => _UserEditProfileState();
}

class _UserEditProfileState extends State<UserEditProfile> {
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String phoneCode = "+1";
  String phoneFlag = "🇺🇸";
  bool isDetectingCountry = true;

  @override
  void initState() {
    super.initState();
    final data = profileController.profileData.value;
    profileController.userFirstNameController.text = data.firstName ?? "";
    profileController.userLastNameController.text = data.lastName ?? "";
    profileController.userPhoneNumberController.text = data.phoneNumber ?? "";
    profileController.userCountryController.text = data.country ?? "";
    String gender = data.gender ?? "";
    if (gender.toLowerCase() == 'male') {
      gender = 'Male';
    } else if (gender.toLowerCase() == 'female') {
      gender = 'Female';
    } else if (gender.toLowerCase() == 'other' ||
        gender.toLowerCase() == 'others') {
      gender = 'Others';
    }
    // shown translated; the controller maps Männlich/Weiblich/Divers back
    profileController.userGenderController.text = gender.tr;
    profileController.userAgeController.text = data.age ?? "";
    profileController.addressController.text = data.address ?? "";

    _detectInitialCountry();
  }

  Future<void> _detectInitialCountry() async {
    setState(() {
      isDetectingCountry = true;
    });
    final data = profileController.profileData.value;
    final result = await CountryDetectorHelper.detectCountry(
      existingPhone: data.phoneNumber,
      countryNameOrCode: data.country,
    );

    if (mounted) {
      setState(() {
        isDetectingCountry = false;
        phoneCode = result.phoneCode;
        phoneFlag = result.flagEmoji;
        if (result.localNumber.isNotEmpty) {
          profileController.userPhoneNumberController.text = result.localNumber;
        }
      });
    }
  }

  void _showGenderPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text('Male'.tr),
                  onTap: () {
                    profileController.userGenderController.text = 'Male'.tr;
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Female'.tr),
                  onTap: () {
                    profileController.userGenderController.text = 'Female'.tr;
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Others'.tr),
                  onTap: () {
                    profileController.userGenderController.text = 'Others'.tr;
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Not specified'.tr),
                  onTap: () {
                    profileController.userGenderController.clear();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.profile.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Obx(() {
              return Column(
                children: [
                  /// Profile Image
                  Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      onTap: profileController.selectImages,
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 94.h,
                            width: 94.w,
                            child: ClipOval(
                              child: profileController.images.isNotEmpty
                                  // Case 1: User just picked a new local image
                                  ? Image.file(
                                      File(profileController.images.value),
                                      fit: BoxFit.cover,
                                      width: 94.w,
                                      height: 94.h,
                                    )
                                  // Case 2: User has an existing server profile image
                                  : (profileController.profileData.value
                                              .profileImage?.isNotEmpty ==
                                          true
                                      ? CachedNetworkImage(
                                          imageUrl:
                                              '${ApiUrl.networkUrl}${profileController.profileData.value.profileImage!}',
                                          fit: BoxFit.cover,
                                          width: 94.w,
                                          height: 94.h,
                                          placeholder: (context, url) =>
                                              const Center(
                                                  child:
                                                      CircularProgressIndicator()),
                                          errorWidget: (context, url, error) =>
                                              Image.asset(
                                            Assets.images.carenes.path,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      // Case 3: No image at all — show placeholder asset
                                      : Image.asset(
                                          Assets.images.carenes.path,
                                          fit: BoxFit.cover,
                                          width: 94.w,
                                          height: 94.h,
                                        )),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 30.h,
                              width: 30.w,
                              decoration: const BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Assets.icons.camera.svg(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// First Name
                  Gap(24.h),
                  CustomFromCard(
                    title: AppStrings.firstName.tr,
                    controller: profileController.userFirstNameController,
                    validator: (v) =>
                        v!.isEmpty ? "First name is required." : null,
                  ),
                  Gap(12.h),

                  /// Last Name
                  CustomFromCard(
                    title: AppStrings.lastName.tr,
                    controller: profileController.userLastNameController,
                    validator: (v) =>
                        v!.isEmpty ? "Last name is required." : null,
                  ),
                  Gap(12.h),

                  /// Country
                  CustomFromCard(
                    title: AppStrings.country.tr,
                    controller: profileController.userCountryController,
                    isRead: true,
                    suffixIcon: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Assets.icons.downarrow.svg(),
                    ),
                    onTap: () {
                      CountryDetectorHelper.showCountryPickerModal(
                        context,
                        showPhoneCode: false,
                        onSelect: (Country country) {
                          setState(() {
                            profileController.userCountryController.text =
                                country.name;
                            phoneCode = "+${country.phoneCode}";
                            phoneFlag = country.flagEmoji;
                          });
                        },
                      );
                    },
                    validator: (v) =>
                        v!.isEmpty ? "Country is required." : null,
                  ),
                  Gap(12.h),

                  /// Phone Number
                  CustomFromCard(
                    title: AppStrings.phoneNumber.tr,
                    controller: profileController.userPhoneNumberController,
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
                        return "Phone number is required.".tr;
                      }
                      if (!RegExp(r'^[0-9\s\-]+$').hasMatch(v.trim()) ||
                          v.replaceAll(RegExp(r'\D'), '').length < 6) {
                        return "Please enter a valid phone number.".tr;
                      }
                      return null;
                    },
                  ),
                  Gap(12.h),

                  /// Gender
                  CustomFromCard(
                    title: "${AppStrings.gender.tr} (${'optional'.tr})",
                    controller: profileController.userGenderController,
                    isRead: true,
                    suffixIcon: const Icon(Icons.arrow_drop_down_outlined,
                        color: AppColors.secondaryDark),
                    onTap: () {
                      _showGenderPicker(context);
                    },
                    // optional: not needed to book (GDPR data minimisation)
                    validator: (_) => null,
                  ),
                  Gap(12.h),

                  /// Address — Google Places Autocomplete
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        color: AppColors.secondaryDark,
                        text: AppStrings.address.tr,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        bottom: 8,
                      ),
                      TypeAheadField<PlaceSearchModel>(
                        controller: profileController.addressController,
                        builder: (context, controller, focusNode) =>
                            TextFormField(
                          controller: controller,
                          focusNode: focusNode,
                          style:
                              const TextStyle(color: AppColors.secondaryDark),
                          decoration: InputDecoration(
                            hintText: AppStrings.selectAddress.tr,
                            hintStyle:
                                const TextStyle(color: AppColors.secondaryDark),
                            filled: true,
                            fillColor: AppColors.white,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: AppColors.bodyGrayLight),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                  color: AppColors.primaryColor),
                            ),
                            suffixIcon: const Icon(Icons.location_on_outlined,
                                color: AppColors.primaryColor),
                          ),
                        ),
                        suggestionsCallback: (pattern) async {
                          if (pattern.trim().isEmpty) return [];
                          return GooglePlacesService().searchPlaces(pattern);
                        },
                        itemBuilder: (context, PlaceSearchModel suggestion) {
                          return ListTile(
                            leading: const Icon(Icons.location_on,
                                color: AppColors.primaryColor, size: 20),
                            title: Text(
                              suggestion.description,
                              style: const TextStyle(
                                  color: AppColors.secondaryDark, fontSize: 14),
                            ),
                          );
                        },
                        onSelected: (PlaceSearchModel suggestion) {
                          profileController.addressController.text =
                              suggestion.description;
                        },
                        decorationBuilder: (context, child) => Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(8),
                          child: child,
                        ),
                        debounceDuration: const Duration(milliseconds: 300),
                      ),
                    ],
                  ),

                  Gap(12.h),

                  /// Age
                  CustomFromCard(
                    title: "${AppStrings.age.tr} (${'optional'.tr})",
                    controller: profileController.userAgeController,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      // optional: not needed to book (GDPR data minimisation)
                      if (v == null || v.trim().isEmpty) return null;
                      final age = int.tryParse(v.trim());
                      if (age == null || age < 1 || age > 120) {
                        return "Please enter a valid age (1-120).".tr;
                      }
                      return null;
                    },
                  ),

                  Gap(24.h),

                  /// Save Button
                  profileController.isCustomerProfile.value
                      ? const CustomLoader()
                      : CustomButton(
                          isRadius: true,
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              profileController.userProfileEdit(
                                phoneCode: phoneCode,
                              );
                            }
                          },
                          title: AppStrings.save.tr,
                        ),
                  Gap(30.h),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
