import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'package:carenes/app/data/models/my_service_category_model.dart';
import 'package:carenes/app/data/models/service_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class OwnerServiceController extends GetxController {
  String selectedServiceName = "";
  final serviceNameController = TextEditingController();
  final durationController = TextEditingController();
  final priceController = TextEditingController();
  final shopCategoryController = TextEditingController();
  final serviceController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final colorController = TextEditingController();

  RxBool isServiceUpdateLoading = false.obs;
  Rx<Status> rxRequestStatus = Status.loading.obs;
  Rx<Status> rxCategoryStatus = Status.loading.obs;

  final List<String> serviceList = ['Everyone', 'Male', 'Female'];

  RxBool isServiceLoading = false.obs;
  serviceCreate({required String id}) async {
    isServiceLoading.value = true;

    final rawPrice = priceController.text.replaceAll(',', '.').trim();
    final parsedPrice = double.tryParse(rawPrice) ?? 0.0;
    final parsedDuration = int.tryParse(durationController.text.trim()) ?? 0;

    Map<String, dynamic> body = {
      "serviceName": serviceNameController.text.trim(),
      "category": id,
      "availableFor": serviceController.text.trim(),
      "durationMinutes": parsedDuration,
      "price": parsedPrice,
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.createService, jsonEncode(body));
      if (response.statusCode == 201) {
        serviceClear();
        _fetchMyService();
        _fetchMyServiceCategory();
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isServiceLoading.value = false;
    }
  }

  serviceUpdate({required String categoryId, required String id}) async {
    isServiceUpdateLoading.value = true;

    final rawPrice = priceController.text.replaceAll(',', '.').trim();
    final parsedPrice = double.tryParse(rawPrice) ?? 0.0;
    final parsedDuration = int.tryParse(durationController.text.trim()) ?? 0;

    Map<String, dynamic> body = {
      "serviceName": serviceNameController.text.trim(),
      "category": categoryId,
      "availableFor": serviceController.text.trim(),
      "durationMinutes": parsedDuration,
      "price": parsedPrice,
    };

    try {
      var response =
          await ApiClient.patchData(ApiUrl.serviceUpdate(id), jsonEncode(body));
      if (response.statusCode == 200) {
        serviceClear();
        _fetchMyService();
        _fetchMyServiceCategory();
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isServiceUpdateLoading.value = false;
    }
  }

  void serviceClear() {
    serviceNameController.clear();
    durationController.clear();
    priceController.clear();
    shopCategoryController.clear();
    serviceController.clear();
  }

  RxList<MyServiceCategoryList> myServiceCategoryList =
      <MyServiceCategoryList>[].obs;

  Future<void>? _categoryRequest;
  Future<void>? _serviceRequest;

  /// Callers arriving while a fetch is running share it. After a change the
  /// _fetch methods are called directly so no older reply is reused.
  Future<void> getMyServiceCategory() => _categoryRequest ??=
      _fetchMyServiceCategory().whenComplete(() => _categoryRequest = null);

  Future<void> getMyService() => _serviceRequest ??=
      _fetchMyService().whenComplete(() => _serviceRequest = null);

  Future<void> _fetchMyServiceCategory() async {
    rxCategoryStatus.value = Status.loading;

    try {
      var response = await ApiClient.getData(ApiUrl.myServiceCategory);
      if (response.statusCode == 200) {
        myServiceCategoryList.value = List<MyServiceCategoryList>.from(
          response.body["data"].map((x) => MyServiceCategoryList.fromJson(x)),
        );
        rxCategoryStatus.value = Status.completed;
      } else {
        rxCategoryStatus.value = Status.error;
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      rxCategoryStatus.value = Status.error;
      toastMessage(message: "Failed to fetch categories.".tr);
    }
  }

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  RxList<ServiceList> myServiceList = <ServiceList>[].obs;
  Future<void> _fetchMyService() async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getMyService);

    if (response.statusCode == 200) {
      myServiceList.value = List<ServiceList>.from(
          response.body["data"].map((x) => ServiceList.fromJson(x)));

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

  final List<Map<String, dynamic>> colorOptions = [
    {'color': const Color(0xffC7DCA7), 'label': 'Tea Green'},
    {'color': const Color(0xff9BB8CD), 'label': 'Dusty Sky Blue'},
    {'color': const Color(0xffE9B384), 'label': 'Muted Coral'},
    {'color': const Color(0xff00FFFF), 'label': 'Aqua'},
  ];

  RxBool isCategoryLoading = false.obs;

  categoryCreate() async {
    isCategoryLoading.value = true;

    Map<String, dynamic> body = {
      "categoryName": categoryController.text,
      "appointmentColor": colorController.text
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.categoryAdd, jsonEncode(body));
      if (response.statusCode == 200) {
        categoryController.clear();
        colorController.clear();
        _fetchMyService();
        Get.back();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isCategoryLoading.value = false;
    }
  }

  RxBool isUpdateCategory = false.obs;

  categoryUpdate({required String id}) async {
    isUpdateCategory.value = true;

    Map<String, dynamic> body = {
      "categoryName": categoryController.text,
      "appointmentColor": colorController.text,
    };

    try {
      var response = await ApiClient.patchData(
          ApiUrl.categoryUpdate(id), jsonEncode(body));
      if (response.statusCode == 200) {
        Get.back();
        _fetchMyService();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isUpdateCategory.value = false;
    }
  }

  RxBool isCategoryDelete = false.obs;

  categoryDelete({required String id}) async {
    isCategoryDelete.value = true;
    refresh();
    Map<dynamic, String> body = {};
    var response = await ApiClient.deleteData(ApiUrl.categoryDelete(id),
        body: jsonEncode(body));

    isCategoryDelete.value = false;
    refresh();
    if (response.statusCode == 200) {
      _fetchMyService();
      _fetchMyServiceCategory();
      toastMessage(message: ApiErrorMessage.from(response));
    } else {
      ApiChecker.checkApi(response);
    }
    isCategoryDelete.value = false;
    refresh();
  }

  @override
  void onInit() {
    getMyServiceCategory();
    getMyService();
    super.onInit();
    if (colorOptions.isNotEmpty) {
      Color firstColor = colorOptions[0]['color'] as Color;
      colorController.text =
          '#${firstColor.value.toRadixString(16).substring(2).toUpperCase()}';
    }
  }
}
