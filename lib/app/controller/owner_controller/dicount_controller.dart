import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';

import 'package:carenes/app/data/models/discount_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DiscountController extends GetxController {
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;
  final discountPercentageController = TextEditingController();
  final serviceController = TextEditingController();
  final startDateController = TextEditingController();
  final endController = TextEditingController();

  // ✅ Simple plain variables — single select
  String selectedServiceId = "";
  String selectedServiceName = "";
  bool isAllSelected = false;

  /// Date-only values are shown as dd.MM.yyyy; the API takes yyyy-MM-dd.
  static final DateFormat _displayFormat = DateFormat('dd.MM.yyyy');
  static final DateFormat _apiFormat = DateFormat('yyyy-MM-dd');

  /// Formats a calendar date for the form. A UTC value (backend stores the day
  /// as UTC midnight) keeps its calendar day instead of being time-zone shifted.
  static String formatDisplayDate(DateTime date) {
    final d = date.isUtc ? date : date.toUtc();
    return _displayFormat.format(DateTime(d.year, d.month, d.day));
  }

  static String formatPickedDate(DateTime picked) =>
      _displayFormat.format(picked);

  /// Converts the form text (dd.MM.yyyy) to the API format (yyyy-MM-dd).
  static String toApiDate(String text) {
    final value = text.trim();
    try {
      return _apiFormat.format(_displayFormat.parseStrict(value));
    } catch (_) {
      return value;
    }
  }

  ///: <<<<<<======🗄️💡 Discount Create 💡🗄️>>>>>>>>===========

  RxBool isDiscountLoading = false.obs;

  discountCreate() async {
    isDiscountLoading.value = true;
    try {
      dynamic services;
      if (isAllSelected) {
        services = "all-services";
      } else if (selectedServiceId.isNotEmpty) {
        services = [selectedServiceId];
      } else {
        services = [];
      }

      Map<String, dynamic> body = {
        "discountPercentage": int.tryParse(discountPercentageController.text),
        "services": services,
        "discountStartDate": toApiDate(startDateController.text),
        "discountEndDate": toApiDate(endController.text)
      };

      var response =
          await ApiClient.postData(ApiUrl.createDiscount, jsonEncode(body));
      if (response.statusCode == 201) {
        clearFields();
        getDiscount();
        Get.back();
        toastMessage(
            message: response.body?["message"] ??
                "Discount created successfully".tr);
      } else {
        final errorMsg = response.body?["message"] ??
            response.body?["error"] ??
            "Failed to create discount.".tr;
        toastMessage(message: errorMsg);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isDiscountLoading.value = false;
    }
  }

  ///: <<<<<<======🗄️💡 Get Discount 💡🗄️>>>>>>>>===========

  Rx<DiscountDataModel> discountDataMap = DiscountDataModel().obs;

  getDiscount() async {
    setRxRequestStatus(Status.loading);
    refresh();

    var response = await ApiClient.getData(ApiUrl.getDiscount);

    if (response.statusCode == 200) {
      discountDataMap.value = DiscountDataModel.fromJson(response.body["data"]);
      setRxRequestStatus(Status.completed);
      refresh();

      dynamic services = discountDataMap.value.services;
      if (services is String) {
      } else if (services is List<Service>) {
      } else {}
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      toastMessage(message: ApiErrorMessage.from(response));
    }
  }

  ///: <<<<<<======🗄️💡 Discount Update 💡🗄️>>>>>>>>===========

  RxBool isDiscountUpdateLoading = false.obs;

  discountUpdate() async {
    isDiscountUpdateLoading.value = true;
    try {
      dynamic services;
      if (isAllSelected) {
        services = "all-services";
      } else if (selectedServiceId.isNotEmpty) {
        services = [selectedServiceId];
      } else {
        services = [];
      }

      Map<String, dynamic> body = {
        "discountPercentage": int.tryParse(discountPercentageController.text),
        "services": services,
        "discountStartDate": toApiDate(startDateController.text),
        "discountEndDate": toApiDate(endController.text)
      };

      var response =
          await ApiClient.patchData(ApiUrl.discountUpdate, jsonEncode(body));
      if (response.statusCode == 200) {
        clearFields();
        getDiscount();
        Get.back();
        toastMessage(
            message: response.body?["message"] ??
                "Discount updated successfully".tr);
      } else {
        final errorMsg = response.body?["message"] ??
            response.body?["error"] ??
            "Failed to update discount.".tr;
        toastMessage(message: errorMsg);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isDiscountUpdateLoading.value = false;
    }
  }

  ///: <<<<<<======🗄️💡 Discount Delete 💡🗄️>>>>>>>>===========

  RxBool isDelete = false.obs;

  discountDelete() async {
    isDelete.value = true;
    try {
      var response = await ApiClient.deleteData(ApiUrl.discountDelete);
      if (response.statusCode == 200) {
        getDiscount();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isDelete.value = false;
    }
  }

  clearFields() {
    discountPercentageController.clear();
    serviceController.clear();
    startDateController.clear();
    endController.clear();
    selectedServiceId = "";
    selectedServiceName = "";
    isAllSelected = false;
    clearErrors();
  }

  // Per-field validation errors (empty = valid / not yet validated)
  final percentError = ''.obs;
  final serviceError = ''.obs;
  final startError = ''.obs;
  final endError = ''.obs;

  void clearErrors() {
    percentError.value = '';
    serviceError.value = '';
    startError.value = '';
    endError.value = '';
  }

  String _checkPercent() {
    final pct = int.tryParse(discountPercentageController.text.trim());
    if (pct == null || pct < 1 || pct > 50) {
      return "Please enter a percentage between 1 and 50.".tr;
    }
    return '';
  }

  String _checkService() =>
      selectedServiceId.isEmpty ? "Please select a service.".tr : '';

  String _checkStart() => startDateController.text.trim().isEmpty
      ? "Please select a start date.".tr
      : '';

  String _checkEnd() {
    final endText = endController.text.trim();
    if (endText.isEmpty) return "Please select an end date.".tr;
    final start = DateTime.tryParse(toApiDate(startDateController.text));
    final end = DateTime.tryParse(toApiDate(endText));
    if (start != null && end != null && end.isBefore(start)) {
      return "The end date must not be before the start date.".tr;
    }
    return '';
  }

  /// Validates all fields, sets per-field errors and shows a toast for the
  /// first problem. Returns true when the form is valid.
  bool validateForm() {
    percentError.value = _checkPercent();
    serviceError.value = _checkService();
    startError.value = _checkStart();
    endError.value = _checkEnd();
    final firstError = [
      percentError.value,
      serviceError.value,
      startError.value,
      endError.value,
    ].firstWhere((e) => e.isNotEmpty, orElse: () => '');
    if (firstError.isNotEmpty) {
      toastMessage(message: firstError);
      return false;
    }
    return true;
  }

  void onServiceChanged() => serviceError.value = '';

  @override
  void onInit() {
    // Re-validate a field as the user fixes it (only once an error is shown)
    discountPercentageController.addListener(() {
      if (percentError.value.isNotEmpty) percentError.value = _checkPercent();
    });
    startDateController.addListener(() {
      if (startError.value.isNotEmpty) startError.value = _checkStart();
      if (endError.value.isNotEmpty) endError.value = _checkEnd();
    });
    endController.addListener(() {
      if (endError.value.isNotEmpty) endError.value = _checkEnd();
    });
    getDiscount();
    super.onInit();
  }
}
