import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'dart:io';

import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/my_staff_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:carenes/app/global/helper/country_detector_helper.dart';

class StaffController extends GetxController {
  //: <<<<<<======🗄️💡 Reactive Variables 💡🗄️>>>>>>>>===========
  RxBool isServiceLoading = false.obs;
  Rx<Status> rxRequestStatus = Status.loading.obs;

  //: <<<<<<======🗄️💡 My Staff 💡🗄️>>>>>>>>===========
  RxList<MyStaffData> myStaffList = <MyStaffData>[].obs;
  RxInt selectedIndex = 0.obs;

  getMyStaff() async {
    rxRequestStatus.value = Status.loading;
    try {
      var response = await ApiClient.getData(ApiUrl.myStaff);
      if (response.statusCode == 200) {
        // FIX 1: Updated to use MyStaffData instead of MyStaffList
        // FIX 2: Added null safety check for response.body["data"]
        if (response.body["data"] != null && response.body["data"] is List) {
          myStaffList.value = List<MyStaffData>.from(
            response.body["data"].map((x) => MyStaffData.fromJson(x)),
          );
          rxRequestStatus.value = Status.completed;

          // Optional: Log success with count
          print("✅ Successfully loaded ${myStaffList.length} staff members");
        } else {
          // Handle case where data is null or not a list
          myStaffList.value = [];
          rxRequestStatus.value = Status.completed;
          print("⚠️ No staff data found or invalid data format");
        }
      } else {
        rxRequestStatus.value = Status.error;
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      rxRequestStatus.value = Status.error;
      print("❌ Failed to fetch staff: $e");
      toastMessage(
        message: "Failed to fetch staff members: @error"
            .trParams({'error': e.toString()}),
      );
    }
  }

  //: <<<<<<======🗄️💡 Staff Create 💡🗄️>>>>>>>>===========

  RxString image = "".obs;
  Rx<File> imageFile = File("").obs;

  selectImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? getImages =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (getImages != null) {
      imageFile.value = File(getImages.path);
      image.value = getImages.path;
    }
  }

  //: <<<<<<======🗄️💡 Predefined Color 💡🗄️>>>>>>>>===========

  final List<Map<String, dynamic>> colorOptions = [
    {'color': const Color(0xffC7DCA7), 'label': 'Tea Green'},
    {'color': const Color(0xff9BB8CD), 'label': 'Dusty Sky Blue'},
    {'color': const Color(0xffE9B384), 'label': 'Muted Coral'},
    {'color': const Color(0xff00FFFF), 'label': 'Aqua'},
  ];

  final nameController = TextEditingController();
  final specialityController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final emailController = TextEditingController();
  final startDateController = TextEditingController();
  final colorController = TextEditingController();

  // ✅ Simple plain variables — no Rx needed for single select
  String selectedServiceId = "";
  bool isAllSelected = false;
  final serviceController = TextEditingController();

  RxBool isStaffCreate = false.obs;

  Future<void> staffCreate({Map<String, String>? header, String? phoneCode}) async {
    isStaffCreate.value = true;
    update();

    try {
      dynamic services;
      if (isAllSelected) {
        services = "all-services";
      } else if (selectedServiceId.isNotEmpty) {
        services = [selectedServiceId];
      } else {
        services = [];
      }

      String fullPhoneNumber = (phoneCode != null && phoneCode.isNotEmpty)
          ? CountryDetectorHelper.formatFullPhoneNumber(
              phoneNumberController.text, phoneCode)
          : phoneNumberController.text.trim();

      Map<String, dynamic> body = {
        "name": nameController.text,
        "specialty": specialityController.text,
        "phoneNumber": fullPhoneNumber,
        "email": emailController.text,
        "employmentStartDate": startDateController.text,
        "services": services,
        "appointmentColor":
            colorController.text.isEmpty ? "#C7DCA7" : colorController.text,
      };

      var response = await ApiClient.postMultipartData(
        ApiUrl.staffCreate,
        {'data': jsonEncode(body)},
        multipartBody: [
          if (image.value.isNotEmpty)
            MultipartBody("profile_image", File(image.value)),
        ],
      );

      if (response.statusCode == 201) {
        await getMyStaff();

        // Fetch profile API again to check updated staff count
        final ProfileController profileController =
            Get.isRegistered<ProfileController>()
                ? Get.find<ProfileController>()
                : Get.put(ProfileController());
        await profileController.getProfile();

        toastMessage(
            message: response.body["message"] ??
                "Staff member created successfully.".tr);

        final profileData = profileController.profileData.value;
        final bool hasStaffInProfile =
            profileData.totalStaff != null && profileData.totalStaff! > 0;
        final bool hasStaffInList = myStaffList.isNotEmpty;

        final bool isFirstTimeStaff =
            (Get.arguments != null && Get.arguments['hideBack'] == true);

        isStaffCreate.value = false;
        refresh();

        // If routed due to initial 0 staff, navigate to home once staff is added
        if (isFirstTimeStaff && (hasStaffInProfile || hasStaffInList)) {
          Get.offAllNamed(AppRoute.ownerHomeScreen);
        } else {
          Get.back();
        }
      } else if (response.statusCode == 400) {
        isStaffCreate.value = false;
        refresh();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        isStaffCreate.value = false;
        refresh();
        toastMessage(
            message:
                'Please verify whether all the required data has been provided.'
                    .tr);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error in staffCreate: $e");
      isStaffCreate.value = false;
      refresh();
    }
  }

  clearField() {
    nameController.clear();
    specialityController.clear();
    phoneNumberController.clear();
    emailController.clear();
    startDateController.clear();
    colorController.clear();
    selectedServiceId = "";
    isAllSelected = false;
    serviceController.clear();
  }

  //: <<<<<<======🗄️💡 Staff Update 💡🗄️>>>>>>>>===========
  RxBool isStaffUpdate = false.obs;

  Future<void> staffUpdate(
      {Map<String, String>? header, required String staffId, String? phoneCode}) async {
    isStaffUpdate.value = true;
    update();

    try {
      dynamic services;
      if (isAllSelected) {
        services = "all-services";
      } else if (selectedServiceId.isNotEmpty) {
        services = [selectedServiceId];
      } else {
        services = [];
      }

      String fullPhoneNumber = (phoneCode != null && phoneCode.isNotEmpty)
          ? CountryDetectorHelper.formatFullPhoneNumber(
              phoneNumberController.text, phoneCode)
          : phoneNumberController.text.trim();

      Map<String, dynamic> body = {
        "name": nameController.text,
        "specialty": specialityController.text,
        "phoneNumber": fullPhoneNumber,
        "email": emailController.text,
        "employmentStartDate": startDateController.text,
        "services": services,
        "appointmentColor":
            colorController.text.isEmpty ? "#C7DCA7" : colorController.text,
      };

      var response = await ApiClient.patchMultipartData(
        ApiUrl.staffUpdate(staffId),
        {'data': jsonEncode(body)},
        multipartBody: [
          if (image.value.isNotEmpty)
            MultipartBody("profile_image", File(image.value)),
        ],
      );

      if (response.statusCode == 200) {
        await getMyStaff();
        isStaffUpdate.value = false;
        refresh();
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else if (response.statusCode == 400) {
        isStaffUpdate.value = false;
        refresh();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        isStaffUpdate.value = false;
        refresh();
        toastMessage(
            message:
                'Please verify whether all the required data has been provided.'
                    .tr);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error in staffUpdate: $e");
      isStaffUpdate.value = false;
      refresh();
    }
  }

  //: <<<<<<======🗄️💡 Staff Delete 💡🗄️>>>>>>>>===========
  RxBool isStaffDeleteLoading = false.obs;

  Future<void> staffDelete(String staffId) async {
    isStaffDeleteLoading.value = true;
    update();
    try {
      var response = await ApiClient.deleteData(ApiUrl.staffDelete(staffId));
      if (response.statusCode == 200) {
        toastMessage(
            message: response.body["message"] ??
                "Staff member deleted successfully.".tr);
        await getMyStaff();
        if (Get.isRegistered<ProfileController>()) {
          Get.find<ProfileController>().getProfile();
        }
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error in staffDelete: $e");
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isStaffDeleteLoading.value = false;
      update();
    }
  }

  @override
  void onInit() {
    getMyStaff();
    super.onInit();
  }
}
