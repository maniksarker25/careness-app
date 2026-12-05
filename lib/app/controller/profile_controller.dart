import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'dart:io';

import 'package:carenes/app/data/models/profile_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';

class ProfileController extends GetxController {
  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡 Get Profile💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;
  Rx<ProfileData> profileData = ProfileData().obs;
  RxString humanReadableAddress =
      "Fetching address...".obs; // For storing the human-readable address

  /// reset all cached profile information on logout
  // Clears user model and address to avoid stale profile IDs across account switching
  void clearProfile() {
    profileData.value = ProfileData();
    humanReadableAddress.value = "";
    rxRequestStatus.value = Status.loading;
    SharePrefsHelper.remove(AppConstants.shopName);
  }

  // fetch profile data
  Future<void> getProfile() async {
    // Avoid making unauthenticated requests that trigger 401 unauthorized errors before login
    final String token =
        await SharePrefsHelper.getString(AppConstants.bearerToken);
    if (token.isEmpty) {
      setRxRequestStatus(Status.completed);
      return;
    }

    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getProfile);

    if (response.statusCode == 200) {
      profileData.value = ProfileData.fromJson(response.body["data"]);
      if (profileData.value.user != null &&
          profileData.value.user!.isNotEmpty) {
        await SharePrefsHelper.setString(
            AppConstants.userId, profileData.value.user!);
      }
      if (profileData.value.id != null && profileData.value.id!.isNotEmpty) {
        await SharePrefsHelper.setString(
            AppConstants.profileID, profileData.value.id!);
        await SharePrefsHelper.setString(
            AppConstants.shopId, profileData.value.id!);
      }
      if (profileData.value.shopName != null &&
          profileData.value.shopName!.isNotEmpty) {
        await SharePrefsHelper.setString(
            AppConstants.shopName, profileData.value.shopName!);
      }

      // Sync loaded user IDs with SocketChatController so chat sessions always use active profile
      if (Get.isRegistered<SocketChatController>()) {}

      setRxRequestStatus(Status.completed);
      if (profileData.value.location != null &&
          profileData.value.location!.coordinates != null) {
        await convertCoordinatesToAddress(
          profileData.value.location!.coordinates![1], // Latitude
          profileData.value.location!.coordinates![0], // Longitude
        );
      }
      refresh();

      initControllers();
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Edit owner Profile💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  // Convert coordinates to human-readable address
  Future<void> convertCoordinatesToAddress(
      double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        humanReadableAddress.value =
            "${place.street}, ${place.locality}, ${place.country}";
      } else {
        humanReadableAddress.value = "Address not found";
      }
    } catch (e) {
      humanReadableAddress.value = "Failed to fetch address";
    }
  }

  // Rx<ProfileData> profileData = ProfileData().obs;
  //
  // getProfile() async {
  //   setRxRequestStatus(Status.loading);
  //   refresh();
  //   var response = await ApiClient.getData(ApiUrl.getProfile);
  //
  //   if (response.statusCode == 200) {
  //     profileData.value = ProfileData.fromJson(response.body["data"]);
  //     setRxRequestStatus(Status.completed);
  //     refresh();
  //   } else {
  //     if (response.statusText == ApiClient.noInternetMessage) {
  //       setRxRequestStatus(Status.internetError);
  //     } else {
  //       setRxRequestStatus(Status.error);
  //     }
  //     ApiChecker.checkApi(response);
  //   }
  // }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Edit owner Profile💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final genderController = TextEditingController();
  final ownerAddressController = TextEditingController();
  final paypalEmailController = TextEditingController();

  RxString image = "".obs;

  bool _isPickingImage = false;

  Rx<File> imageFile = File("").obs;

  selectImage() async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? getImages =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (getImages != null) {
        imageFile.value = File(getImages.path);
        image.value = getImages.path;
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error picking image: $e");
    } finally {
      _isPickingImage = false;
    }
  }

  RxBool isProfileEdit = false.obs;

  Future<void> editProfile(
      {Map<String, String>? header, String? phoneCode}) async {
    isProfileEdit.value = true;
    update();
    try {
      String fullPhoneNumber = (phoneCode != null && phoneCode.isNotEmpty)
          ? CountryDetectorHelper.formatFullPhoneNumber(
              phoneNumberController.text, phoneCode)
          : phoneNumberController.text.trim();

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
      }

      var data = {
        "firstName": firstNameController.text,
        "lastName": lastNameController.text,
        "phoneNumber": fullPhoneNumber,
        "shopGenderCategory": formattedGender,
        "address": ownerAddressController.text,
      };
      var response = await ApiClient.patchMultipartData(ApiUrl.profileEdit, {
        'data': jsonEncode(data)
      }, multipartBody: [
        if (image.value.isNotEmpty && File(image.value).existsSync())
          MultipartBody("profile_image", File(image.value)),
      ]);

      if (response.statusCode == 200) {
        isProfileEdit.value = false;
        refresh();
        getProfile();
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        isProfileEdit.value = false;
        refresh();
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("============> $e");
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Edit Shop Profile💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final TextEditingController shopNameController = TextEditingController();
  final TextEditingController shopAddressController = TextEditingController();
  final TextEditingController shopCategoryController = TextEditingController();
  String? selectedCategoryId;
  double? latitude;
  double? longitude;

  void initControllers() {
    shopNameController.text = profileData.value.shopName ?? "";
    shopAddressController.text = profileData.value.address ?? "";
    shopCategoryController.text = profileData.value.shopCategory ?? "";
    selectedCategoryId = profileData.value.shopCategoryId;
    if (profileData.value.location != null &&
        profileData.value.location!.coordinates != null &&
        profileData.value.location!.coordinates!.length >= 2) {
      longitude = profileData.value.location!.coordinates![0];
      latitude = profileData.value.location!.coordinates![1];
    }
    existingShopImages.assignAll(profileData.value.shopImages ?? []);
    multiImageFiles.clear();

    firstNameController.text = profileData.value.firstName ?? "";
    lastNameController.text = profileData.value.lastName ?? "";
    phoneNumberController.text = profileData.value.phoneNumber ?? "";
    genderController.text =
        profileData.value.shopGenderCategory ?? profileData.value.gender ?? "";
    ownerAddressController.text = profileData.value.address ?? "";
    paypalEmailController.text = profileData.value.paypalEmail ?? "";

    userFirstNameController.text = profileData.value.firstName ?? "";
    userLastNameController.text = profileData.value.lastName ?? "";
    userPhoneNumberController.text = profileData.value.phoneNumber ?? "";
    userCountryController.text = profileData.value.country ?? "";
    userGenderController.text = profileData.value.gender ?? "";
    userAgeController.text = profileData.value.age ?? "";
    addressController.text = profileData.value.address ?? "";
  }

  // list to track server-hosted images that the owner has retained
  RxList<String> existingShopImages = <String>[].obs;

  RxList<File> multiImageFiles =
      <File>[].obs; // List to store multiple image files

  RxBool isShopEdit = false.obs;

  /// Method to pick multiple images respecting the 4-image maximum limit
  Future<void> selectMultipleImages() async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> selectedImages =
          await picker.pickMultiImage(imageQuality: 85);

      if (selectedImages.isNotEmpty) {
        final int currentTotal =
            existingShopImages.length + multiImageFiles.length;
        final int availableSlots = 4 - currentTotal;
        if (availableSlots > 0) {
          for (var image in selectedImages.take(availableSlots)) {
            multiImageFiles.add(File(image.path));
          }
        }
      } else {
        if (kDebugMode) debugPrint("No images selected");
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error picking multiple images: $e");
    } finally {
      _isPickingImage = false;
    }
  }

  /// Method to replace an existing server image at [index] with a newly picked file
  Future<void> replaceExistingImage(int index) async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        if (index >= 0 && index < existingShopImages.length) {
          existingShopImages.removeAt(index);
          multiImageFiles.add(File(picked.path));
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error replacing existing image: $e");
    } finally {
      _isPickingImage = false;
    }
  }

  /// Method to replace a newly picked local image at [index] with another file
  Future<void> replaceLocalImage(int index) async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked != null) {
        if (index >= 0 && index < multiImageFiles.length) {
          multiImageFiles[index] = File(picked.path);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error replacing local image: $e");
    } finally {
      _isPickingImage = false;
    }
  }

  /// Method to edit shop profile with multi-image support
  Future<void> editShopProfile({Map<String, String>? header}) async {
    isShopEdit.value = true;
    update();
    try {
      Map<String, dynamic> data = {
        "shopName": shopNameController.text,
        "address": shopAddressController.text,
        "shopCategory": shopCategoryController.text,
        "shopImages": existingShopImages.toList(),
      };

      if (selectedCategoryId != null && selectedCategoryId!.isNotEmpty) {
        data["shopCategoryId"] = selectedCategoryId!;
      }

      if (latitude != null && longitude != null) {
        Map<String, dynamic> cordinator = {
          "type": "Point",
          "coordinates": [longitude, latitude]
        };
        data["location"] = cordinator;
      }

      // Preparing multiple multipart bodies
      List<MultipartBody> multipartBodies = multiImageFiles
          .map((file) => MultipartBody("shop_image", file))
          .toList();

      var response = await ApiClient.patchMultipartData(
        ApiUrl.profileEdit,
        {'data': jsonEncode(data)},
        multipartBody: multipartBodies,
      );

      if (response.statusCode == 200) {
        multiImageFiles.clear();
        isShopEdit.value = false;
        refresh();
        await getProfile();
        existingShopImages.assignAll(profileData.value.shopImages ?? []);
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        isShopEdit.value = false;
        refresh();
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("============> $e");
      isShopEdit.value = false;
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Edit Customer Profile💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final userFirstNameController = TextEditingController();
  final userLastNameController = TextEditingController();
  final userPhoneNumberController = TextEditingController();
  final userCountryController = TextEditingController();
  final userGenderController = TextEditingController();
  final userAgeController = TextEditingController();
  final addressController = TextEditingController();

  RxString images = "".obs;

  Rx<File> imageFiles = File("").obs;

  selectImages() async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? getImages =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (getImages != null) {
        imageFiles.value = File(getImages.path);
        images.value = getImages.path;
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error picking single image: $e");
    } finally {
      _isPickingImage = false;
    }
  }

  RxBool isCustomerProfile = false.obs;

  Future<void> userProfileEdit(
      {Map<String, String>? header, String? phoneCode}) async {
    isCustomerProfile.value = true;
    update();

    try {
      String fullPhoneNumber = (phoneCode != null && phoneCode.isNotEmpty)
          ? CountryDetectorHelper.formatFullPhoneNumber(
              userPhoneNumberController.text, phoneCode)
          : userPhoneNumberController.text.trim();

      String formattedUserGender = userGenderController.text.trim();
      if (formattedUserGender.toLowerCase() == 'male' ||
          formattedUserGender.toLowerCase() == 'männlich') {
        formattedUserGender = 'Male';
      } else if (formattedUserGender.toLowerCase() == 'female' ||
          formattedUserGender.toLowerCase() == 'weiblich') {
        formattedUserGender = 'Female';
      } else if (formattedUserGender.toLowerCase() == 'other' ||
          formattedUserGender.toLowerCase() == 'others' ||
          formattedUserGender.toLowerCase() == 'divers') {
        formattedUserGender = 'Others';
      }

      // Prepare the data for the API
      var data = {
        "firstName": userFirstNameController.text,
        "lastName": userLastNameController.text,
        "phoneNumber": fullPhoneNumber,
        "country": userCountryController.text,
        "gender": formattedUserGender,
        "address": addressController.text,
        "age": userAgeController.text.trim(),
      };

      var response = await ApiClient.patchMultipartData(
        ApiUrl.customerProfileUpdate,
        data,
        multipartBody: [
          if (images.value.isNotEmpty)
            MultipartBody("profile_image", File(images.value)),
        ],
      );

      if (response.statusCode == 200) {
        isCustomerProfile.value = false;
        refresh();
        getProfile(); // Fetch updated profile details
        Get.back(); // Navigate back to the previous screen
        //toastMessage(message: response.body["message"]);
      } else {
        isCustomerProfile.value = false;
        refresh();
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error updating profile: $e");
      Get.snackbar("Error", "Failed to update profile. Please try again.");
    } finally {
      isCustomerProfile.value = false;
      update();
    }
  }
}
