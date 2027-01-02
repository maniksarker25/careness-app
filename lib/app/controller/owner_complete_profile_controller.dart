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
  final shopNameController = TextEditingController();
  final shopAddressController = TextEditingController();
  final shopCategoryController = TextEditingController();
  final shopPhoneNumberController = TextEditingController();
  final genderController = TextEditingController();
  final paymentPreferenceController = TextEditingController();

  RxList<File> multiImageFiles = <File>[].obs;
  RxBool isOwnerShopDetails = false.obs;

  // Max 4 images
  Future<void> selectMultipleImages() async {
    const int maxPictures = 4;
    final int remainingSlots = maxPictures - multiImageFiles.length;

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
      if (selectedImages.length > remainingSlots) {
        toastMessage(
          message: "Only 4 pictures allowed in total".tr,
        );
      }

      for (final image in selectedImages.take(remainingSlots)) {
        multiImageFiles.add(File(image.path));
      }
    } else {
      if (kDebugMode) debugPrint("No images selected");
    }
  }

  Future<void> ownerCompleteShopDetails({
    Map<String, String>? header,
    required String shopCategory,
    required String shopCategoryId,
    required LatLng coordinates,
    String? phoneCode,
  }) async {
    isOwnerShopDetails.value = true;
    update();

    try {
      Map<String, dynamic> cordinator = {
        "type": "Point",
        "coordinates": [
          coordinates.longitude,
          coordinates.latitude
        ]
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

      Map<String, dynamic> body = {
        "phoneNumber": fullPhoneNumber,
        "shopName": shopNameController.text,
        "shopCategory": shopCategory,
        "shopCategoryId": shopCategoryId,
        "shopGenderCategory": formattedGender,
        "paymentPreferences": paymentPreferenceController.text,
        "location": cordinator,
        "address": shopAddressController.text
      };

      List<MultipartBody> multipartBodies = multiImageFiles
          .map((file) => MultipartBody("shop_image", file))
          .toList();

      var response = await ApiClient.patchMultipartData(
        ApiUrl.clientAddShopDetails,
        {'data': jsonEncode(body)},
        multipartBody: multipartBodies,
      );

      if (response.statusCode == 200) {
        isOwnerShopDetails.value = false;
        refresh();

        Get.offAllNamed(AppRoute.ownerHomeScreen);

        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        isOwnerShopDetails.value = false;
        refresh();
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error: $e");
      isOwnerShopDetails.value = false;
      Get.snackbar(
        "Error",
        "An error occurred while submitting shop details. Please try again.",
      );
    }
  }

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

  // Enforce the picture limit
  @override
  void onInit() {
    super.onInit();
    getMyShopCategory();
    // Drop anything above 4 left from earlier runs
    if (multiImageFiles.length > 4) {
      multiImageFiles.value = multiImageFiles.take(4).toList();
    }
  }
}
