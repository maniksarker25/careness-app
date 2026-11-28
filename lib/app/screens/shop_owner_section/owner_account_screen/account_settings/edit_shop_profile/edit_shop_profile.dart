import 'package:carenes/app/controller/owner_complete_profile_controller.dart';
import 'package:carenes/app/controller/address_controller.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:carenes/app/data/models/place_search_model.dart';
import 'package:carenes/app/data/services/google_places_service.dart';
import 'package:get/get.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_from_card/custom_from_card.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:gap/gap.dart';

class EditShopProfile extends StatefulWidget {
  const EditShopProfile({super.key});

  @override
  _EditShopProfileState createState() => _EditShopProfileState();
}

class _EditShopProfileState extends State<EditShopProfile> {
  final AddressController addressController =
      Get.isRegistered<AddressController>()
          ? Get.find<AddressController>()
          : Get.put(AddressController());

  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);
  final OwnerCompleteProfileController ownerCompleteProfileController =
      Get.isRegistered<OwnerCompleteProfileController>()
          ? Get.find<OwnerCompleteProfileController>()
          : Get.put(OwnerCompleteProfileController());
  bool isDropdownVisible = false;
  String? selectedCategoryId;
  final SuggestionsController<PlaceSearchModel> _addressSuggestionsController =
      SuggestionsController<PlaceSearchModel>();
  String? _selectedAddress;

  @override
  void dispose() {
    _addressSuggestionsController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (ownerCompleteProfileController.myShopCategoryList.isEmpty) {
      ownerCompleteProfileController.getMyShopCategory();
    }
    profileController.initControllers();
    selectedCategoryId = profileController.selectedCategoryId;
    if (profileController.shopAddressController.text.isNotEmpty) {
      _selectedAddress = profileController.shopAddressController.text.trim();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡editShopProfile appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
      appBar: CustomAppBar(
        appBarContent: AppStrings.editShopProfile.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: SingleChildScrollView(
          child: Obx(() {
            final List<String> existingImages =
                profileController.existingShopImages;
            final int existingCount = existingImages.length;
            final int localCount = profileController.multiImageFiles.length;
            final int totalImages = existingCount + localCount;
            final int itemCount = totalImages < 4 ? totalImages + 1 : 4;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Shop Pictures (max 4)
                CustomText(
                  text: 'Shop Pictures (max 4)'.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: AppColors.secondaryDark,
                  bottom: 10,
                ),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Multi Image💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    if (index < existingCount) {
                      // Display existing server image with remove & replace options
                      final String imagePath = existingImages[index];
                      final String fullImageUrl = imagePath.startsWith('http')
                          ? imagePath
                          : "${ApiUrl.networkUrl}$imagePath";

                      return Stack(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                profileController.replaceExistingImage(index),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CustomNetworkImage(
                                imageUrl: fullImageUrl,
                                borderRadius: BorderRadius.circular(8),
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),
                          ),
                          // Edit overlay badge at bottom-left
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: GestureDetector(
                              onTap: () =>
                                  profileController.replaceExistingImage(index),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: AppColors.white,
                                  size: 13,
                                ),
                              ),
                            ),
                          ),
                          // Remove button at top-right
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                profileController.existingShopImages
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
                    } else if (index < totalImages) {
                      // Display newly added local file with remove & replace options
                      final int localIndex = index - existingCount;
                      return Stack(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                profileController.replaceLocalImage(localIndex),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                profileController.multiImageFiles[localIndex],
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            ),
                          ),
                          // Edit overlay badge at bottom-left
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: GestureDetector(
                              onTap: () => profileController
                                  .replaceLocalImage(localIndex),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit,
                                  color: AppColors.white,
                                  size: 13,
                                ),
                              ),
                            ),
                          ),
                          // Remove button at top-right
                          Positioned(
                            top: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () {
                                profileController.multiImageFiles
                                    .removeAt(localIndex);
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
                      // Add Image Button
                      return GestureDetector(
                        onTap: profileController.selectMultipleImages,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.add_photo_alternate_outlined,
                              color: AppColors.secondaryDark,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                ),

                const SizedBox(height: 15),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Shop Name💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                CustomFromCard(
                  hinText: AppStrings.enterYourShopName.tr,
                  title: AppStrings.shopName.tr,
                  controller: profileController.shopNameController,
                  validator: (value) {
                    return null;
                  },
                ),
                Gap(16.h),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Address💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                CustomText(
                  color: AppColors.secondaryDark,
                  text: AppStrings.address.tr,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  bottom: 8,
                ),
                TypeAheadField<PlaceSearchModel>(
                  suggestionsController: _addressSuggestionsController,
                  controller: profileController.shopAddressController,
                  hideOnSelect: true,
                  hideOnUnfocus: true,
                  builder: (context, controller, focusNode) => TextFormField(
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
                        borderSide:
                            const BorderSide(color: AppColors.bodyGrayLight),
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
                    await addressController.selectPlace(suggestion.description,
                        profileController.shopAddressController);
                    if (addressController.destinationLatLng.value != null) {
                      profileController.latitude =
                          addressController.destinationLatLng.value!.latitude;
                      profileController.longitude =
                          addressController.destinationLatLng.value!.longitude;
                    }
                  },
                  decorationBuilder: (context, child) => Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(8),
                    child: child,
                  ),
                  debounceDuration: const Duration(milliseconds: 300),
                ),

                Gap(16.h),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡shopCategory💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                CustomText(
                  text: AppStrings.shopCategory.tr,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryDark,
                  fontSize: 16,
                  bottom: 6,
                ),

                Gap(16.h),
                Obx(() {
                  if (ownerCompleteProfileController.rxRequestStatus.value ==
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
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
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
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                    ),
                    hint: Text(AppStrings.selectServiceCategory.tr,
                        style:
                            const TextStyle(color: AppColors.bodyGrayMedium)),
                    value: selectedCategoryId,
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
                          style:
                              const TextStyle(color: AppColors.secondaryDark),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          selectedCategoryId = newValue;
                          var selectedCategory = ownerCompleteProfileController
                              .myShopCategoryList
                              .firstWhere((element) => element.id == newValue);
                          profileController.shopCategoryController.text =
                              selectedCategory.categoryName ?? "";
                          profileController.selectedCategoryId = newValue;
                        });
                      }
                    },
                  );
                }),
                Gap(16.h),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡businessHours button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                CustomText(
                  text: AppStrings.businessHours.tr,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryDark,
                  fontSize: 16,
                  bottom: 6,
                ),
                CustomTextField(
                  onTap: () {
                    Get.toNamed(AppRoute.businessHours);
                  },
                  readOnly: true,
                  suffixIcon: const Icon(CupertinoIcons.arrow_up_right),
                  hintText: AppStrings.selectHours.tr,
                ),
                Gap(50.h),

                ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Save button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                profileController.isShopEdit.value
                    ? const CustomLoader()
                    : CustomButton(
                        isRadius: true,
                        onTap: profileController.editShopProfile,
                        title: AppStrings.save.tr,
                      ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
