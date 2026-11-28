import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'dart:io';

import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/shop_category_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';

class OwnerCompleteProfileController extends GetxController {
  /// Shop Details
  final shopNameController = TextEditingController();
  final shopAddressController = TextEditingController();
  final shopCategoryController = TextEditingController();
  final shopPhoneNumberController = TextEditingController();
  final genderController = TextEditingController();
  final paymentPreferenceController = TextEditingController();

  RxList<File> multiImageFiles = <File>[].obs; // List to store images
  RxBool isOwnerShopDetails = false.obs;

  // pick multiple images with a strict maximum limit of 4
  Future<void> selectMultipleImages() async {
    const int maxPictures = 4;
    final int remainingSlots = maxPictures - multiImageFiles.length;

    // Reject picking if the user has already reached the maximum limit
    if (remainingSlots <= 0) {
      toastMessage(
        message: "You can only upload up to 4 shop pictures".tr,
      );
      return;
    }

    final ImagePicker picker = ImagePicker();
    final List<XFile> selectedImages =
        await picker.pickMultiImage(imageQuality: 85);

    if (selectedImages.isNotEmpty) {
      // Warn user if selection exceeded the remaining available slots
      if (selectedImages.length > remainingSlots) {
        toastMessage(
          message: "Only 4 pictures allowed in total".tr,
        );
      }

      // Append up to the allowed remaining slots to preserve existing choices
      for (final image in selectedImages.take(remainingSlots)) {
        multiImageFiles.add(File(image.path));
      }
    } else {
      if (kDebugMode) debugPrint("No images selected");
    }
  }

  /// Method to submit shop details
  /// Method to submit shop details
  Future<void> ownerCompleteShopDetails({
    Map<String, String>? header,
    required String shopCategory,
    required String shopCategoryId,
    required LatLng coordinates, // Pass dynamic coordinates
    String? phoneCode,
  }) async {
    isOwnerShopDetails.value = true;
    update();

    try {
      // Prepare the location object dynamically
      Map<String, dynamic> cordinator = {
        "type": "Point",
        "coordinates": [
          coordinates.longitude,
          coordinates.latitude
        ] // Use dynamic coordinates
      };

      String fullPhoneNumber = (phoneCode != null && phoneCode.isNotEmpty)
          ? CountryDetectorHelper.formatFullPhoneNumber(
              shopPhoneNumberController.text, phoneCode)
          : shopPhoneNumberController.text.trim();

      String formattedGender = genderController.text.trim();
      if (formattedGender.toLowerCase() == 'male' ||
          formattedGender.toLowerCase() == 'männlich') {
        formattedGender = 'Male';
      } else if (formattedGender.toLowerCase() == 'female' ||
          formattedGender.toLowerCase() == 'weiblich') {
        formattedGender = 'Female';
      } else if (formattedGender.toLowerCase() == 'other' ||
          formattedGender.toLowerCase() == 'others' ||
          formattedGender.toLowerCase() == 'divers') {
        formattedGender = 'Others';
      } else {
        formattedGender = 'Others';
      }

      // Prepare the body for the API
      Map<String, dynamic> body = {
        "phoneNumber": fullPhoneNumber,
        "shopName": shopNameController.text,
        "shopCategory": shopCategory,
        "shopCategoryId": shopCategoryId,
        "shopGenderCategory": formattedGender,
        "paymentPreferences": paymentPreferenceController.text,
        "location": cordinator,
        "address": shopAddressController.text
        // Add the location
      };

      // Handle multipart file uploads for images
      List<MultipartBody> multipartBodies = multiImageFiles
          .map((file) => MultipartBody("shop_image", file))
          .toList();

      // Make the API call
      var response = await ApiClient.patchMultipartData(
        ApiUrl.clientAddShopDetails,
        {'data': jsonEncode(body)},
        multipartBody: multipartBodies,
      );

      // Handle the response
      if (response.statusCode == 200) {
        isOwnerShopDetails.value = false;
        refresh();

        // Navigate to the next screen
        Get.offAllNamed(AppRoute.ownerHomeScreen);

        // Show success message
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        // Handle API error
        isOwnerShopDetails.value = false;
        refresh();
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      // Handle exceptions
      if (kDebugMode) debugPrint("Error: $e");
      isOwnerShopDetails.value = false;
      Get.snackbar(
        "Error",
        "An error occurred while submitting shop details. Please try again.",
      );
    }
  }
//   Future<void> ownerCompleteShopDetails(
//       {Map<String, String>? header,
//       required String shopCategory,
//       required String shopCategoryId}) async {
//     isOwnerShopDetails.value = true;
//     update();
//
//     try {
//       Map<String, dynamic> cordinator = {
//         "type": "Point",
//         "coordinates": [90.279239, 23.780573] // Latitude and Longitude
//       };
//
// // Use Map<String, dynamic> to accommodate the location object
//       Map<String, dynamic> body = {
//         "phoneNumber": shopPhoneNumberController.text,
//         "shopName": shopNameController.text,
//         "shopCategory": shopCategory,
//         "shopCategoryId": shopCategoryId,
//         "shopGenderCategory": genderController.text,
//         "paymentPreferences": paymentPreferenceController.text,
//         "location": cordinator,
//       };
//
//
//       List<MultipartBody> multipartBodies = multiImageFiles
//           .map((file) => MultipartBody("shop_image", file))
//           .toList();
//
//       var response = await ApiClient.patchMultipartData(
//         ApiUrl.clientAddShopDetails,
//         {'data': jsonEncode(body)},
//         multipartBody: multipartBodies,
//       );
//
//       if (response.statusCode == 200) {
//         isOwnerShopDetails.value = false;
//         refresh();
//
//         Get.offAllNamed(AppRoute.ownerShopBankDetails);
//         toastMessage(message: response.body["message"]);
//       } else {
//         isOwnerShopDetails.value = false;
//         refresh();
//         ApiChecker.checkApi(response);
//       }
//     } catch (e) {
//       debugPrint("Error: $e");
//       isOwnerShopDetails.value = false;
//     }
//   }

  /// Fetch Shop Categories
  Rx<Status> rxRequestStatus = Status.loading.obs;
  RxList<ShopCategoryList> myShopCategoryList = <ShopCategoryList>[].obs;

  Future<void> getMyShopCategory() async {
    rxRequestStatus.value = Status.loading;

    try {
      var response = await ApiClient.getData(ApiUrl.getShopCategory);
      if (response.statusCode == 200) {
        myShopCategoryList.value = List<ShopCategoryList>.from(
          response.body["data"]['result']
              .map((x) => ShopCategoryList.fromJson(x)),
        );

        rxRequestStatus.value = Status.completed;
      } else {
        rxRequestStatus.value = Status.error;
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      rxRequestStatus.value = Status.error;
      toastMessage(message: "Failed to fetch categories.".tr);
    }
  }

  // initialize controller and enforce max pictures limit
  @override
  void onInit() {
    super.onInit();
    getMyShopCategory();
    // Ensure memory state does not retain more than 4 images from previous runs
    if (multiImageFiles.length > 4) {
      multiImageFiles.value = multiImageFiles.take(4).toList();
    }
  }
}
