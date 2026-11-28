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
        "discountStartDate": startDateController.text,
        "discountEndDate": endController.text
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
        "discountStartDate": startDateController.text,
        "discountEndDate": endController.text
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
  }

  @override
  void onInit() {
    getDiscount();
    super.onInit();
  }
}
