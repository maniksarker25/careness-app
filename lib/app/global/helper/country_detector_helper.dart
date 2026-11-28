import 'dart:convert';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:carenes/app/utils/app_colors.dart';

class CountryDetectorResult {
  final Country country;
  final String phoneCode;
  final String flagEmoji;
  final String localNumber;

  CountryDetectorResult({
    required this.country,
    required this.phoneCode,
    required this.flagEmoji,
    required this.localNumber,
  });
}

class CountryDetectorHelper {
  /// Match country from a full phone number string
  static Country? matchCountryFromPhone(String phone) {
    String cleanPhone = phone.trim().replaceAll(' ', '').replaceAll('-', '');
    if (cleanPhone.startsWith('00')) {
      cleanPhone = '+${cleanPhone.substring(2)}';
    } else if (!cleanPhone.startsWith('+')) {
      cleanPhone = '+$cleanPhone';
    }
    for (int len = 4; len >= 1; len--) {
      if (cleanPhone.length > len) {
        String codeSub = cleanPhone.substring(1, 1 + len);
        Country? c = CountryParser.tryParsePhoneCode(codeSub);
        if (c != null) return c;
      }
    }
    return null;
  }

  /// Extracts the local phone number without the country code prefix
  static String extractLocalNumber(String fullPhone, String phoneCode) {
    String clean = fullPhone.trim();
    String cleanCode = phoneCode.replaceAll('+', '').trim();
    if (clean.startsWith('+$cleanCode')) {
      return clean.substring(('+$cleanCode').length).trim();
    } else if (clean.startsWith(cleanCode)) {
      return clean.substring(cleanCode.length).trim();
    } else if (clean.startsWith('00$cleanCode')) {
      return clean.substring(('00$cleanCode').length).trim();
    }
    return clean;
  }

  /// Formats the local number into a full international phone number
  static String formatFullPhoneNumber(String localNumber, String phoneCode) {
    String cleaned = localNumber.trim().replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (cleaned.isEmpty) return "";
    if (cleaned.startsWith('+')) return cleaned;

    String cleanPhoneCode = phoneCode.startsWith('+') ? phoneCode : '+$phoneCode';
    // Strip all leading zeros (e.g. 015259754290 -> 15259754290)
    cleaned = cleaned.replaceFirst(RegExp(r'^0+'), '');
    return "$cleanPhoneCode$cleaned";
  }

  /// Multi-tier detection: Phone -> Profile Country -> GPS Coordinates -> IP Geolocation -> Device GPS -> System Locale -> Fallback
  static Future<CountryDetectorResult> detectCountry({
    String? existingPhone,
    String? countryNameOrCode,
    double? latitude,
    double? longitude,
  }) async {
    Country? detectedCountry;
    String localNumber = existingPhone ?? "";

    try {
      // 1. From existing phoneNumber if available
      if (existingPhone != null && existingPhone.trim().isNotEmpty) {
        final phone = existingPhone.trim();
        detectedCountry = matchCountryFromPhone(phone);
        if (detectedCountry != null) {
          localNumber = extractLocalNumber(phone, detectedCountry.phoneCode);
        }
      }

      // 2. From country name or code
      if (detectedCountry == null &&
          countryNameOrCode != null &&
          countryNameOrCode.trim().isNotEmpty) {
        detectedCountry =
            CountryParser.tryParseCountryCode(countryNameOrCode.trim()) ??
                CountryParser.tryParseCountryName(countryNameOrCode.trim());
      }

      // 3. From coordinates passed in
      if (detectedCountry == null &&
          latitude != null &&
          longitude != null &&
          latitude != 0.0 &&
          longitude != 0.0) {
        try {
          List<Placemark> placemarks =
              await placemarkFromCoordinates(latitude, longitude);
          if (placemarks.isNotEmpty && placemarks.first.isoCountryCode != null) {
            detectedCountry = CountryParser.tryParseCountryCode(
                placemarks.first.isoCountryCode!);
          }
        } catch (_) {}
      }

      // 4. From IP Geolocation (instant & reliable regardless of device permission)
      if (detectedCountry == null) {
        try {
          final response = await http
              .get(Uri.parse('http://ip-api.com/json'))
              .timeout(const Duration(seconds: 3));
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data != null && data['countryCode'] != null) {
              detectedCountry = CountryParser.tryParseCountryCode(
                  data['countryCode'].toString());
            }
          }
        } catch (_) {}
      }

      // 5. From GPS / Current Position
      if (detectedCountry == null) {
        try {
          bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
          if (serviceEnabled) {
            LocationPermission permission = await Geolocator.checkPermission();
            if (permission == LocationPermission.always ||
                permission == LocationPermission.whileInUse) {
              Position? position = await Geolocator.getLastKnownPosition();
              position ??= await Geolocator.getCurrentPosition(
                desiredAccuracy: LocationAccuracy.low,
                timeLimit: const Duration(seconds: 3),
              );

              List<Placemark> placemarks = await placemarkFromCoordinates(
                position.latitude,
                position.longitude,
              );
              if (placemarks.isNotEmpty &&
                  placemarks.first.isoCountryCode != null) {
                detectedCountry = CountryParser.tryParseCountryCode(
                    placemarks.first.isoCountryCode!);
              }
            }
          }
        } catch (_) {}
      }

      // 6. From System Locale
      if (detectedCountry == null) {
        final localeCode = Get.deviceLocale?.countryCode ??
            WidgetsBinding.instance.platformDispatcher.locale.countryCode;
        if (localeCode != null && localeCode.isNotEmpty) {
          detectedCountry = CountryParser.tryParseCountryCode(localeCode);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error detecting country: $e");
    }

    // Default Fallback: United States (+1)
    detectedCountry ??= CountryParser.tryParseCountryCode("US") ??
        Country.worldWide;

    return CountryDetectorResult(
      country: detectedCountry,
      phoneCode: "+${detectedCountry.phoneCode}",
      flagEmoji: detectedCountry.flagEmoji,
      localNumber: localNumber,
    );
  }

  /// Show the standard themed country picker bottomsheet
  static void showCountryPickerModal(
    BuildContext context, {
    required ValueChanged<Country> onSelect,
    bool showPhoneCode = true,
  }) {
    showCountryPicker(
      context: context,
      showPhoneCode: showPhoneCode,
      countryListTheme: CountryListThemeData(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20.r),
        ),
        inputDecoration: InputDecoration(
          hintText: 'Search country or code...'.tr,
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
      onSelect: onSelect,
    );
  }
}

class CountryCodePrefix extends StatelessWidget {
  final String phoneCode;
  final String flagEmoji;
  final bool isLoading;
  final VoidCallback onTap;

  const CountryCodePrefix({
    super.key,
    required this.phoneCode,
    required this.flagEmoji,
    this.isLoading = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      child: Padding(
        padding: EdgeInsets.only(left: 12.w, right: 6.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: SizedBox(
                  width: 14.w,
                  height: 14.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                  ),
                ),
              ),
            ] else ...[
              Text(
                flagEmoji.isNotEmpty ? flagEmoji : "🇺🇸",
                style: TextStyle(fontSize: 18.sp),
              ),
              Gap(4.w),
              Text(
                phoneCode.isNotEmpty ? phoneCode : "+1",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryDark,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.bodyGrayMedium,
                size: 18,
              ),
            ],
            Container(
              height: 20.h,
              width: 1,
              margin: EdgeInsets.only(left: 4.w, right: 6.w),
              color: AppColors.veryLightGray,
            ),
          ],
        ),
      ),
    );
  }
}
