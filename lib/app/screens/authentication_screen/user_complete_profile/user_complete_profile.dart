import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class UserCompleteProfile extends StatefulWidget {
  const UserCompleteProfile({super.key});

  @override
  State<UserCompleteProfile> createState() => _UserCompleteProfileState();
}

class _UserCompleteProfileState extends State<UserCompleteProfile> {
  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  bool isDetectingCountry = true;

  @override
  void initState() {
    super.initState();
    _detectInitialCountry();
  }

  Future<void> _detectInitialCountry() async {
    setState(() {
      isDetectingCountry = true;
    });
    final result = await CountryDetectorHelper.detectCountry(
      existingPhone: authController.phoneNumberController.text,
      countryNameOrCode: authController.countryController.text,
    );
    if (mounted) {
      authController.phoneCode.value = result.phoneCode;
      authController.phoneFlag.value = result.flagEmoji;
      if (authController.countryController.text.isEmpty) {
        authController.countryController.text = result.country.name;
        authController.countryFlag.value = result.flagEmoji;
        authController.selectedCountryCode = result.country.countryCode;
      }
      if (result.localNumber.isNotEmpty &&
          result.localNumber != authController.phoneNumberController.text) {
        authController.phoneNumberController.text = result.localNumber;
      }
      setState(() {
        isDetectingCountry = false;
      });
    }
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
        actions: [
          // Allow customer to skip completing optional profile details
          TextButton(
            onPressed: () {
              authController.customerProfileTextFieldClear();
              Get.offAllNamed(AppRoute.signInScreen);
            },
            child: CustomText(
              text: "Skip".tr,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
          ),
        ],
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
                    text: AppStrings.personalDetails.tr,
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    color: AppColors.black,
                    bottom: 8,
                  ),
                  CustomText(
                    text: "All fields below are optional".tr,
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    color: AppColors.bodyGrayMedium,
                    bottom: 12,
                  ),

                  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Phone Number💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                  CustomTextField(
                    hintText: "${AppStrings.phoneNumber.tr} (${'optional'.tr})",
                    keyboardType: TextInputType.phone,
                    prefixIcon: CountryCodePrefix(
                      phoneCode: authController.phoneCode.value,
                      flagEmoji: authController.phoneFlag.value,
                      isLoading: isDetectingCountry,
                      onTap: () {
                        CountryDetectorHelper.showCountryPickerModal(
                          context,
                          onSelect: (Country country) {
                            authController.phoneCode.value =
                                "+${country.phoneCode}";
                            authController.phoneFlag.value = country.flagEmoji;
                          },
                        );
                      },
                    ),
                    textEditingController: authController.phoneNumberController,
                  ),
                  SizedBox(
                    height: 12.h,
                  ),

                  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Select Gender💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                  CustomTextField(
                    onTap: () {
                      _showGenderPicker(context);
                    },
                    readOnly: true,
                    hintText: authController.genderController.text.isEmpty
                        ? "${AppStrings.selectGender.tr} (${'optional'.tr})"
                        : authController.genderController.text,
                    textEditingController: authController.genderController,
                    suffixIcon: IconButton(
                      onPressed: () {
                        _showGenderPicker(context);
                      },
                      icon: const Icon(Icons.arrow_drop_down_outlined),
                    ),
                  ),

                  SizedBox(
                    height: 12.h,
                  ),

                  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡City And Country💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
                  CustomTextField(
                    readOnly: true,
                    onTap: () {
                      CountryDetectorHelper.showCountryPickerModal(
                        context,
                        showPhoneCode: false,
                        onSelect: (Country country) {
                          authController.countryController.text = country.name;
                          authController.countryFlag.value = country.flagEmoji;
                          authController.selectedCountryCode =
                              country.countryCode;
                          authController.phoneCode.value =
                              "+${country.phoneCode}";
                          authController.phoneFlag.value = country.flagEmoji;
                        },
                      );
                    },
                    hintText: "${AppStrings.country.tr} (${'optional'.tr})",
                    textEditingController: authController.countryController,
                    suffixIcon: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Assets.icons.downarrow.svg(),
                    ),
                  ),

                  SizedBox(
                    height: 100.h,
                  ),

                  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Next Button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

                  authController.isCustomerComplete.value
                      ? const CustomLoader()
                      : CustomButton(
                          isRadius: true,
                          onTap: () {
                            authController.customerCompleteProfile();
                          },
                          title: AppStrings.next.tr,
                        ),
                ],
              ),
            ),
          );
        }),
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
                    authController.genderController.text = 'Male';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Female'.tr),
                  onTap: () {
                    authController.genderController.text = 'Female';
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: Text('Others'.tr),
                  onTap: () {
                    authController.genderController.text = 'Others';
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
