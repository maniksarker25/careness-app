import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';

import 'package:carenes/app/data/models/business_hour_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class StaffBusinessController extends GetxController {
  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Remember💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  RxBool isRemember = false.obs;

  toggleRemember() {
    isRemember.value = !isRemember.value;
    if (kDebugMode) debugPrint("Remember me==============>>>>>>>>>$isRemember");
    refresh();
    SharePrefsHelper.setBool(AppConstants.isRememberMe, isRemember.value);
  }

  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡BusinessHourList💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  RxList<BusinessHourList> businessHourList = <BusinessHourList>[].obs;

  // fetch and sort staff business hours chronologically from monday to sunday
  getBusinessHour({required String shopId}) async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getBusinessHourStaff(shopId));

    if (response.statusCode == 200) {
      final List<BusinessHourList> rawList = List<BusinessHourList>.from(
          response.body["data"].map((x) => BusinessHourList.fromJson(x)));

      // backend returns records in arbitrary insertion order;
      // sort chronologically from monday to sunday so the staff member's working days are organized
      rawList.sort((a, b) => DateConverter.getWeekdayOrder(a.day)
          .compareTo(DateConverter.getWeekdayOrder(b.day)));

      businessHourList.value = rawList;

      setRxRequestStatus(Status.completed);
      refresh();
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡editBusinessHour💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  final openTimeController = TextEditingController();
  final closedTimeController = TextEditingController();

  RxBool isUpdateBusiness = false.obs;

  editBusinessHour({required String id}) async {
    isUpdateBusiness.value = true;

    // convert times to 24-hour format (HH:mm) as expected by backend api
    final String formattedOpenTime =
        DateConverter.convertTo24Hour(openTimeController.text);
    final String formattedCloseTime =
        DateConverter.convertTo24Hour(closedTimeController.text);

    final Map<String, dynamic> body = {
      "openTime": formattedOpenTime,
      "closeTime": formattedCloseTime,
      "isClosed": isRemember.value,
    };

    try {
      var response = await ApiClient.patchData(
          ApiUrl.editBusinessHour(id), jsonEncode(body));
      if (response.statusCode == 200) {
        Get.back();
        initializeBusinessHours();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isUpdateBusiness.value = false;
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Add BlockedHour💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final startTimeController = TextEditingController();
  final endTimeController = TextEditingController();

  RxBool isAddBlocked = false.obs;

  addBlockedHour({required String dayName, required String entityId}) async {
    isAddBlocked.value = true;

    // format times into 24-hour format (HH:mm) as expected by backend api
    final String formattedStartTime =
        DateConverter.convertTo24Hour(startTimeController.text);
    final String formattedEndTime =
        DateConverter.convertTo24Hour(endTimeController.text);

    final Map<String, String> body = {
      "entityId": entityId,
      "entityType": "Staff", // entity will change based on shop and staff
      "day": dayName,
      "startTime": formattedStartTime,
      "endTime": formattedEndTime,
    };
    try {
      var response =
          await ApiClient.postData(ApiUrl.addBlockedHour, jsonEncode(body));
      if (response.statusCode == 200) {
        initializeBusinessHours();
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isAddBlocked.value = false;
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Edit BlockedHour💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxBool isEditBLockedHour = false.obs;

  isEditBlockedHour({required String blockedHourId}) async {
    isEditBLockedHour.value = true;

    // format times into 24-hour format (HH:mm) as expected by backend api
    final String formattedStartTime =
        DateConverter.convertTo24Hour(startTimeController.text);
    final String formattedEndTime =
        DateConverter.convertTo24Hour(endTimeController.text);

    final Map<String, dynamic> body = {
      "startTime": formattedStartTime,
      "endTime": formattedEndTime,
    };

    try {
      var response = await ApiClient.patchData(
          ApiUrl.editBlockedHour(blockedHourId), jsonEncode(body));
      if (response.statusCode == 200) {
        // Get.back();
        initializeBusinessHours();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isEditBLockedHour.value = false;
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Delete💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  RxBool isDeleteHour = false.obs;

  deleteBlockedHour({required String blockedHourId}) async {
    isDeleteHour.value = true;
    refresh();
    var response = await ApiClient.deleteData(
      ApiUrl.deleteHour(blockedHourId),
    );
    isDeleteHour.value = false;
    refresh();
    if (response.statusCode == 200) {
      initializeBusinessHours();
      Get.back();
      toastMessage(message: ApiErrorMessage.from(response));
      // Get.offAllNamed(AppRoute.signInScreen);
    } else {
      ApiChecker.checkApi(response);
    }
    isDeleteHour.value = false;
    refresh();
  }

  @override
  void onInit() {
    super.onInit();
    initializeBusinessHours();
  }

  initializeBusinessHours() async {
    final staffId = await getShopId();
    if (staffId != null) {
      getBusinessHour(shopId: staffId); // shopId পাস করুন
    } else {}
  }

  Future<String?> getShopId() async {
    final staffId = await SharePrefsHelper.getString(AppConstants.staffId);
    if (staffId.isNotEmpty) {
      return staffId;
    } else {
      return null;
    }
  }
}
