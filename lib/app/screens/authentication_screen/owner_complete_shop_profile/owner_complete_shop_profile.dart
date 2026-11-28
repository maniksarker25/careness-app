import 'package:carenes/app/controller/owner_complete_profile_controller.dart';
import 'package:carenes/app/controller/address_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/profile_model.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_rich_text/custom_rich_text.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:geocoding/geocoding.dart';
import 'package:carenes/app/data/models/place_search_model.dart';
import 'package:carenes/app/data/services/google_places_service.dart';
import 'package:country_picker/country_picker.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class OwnerCompleteShopProfile extends StatefulWidget {
  const OwnerCompleteShopProfile({super.key});

  @override
  State<OwnerCompleteShopProfile> createState() =>
      _OwnerCompleteShopProfileState();
}

class _OwnerCompleteShopProfileState extends State<OwnerCompleteShopProfile> {
  final formKey = GlobalKey<FormState>();
  final AuthController authController = Get.find<AuthController>();
  final AddressController addressController = Get.find<AddressController>();
  final OwnerCompleteProfileController ownerCompleteProfileController =
      Get.find<OwnerCompleteProfileController>();
  String? selectedCategoryId;
  bool isDropdownVisible = false;
  String phoneCode = "+1";
  String phoneFlag = "🇺🇸";
  bool isDetectingCountry = true;
  final SuggestionsController<PlaceSearchModel> _addressSuggestionsController =
      SuggestionsController<PlaceSearchModel>();
  String? _selectedAddress;

  @override
  void dispose() {
    _addressSuggestionsController.dispose();
    super.dispose();
  }

  Future<void> _detectInitialCountry({ProfileData? profileData}) async {
    setState(() {
      isDetectingCountry = true;
    });

    double? lat;
    double? lng;
    if (profileData?.location?.coordinates != null &&
        profileData!.location!.coordinates!.length >= 2) {
      lng = profileData.location!.coordinates![0];
      lat = profileData.location!.coordinates![1];
    }

    final result = await CountryDetectorHelper.detectCountry(
      existingPhone: profileData?.phoneNumber,
      countryNameOrCode: profileData?.country,
      latitude: lat,
      longitude: lng,
    );

    if (mounted) {
      setState(() {
        isDetectingCountry = false;
        phoneCode = result.phoneCode;
        phoneFlag = result.flagEmoji;
        if (result.localNumber.isNotEmpty) {
          ownerCompleteProfileController.shopPhoneNumberController.text =
              result.localNumber;
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Trim multiImageFiles to ensure max 4 limit is upheld upon entering screen
    if (ownerCompleteProfileController.multiImageFiles.length > 4) {
      ownerCompleteProfileController.multiImageFiles.value =
          ownerCompleteProfileController.multiImageFiles.take(4).toList();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ProfileController profileController = Get.put(ProfileController());
      await profileController.getProfile();
      final profileData = profileController.profileData.value;

      if (profileData.shopName != null && profileData.shopName!.isNotEmpty) {
        ownerCompleteProfileController.shopNameController.text =
            profileData.shopName!;
      }
      if (profileData.address != null && profileData.address!.isNotEmpty) {
        ownerCompleteProfileController.shopAddressController.text =
            profileData.address!;
        _selectedAddress = profileData.address!.trim();
      }
      if (profileData.phoneNumber != null &&
          profileData.phoneNumber!.isNotEmpty) {
        ownerCompleteProfileController.shopPhoneNumberController.text =
            profileData.phoneNumber!;
      }
      if (profileData.shopCategory != null &&
          profileData.shopCategory!.isNotEmpty) {
        ownerCompleteProfileController.shopCategoryController.text =
            profileData.shopCategory!;
        selectedCategoryId = profileData.shopCategoryId;
      }
      if (profileData.shopGenderCategory != null &&
          profileData.shopGenderCategory!.isNotEmpty) {
        ownerCompleteProfileController.genderController.text =
            profileData.shopGenderCategory!;
      }
      if (profileData.paymentPreferences != null &&
          profileData.paymentPreferences!.isNotEmpty) {
        ownerCompleteProfileController.paymentPreferenceController.text =
            profileData.paymentPreferences!;
      }

      if (profileData.location != null &&
          profileData.location!.coordinates != null &&
          profileData.location!.coordinates!.length >= 2) {
        addressController.destinationLatLng.value = LatLng(
          profileData.location!.coordinates![1], // Latitude
          profileData.location!.coordinates![0], // Longitude
        );
      }

      await _detectInitialCountry(profileData: profileData);

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///========================Complete Profile Appbar===================
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColors.white,
        centerTitle: true,
        title: CustomText(
          textAlign: TextAlign.start,
          text: AppStrings.completeYourProfile.tr,
          fontWeight: FontWeight.w500,
          fontSize: 24,
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Obx(() {
          return Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: AppStrings.shopDetails.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                      color: AppColors.black,
                      bottom: 8,
                    ),
                    CustomText(
                      text: AppStrings.enterYourShopDetails.tr,
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                      color: AppColors.bodyGrayMedium,
                      bottom: 8,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Shop Name💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: AppStrings.shopName.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
                      bottom: 8,
                    ),
                    CustomTextField(
                      hintText: AppStrings.shopName.tr,
                      textEditingController:
                          ownerCompleteProfileController.shopNameController,
                      validator: (value) {
                        if (value == null || value.toString().trim().isEmpty) {
                          return AppStrings.fieldCantBeEmpty.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(
                      height: 14.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡shopAddress💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: AppStrings.shopAddress.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
                      bottom: 8,
                    ),
                    TypeAheadField<PlaceSearchModel>(
                      suggestionsController: _addressSuggestionsController,
                      controller:
                          ownerCompleteProfileController.shopAddressController,
                      hideOnSelect: true,
                      hideOnUnfocus: true,
                      builder: (context, controller, focusNode) =>
                          TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        style: const TextStyle(color: AppColors.secondaryDark),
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
                            borderSide:
                                const BorderSide(color: AppColors.primaryColor),
                          ),
                          suffixIcon: const Icon(Icons.location_on_outlined,
                              color: AppColors.primaryColor),
                        ),
                      ),
                      suggestionsCallback: (pattern) async {
                        if (pattern.trim().isEmpty) return [];
                        if (_selectedAddress != null &&
                            pattern.trim() == _selectedAddress) {
                          return [];
                        }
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
                      onSelected: (PlaceSearchModel suggestion) async {
                        _selectedAddress = suggestion.description.trim();
                        _addressSuggestionsController.close();
                        FocusScope.of(context).unfocus();
                        await addressController.selectPlace(
                            suggestion.description,
                            ownerCompleteProfileController
                                .shopAddressController);
                        if (addressController.destinationLatLng.value != null) {
                          try {
                            List<Placemark> placemarks =
                                await placemarkFromCoordinates(
                              addressController
                                  .destinationLatLng.value!.latitude,
                              addressController
                                  .destinationLatLng.value!.longitude,
                            );
                            if (placemarks.isNotEmpty &&
                                placemarks.first.isoCountryCode != null) {
                              final Country? country =
                                  CountryParser.tryParseCountryCode(
                                      placemarks.first.isoCountryCode!);
                              if (country != null && mounted) {
                                setState(() {
                                  phoneCode = "+${country.phoneCode}";
                                  phoneFlag = country.flagEmoji;
                                });
                              }
                            }
                          } catch (_) {}
                        }
                      },
                      decorationBuilder: (context, child) => Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(8),
                        child: child,
                      ),
                      debounceDuration: const Duration(milliseconds: 300),
                    ),

                    SizedBox(
                      height: 14.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Gender Category💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: "Target Audience (Gender)".tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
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
                      hintText: ownerCompleteProfileController
                              .genderController.text.isEmpty
                          ? AppStrings.selectGender.tr
                          : ownerCompleteProfileController
                              .genderController.text.tr,
                      textEditingController:
                          ownerCompleteProfileController.genderController,
                      suffixIcon: IconButton(
                        onPressed: () {
                          _showGenderPicker(context);
                        },
                        icon: const Icon(Icons.arrow_drop_down_outlined),
                      ),
                    ),

                    SizedBox(
                      height: 14.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡shop category💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: AppStrings.shopCategory.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
                      bottom: 8,
                    ),
                    Obx(() {
                      if (ownerCompleteProfileController
                              .rxRequestStatus.value ==
                          Status.loading) {
                        return const Center(child: CustomLoader());
                      }

                      if (ownerCompleteProfileController
                          .myShopCategoryList.isEmpty) {
                        return CustomTextField(
                          readOnly: true,
                          hintText: AppStrings.noDataFound.tr,
                        );
                      }

                      return DropdownButtonFormField<String>(
                        dropdownColor: AppColors.white,
                        decoration: InputDecoration(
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
                            borderSide:
                                const BorderSide(color: AppColors.primaryColor),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.red),
                          ),
                        ),
                        hint: Text(AppStrings.selectServiceCategory.tr,
                            style: const TextStyle(
                                color: AppColors.bodyGrayMedium)),
                        initialValue: selectedCategoryId,
                        icon: const Icon(Icons.arrow_drop_down_sharp,
                            color: AppColors.bodyGrayMedium),
                        isExpanded: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.fieldCantBeEmpty.tr;
                          }
                          return null;
                        },
                        items: ownerCompleteProfileController.myShopCategoryList
                            .map((category) {
                          return DropdownMenuItem<String>(
                            value: category.id,
                            child: Text(
                              category.categoryName ?? "",
                              style: const TextStyle(
                                  color: AppColors.secondaryDark),
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              selectedCategoryId = newValue;
                              var selectedCategory =
                                  ownerCompleteProfileController
                                      .myShopCategoryList
                                      .firstWhere(
                                          (element) => element.id == newValue);
                              ownerCompleteProfileController
                                  .shopCategoryController
                                  .text = selectedCategory.categoryName ?? "";
                            });
                          }
                        },
                      );
                    }),

                    SizedBox(
                      height: 14.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Payment Preferences💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: AppStrings.paymentPreference.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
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
                        _showPaymentPreference(context);
                      },
                      readOnly: true,
                      hintText: ownerCompleteProfileController
                              .paymentPreferenceController.text.isEmpty
                          ? AppStrings.paymentPreference.tr
                          : ownerCompleteProfileController
                              .paymentPreferenceController.text.tr,
                      textEditingController: ownerCompleteProfileController
                          .paymentPreferenceController,
                      suffixIcon: IconButton(
                        onPressed: () {
                          _showPaymentPreference(context);
                        },
                        icon: const Icon(Icons.arrow_drop_down_outlined),
                      ),
                    ),

                    SizedBox(
                      height: 14.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡phoneNumber💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    CustomText(
                      text: AppStrings.phoneNumber.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
                      bottom: 8,
                    ),
                    CustomTextField(
                      hintText: AppStrings.phoneNumber.tr,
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
                      textEditingController: ownerCompleteProfileController
                          .shopPhoneNumberController,
                      validator: (value) {
                        if (value == null || value.toString().trim().isEmpty) {
                          return AppStrings.fieldCantBeEmpty.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(
                      height: 14.h,
                    ),
                    CustomText(
                      text: 'Shop Pictures (max 4)'.tr,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: AppColors.secondaryDark,
                      bottom: 10,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Multi Image💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    // shop pictures selection grid with reactive state updates
                    Obx(
                      () {
                        const int maxImages = 4;
                        // Limit effective image count to maximum 4
                        final int imageCount = ownerCompleteProfileController
                            .multiImageFiles.length
                            .clamp(0, maxImages);
                        final bool canAddMore = imageCount < maxImages;
                        final int itemCount =
                            canAddMore ? imageCount + 1 : maxImages;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: itemCount,
                          itemBuilder: (context, index) {
                            if (index < imageCount) {
                              // Display Selected Images
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      ownerCompleteProfileController
                                          .multiImageFiles[index],
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        ownerCompleteProfileController
                                            .multiImageFiles
                                            .removeAt(index);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: AppColors.warning,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: AppColors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              // Add Image Button: shown only when total count is less than the max 4 limit
                              return GestureDetector(
                                onTap: ownerCompleteProfileController
                                    .selectMultipleImages,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.gray10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.add,
                                      color: AppColors.black,
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Terms and Conditions Consent💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: authController.isRemember.value,
                            checkColor: AppColors.white,
                            activeColor: AppColors.primaryColor,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            onChanged: (value) {
                              authController.toggleRemember();
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: CustomRichTextLink(
                              textAlign: TextAlign.start,
                              firstText: "${'I agree to the'.tr} ",
                              linkText: 'terms and conditions'.tr,
                              onTap: () {
                                Get.toNamed(AppRoute.termsScreen);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(
                      height: 12.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Next Button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    ownerCompleteProfileController.isOwnerShopDetails.value
                        ? const CustomLoader()
                        : CustomButton(
                            isRadius: true,
                            onTap: () {
                              if (formKey.currentState!.validate()) {
                                if (addressController.destinationLatLng.value ==
                                    null) {
                                  toastMessage(
                                      message:
                                          'Please select a valid address from the suggestions.'
                                              .tr);
                                  return;
                                }
                                if (selectedCategoryId == null) {
                                  toastMessage(
                                      message:
                                          'Please select a valid shop category.'
                                              .tr);
                                  return;
                                }
                                if (ownerCompleteProfileController
                                    .multiImageFiles.isEmpty) {
                                  toastMessage(
                                      message:
                                          'Please upload at least one shop picture.'
                                              .tr);
                                  return;
                                }
                                if (!authController.isRemember.value) {
                                  toastMessage(
                                      message:
                                          'Please agree to the terms and conditions.'
                                              .tr);
                                  return;
                                }
                                ownerCompleteProfileController
                                    .ownerCompleteShopDetails(
                                        shopCategory:
                                            ownerCompleteProfileController
                                                .shopCategoryController.text,
                                        shopCategoryId:
                                            selectedCategoryId.toString(),
                                        coordinates: addressController
                                            .destinationLatLng.value!,
                                        phoneCode: phoneCode);
                              }
                            },
                            title: AppStrings.next.tr,
                          ),
                    SizedBox(
                      height: 12.h,
                    ),

                    ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Rich Text💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                    Center(
                      child: CustomRichTextLink(
                        firstText: "${AppStrings.alreadyHavaAnAccount.tr} ",
                        linkText: AppStrings.login.tr,
                        onTap: () {
                          Get.toNamed(AppRoute.signInScreen);
                        },
                      ),
                    ),
                  ],
                ),
              ));
        }),
      ),
    );
  }

  void _showGenderPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.bodyGrayLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CustomText(
                    text: AppStrings.selectGender.tr,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: CustomText(
                    text: 'Male'.tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    ownerCompleteProfileController.genderController.text =
                        'Male';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: CustomText(
                    text: 'Female'.tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    ownerCompleteProfileController.genderController.text =
                        'Female';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: CustomText(
                    text: 'Others'.tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    ownerCompleteProfileController.genderController.text =
                        'Others';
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

  void _showPaymentPreference(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.bodyGrayLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CustomText(
                    text: AppStrings.paymentPreference.tr,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: CustomText(
                    text: 'Online-Only'.tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    ownerCompleteProfileController
                        .paymentPreferenceController.text = 'online-only';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: CustomText(
                    text: 'Cash only'.tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    ownerCompleteProfileController
                        .paymentPreferenceController.text = 'cash-only';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: CustomText(
                    text: 'Both'.tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  onTap: () {
                    ownerCompleteProfileController
                        .paymentPreferenceController.text = 'both';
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
