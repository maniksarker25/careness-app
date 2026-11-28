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
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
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
    profileController.firstNameController.text = data.firstName ?? "";
    profileController.lastNameController.text = data.lastName ?? "";
    profileController.phoneNumberController.text = data.phoneNumber ?? "";
    String gender = data.shopGenderCategory ?? data.gender ?? "";
    if (gender.toLowerCase() == 'male') {
      gender = 'Male';
    } else if (gender.toLowerCase() == 'female') {
      gender = 'Female';
    } else if (gender.toLowerCase() == 'other' ||
        gender.toLowerCase() == 'others') {
      gender = 'Others';
    }
    profileController.genderController.text = gender;
    profileController.ownerAddressController.text = data.address ?? "";
    profileController.paypalEmailController.text = data.paypalEmail ?? "";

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
          profileController.phoneNumberController.text = result.localNumber;
        }
      });
    }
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Profile Image
                  Align(
                    alignment: Alignment.center,
                    child: GestureDetector(
                      onTap: profileController.selectImage,
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 94.h,
                            width: 94.w,
                            child: ClipOval(
                              child: profileController.image.isNotEmpty
                                  // Case 1: User just picked a new local image
                                  ? Image.file(
                                      File(profileController.image.value),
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
                    controller: profileController.firstNameController,
                    validator: (v) =>
                        v!.isEmpty ? "First name is required." : null,
                  ),
                  Gap(12.h),

                  /// Last Name
                  CustomFromCard(
                    title: AppStrings.lastName.tr,
                    controller: profileController.lastNameController,
                    validator: (v) =>
                        v!.isEmpty ? "Last name is required." : null,
                  ),
                  Gap(12.h),

                  /// Phone Number
                  CustomFromCard(
                    title: AppStrings.phoneNumber.tr,
                    controller: profileController.phoneNumberController,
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
                    validator: (v) =>
                        v!.isEmpty ? "Phone number is required.".tr : null,
                  ),
                  Gap(12.h),

                  /// Gender
                  CustomText(
                    textAlign: TextAlign.start,
                    text: AppStrings.selectGender.tr,
                    color: AppColors.secondaryDark,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    bottom: 8,
                  ),
                  CustomTextField(
                    validator: (value) {
                      if (value == null || value.toString().isEmpty) {
                        return AppStrings.fieldCantBeEmpty.tr;
                      }
                      return null;
                    },
                    onTap: () {
                      _showGenderPicker(context);
                    },
                    readOnly: true,
                    hintText: profileController.genderController.text.isEmpty
                        ? AppStrings.selectGender.tr
                        : profileController.genderController.text,
                    textEditingController: profileController.genderController,
                    suffixIcon: IconButton(
                      onPressed: () {
                        _showGenderPicker(context);
                      },
                      icon: const Icon(Icons.arrow_drop_down_outlined),
                    ),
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
                        controller: profileController.ownerAddressController,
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
                          profileController.ownerAddressController.text =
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
                  Gap(24.h),

                  /// Save Button
                  profileController.isProfileEdit.value
                      ? const CustomLoader()
                      : CustomButton(
                          isRadius: true,
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              profileController.editProfile(
                                phoneCode: phoneCode,
                              );
                            }
                          },
                          title: AppStrings.saved.tr,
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
                    profileController.genderController.text = 'Male';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Female'.tr),
                  onTap: () {
                    profileController.genderController.text = 'Female';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Others'.tr),
                  onTap: () {
                    profileController.genderController.text = 'Others';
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
}
