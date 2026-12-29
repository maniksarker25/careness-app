import 'package:carenes/app/global/widgets/social_sign_in/social_sign_in_buttons.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_rich_text/custom_rich_text.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final AuthController authController = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  bool isDetectingCountry = true;
  bool isAgreedToTerms = false;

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
      setState(() {
        isDetectingCountry = false;
        authController.phoneCode.value = result.phoneCode;
        authController.phoneFlag.value = result.flagEmoji;
        if (authController.countryController.text.isEmpty) {
          authController.countryController.text = result.country.name;
          authController.countryFlag.value = result.flagEmoji;
          authController.selectedCountryCode = result.country.countryCode;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final UserRole role = UserRole.parse(Get.arguments);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.secondaryDark,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        title: CustomText(
          text: role == UserRole.shopOwner
              ? "Shop Owner Registration".tr
              : "Create Account".tr,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryDark,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Obx(() {
            return Form(
              key: formKey,
              child: Column(
                children: [
                  ///: <<<<<<====== Header & Branding ======>>>>>>
                  Center(
                    child: Column(
                      children: [
                        Assets.images.carenes.image(
                          height: 40.h,
                          fit: BoxFit.contain,
                        ),
                        Gap(10.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color:
                                  AppColors.primaryColor.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                role == UserRole.shopOwner
                                    ? Icons.storefront_rounded
                                    : Icons.person_rounded,
                                size: 15.sp,
                                color: AppColors.primaryColor,
                              ),
                              Gap(6.w),
                              Text(
                                role == UserRole.shopOwner
                                    ? "Shop Owner"
                                    : "Customer",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Gap(8.h),
                        CustomText(
                          text: role == UserRole.shopOwner
                              ? "Register your salon to manage bookings & grow"
                              : "Sign up to discover and book premier beauty services",
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.bodyGrayMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Gap(24.h),

                  ///: <<<<<<====== First & Last Name (2 Columns) ======>>>>>>
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          hintText: AppStrings.firstName.tr,
                          cursorColor: AppColors.primaryColor,
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            size: 20,
                            color: AppColors.bodyGrayMedium,
                          ),
                          textEditingController:
                              authController.firstNameController,
                          validator: (value) {
                            if (value == null ||
                                value.toString().trim().isEmpty) {
                              return AppStrings.fieldCantBeEmpty.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: CustomTextField(
                          hintText: AppStrings.lastName.tr,
                          cursorColor: AppColors.primaryColor,
                          prefixIcon: const Icon(
                            Icons.person_outline_rounded,
                            size: 20,
                            color: AppColors.bodyGrayMedium,
                          ),
                          textEditingController:
                              authController.lastNameController,
                          validator: (value) {
                            if (value == null ||
                                value.toString().trim().isEmpty) {
                              return AppStrings.fieldCantBeEmpty.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  Gap(12.h),

                  ///: <<<<<<====== Email ======>>>>>>
                  CustomTextField(
                    hintText: AppStrings.email.tr,
                    cursorColor: AppColors.primaryColor,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      size: 20,
                      color: AppColors.bodyGrayMedium,
                    ),
                    textEditingController: authController.signUpEmailController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.enterValidEmail.tr;
                      } else if (!AppStrings.emailRegexp.hasMatch(
                          authController.signUpEmailController.text.trim())) {
                        return AppStrings.enterValidEmail.tr;
                      } else {
                        return null;
                      }
                    },
                  ),
                  Gap(12.h),

                  ///: <<<<<<====== Phone, Gender, Address (Customer only) ======>>>>>>
                  if (role == UserRole.customer) ...[
                    ///: Phone Number
                    CustomTextField(
                      hintText: AppStrings.phoneNumber.tr,
                      cursorColor: AppColors.primaryColor,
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
                              authController.phoneFlag.value =
                                  country.flagEmoji;
                            },
                          );
                        },
                      ),
                      textEditingController:
                          authController.phoneNumberController,
                      validator: (value) {
                        if (value == null || value.toString().trim().isEmpty) {
                          return AppStrings.fieldCantBeEmpty.tr;
                        }
                        return null;
                      },
                    ),
                    Gap(12.h),

                    ///: Gender and Age (2 Columns - Optional for GDPR minimisation)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ///: Gender
                        Expanded(
                          child: CustomTextField(
                            readOnly: true,
                            onTap: () {
                              _showGenderPicker(context);
                            },
                            prefixIcon: const Icon(
                              Icons.wc_rounded,
                              size: 20,
                              color: AppColors.bodyGrayMedium,
                            ),
                            hintText: authController
                                    .genderController.text.isEmpty
                                ? "${AppStrings.selectGender.tr} (${'optional'.tr})"
                                : authController.genderController.text,
                            textEditingController:
                                authController.genderController,
                            validator: (_) => null,
                            suffixIcon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.bodyGrayMedium,
                            ),
                          ),
                        ),
                        Gap(12.w),

                        ///: Age
                        Expanded(
                          child: CustomTextField(
                            hintText: "${AppStrings.age.tr} (${'optional'.tr})",
                            cursorColor: AppColors.primaryColor,
                            keyboardType: TextInputType.number,
                            prefixIcon: const Icon(
                              Icons.cake_outlined,
                              size: 20,
                              color: AppColors.bodyGrayMedium,
                            ),
                            textEditingController: authController.ageController,
                            validator: (_) => null,
                          ),
                        ),
                      ],
                    ),
                    Gap(12.h),

                    ///: Address (Optional for customer)
                    CustomTextField(
                      hintText: "${AppStrings.address.tr} (${'optional'.tr})",
                      cursorColor: AppColors.primaryColor,
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        size: 20,
                        color: AppColors.bodyGrayMedium,
                      ),
                      textEditingController: authController.addressController,
                      validator: (_) => null,
                    ),
                    Gap(12.h),
                  ],

                  ///: <<<<<<====== City & Country (2 Columns) ======>>>>>>
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextField(
                          hintText: AppStrings.city.tr,
                          cursorColor: AppColors.primaryColor,
                          prefixIcon: const Icon(
                            Icons.location_city_outlined,
                            size: 20,
                            color: AppColors.bodyGrayMedium,
                          ),
                          textEditingController: authController.cityController,
                          validator: (value) {
                            if (role != UserRole.customer &&
                                (value == null ||
                                    value.toString().trim().isEmpty)) {
                              return AppStrings.fieldCantBeEmpty.tr;
                            }
                            return null;
                          },
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: CustomTextField(
                          readOnly: true,
                          onTap: () {
                            showCountryPicker(
                              context: context,
                              showPhoneCode: false,
                              countryListTheme: CountryListThemeData(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20.r),
                                ),
                                inputDecoration: InputDecoration(
                                  hintText: 'Search country...'.tr,
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    color: AppColors.primaryColor,
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xffF6F8F8),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                              onSelect: (Country country) {
                                authController.countryController.text =
                                    country.name;
                                authController.selectedCountryCode =
                                    country.countryCode;
                                authController.countryFlag.value =
                                    country.flagEmoji;
                                authController.phoneCode.value =
                                    "+${country.phoneCode}";
                                authController.phoneFlag.value =
                                    country.flagEmoji;
                              },
                            );
                          },
                          prefixIcon: authController
                                  .countryFlag.value.isNotEmpty
                              ? Padding(
                                  padding:
                                      EdgeInsets.only(left: 12.w, right: 6.w),
                                  child: Center(
                                    widthFactor: 1.0,
                                    child: Text(
                                      authController.countryFlag.value,
                                      style: TextStyle(fontSize: 20.sp),
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.flag_outlined,
                                  size: 20,
                                  color: AppColors.bodyGrayMedium,
                                ),
                          hintText: AppStrings.country.tr,
                          textEditingController:
                              authController.countryController,
                          validator: (value) {
                            if (role != UserRole.customer &&
                                (value == null ||
                                    value.toString().trim().isEmpty)) {
                              return AppStrings.fieldCantBeEmpty.tr;
                            }
                            return null;
                          },
                          suffixIcon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.bodyGrayMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Gap(12.h),

                  ///: <<<<<<====== Password ======>>>>>>
                  CustomTextField(
                    isPassword: true,
                    cursorColor: AppColors.primaryColor,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                      color: AppColors.bodyGrayMedium,
                    ),
                    hintText: AppStrings.password.tr,
                    textEditingController:
                        authController.signUpPasswordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.fieldCantBeEmpty.tr;
                      } else if (value.length < 8) {
                        return AppStrings.passwordMinLength.tr;
                      } else {
                        return null;
                      }
                    },
                  ),
                  CustomText(
                    text: AppStrings.passwordRuleHint.tr,
                    fontSize: 12,
                    color: Colors.grey[600]!,
                    top: 4,
                    textAlign: TextAlign.start,
                  ),
                  Gap(12.h),

                  ///: <<<<<<====== Confirm Password ======>>>>>>
                  CustomTextField(
                    isPassword: true,
                    cursorColor: AppColors.primaryColor,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                      color: AppColors.bodyGrayMedium,
                    ),
                    hintText: AppStrings.confirmPassword.tr,
                    textEditingController:
                        authController.confirmPasswordController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.fieldCantBeEmpty.tr;
                      } else if (value !=
                          authController.signUpPasswordController.text) {
                        return "Password should match".tr;
                      }
                      return null;
                    },
                  ),
                  Gap(12.h),

                  ///: <<<<<<====== Terms and Privacy Consent ======>>>>>>
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: isAgreedToTerms,
                          checkColor: AppColors.white,
                          activeColor: AppColors.primaryColor,
                          onChanged: (value) {
                            setState(() {
                              isAgreedToTerms = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              CustomText(
                                text: "${'I agree to the'.tr} ",
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.bodyGrayHigh,
                              ),
                              GestureDetector(
                                onTap: () => Get.toNamed(AppRoute.termsScreen),
                                child: CustomText(
                                  text: 'terms and conditions'.tr,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              CustomText(
                                text: " ${'and'.tr} ",
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.bodyGrayHigh,
                              ),
                              GestureDetector(
                                onTap: () =>
                                    Get.toNamed(AppRoute.privacyScreen),
                                child: CustomText(
                                  text: AppStrings.privacyPolicy.tr,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gap(12.h),

                  ///: <<<<<<====== Sign Up Button ======>>>>>>
                  authController.isSignUpCustomerLoading.value ||
                          authController.isSignUpClientLoading.value
                      ? const Center(child: CustomLoader())
                      : CustomButton(
                          height: 50,
                          isRadius: true,
                          onTap: () {
                            if (formKey.currentState!.validate()) {
                              if (!isAgreedToTerms) {
                                toastMessage(
                                  message:
                                      'Please agree to the terms and privacy policy.'
                                          .tr,
                                );
                                return;
                              }
                              if (role == UserRole.customer) {
                                authController.signUpCustomer();
                              } else if (role == UserRole.shopOwner) {
                                authController.signUpClient();
                              }
                            }
                          },
                          title: AppStrings.signUp.tr,
                        ),

                  ///: <<<<<<====== Google / Apple (R-05) ======>>>>>>
                  SocialSignInButtons(
                    role: role == UserRole.shopOwner ? 'client' : 'customer',
                    canStart: () {
                      if (!isAgreedToTerms) {
                        toastMessage(
                          message:
                              'Please agree to the terms and privacy policy.'.tr,
                        );
                        return false;
                      }
                      return true;
                    },
                  ),
                  Gap(18.h),

                  ///: <<<<<<====== Login Link ======>>>>>>
                  CustomRichTextLink(
                    firstText: AppStrings.alreadyHavaAnAccount.tr,
                    linkText: AppStrings.login.tr,
                    onTap: () {
                      Get.toNamed(AppRoute.signInScreen);
                    },
                  ),
                  Gap(16.h),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  void _showGenderPicker(BuildContext context) {
    final List<String> genders = ['Male', 'Female', 'Others'];
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.veryLightGray,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                Gap(16.h),
                CustomText(
                  text: AppStrings.selectGender.tr,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryDark,
                ),
                Gap(14.h),
                ...genders.map(
                  (gender) => ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    title: Text(
                      gender.tr,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight:
                            authController.genderController.text == gender
                                ? FontWeight.w600
                                : FontWeight.w400,
                        color: authController.genderController.text == gender
                            ? AppColors.primaryColor
                            : AppColors.black,
                      ),
                    ),
                    trailing: authController.genderController.text == gender
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryColor,
                          )
                        : null,
                    onTap: () {
                      authController.genderController.text = gender;
                      Navigator.pop(context);
                    },
                  ),
                ),
                Gap(8.h),
              ],
            ),
          ),
        );
      },
    );
  }
}
