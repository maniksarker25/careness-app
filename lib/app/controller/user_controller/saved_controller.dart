import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';

import 'package:carenes/app/controller/user_controller/home_controller.dart';
import 'package:carenes/app/data/models/bookmark_model.dart';
import 'package:carenes/app/data/models/user/single_shop_model.dart';
import 'package:carenes/app/data/models/business_hour_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class SavedController extends GetxController {
  final rxRequestStatus = Status.loading.obs;
  final RxList<String> selectedServiceIds = <String>[].obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getSaved💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  RxList<BookmarkList> bookmarkList = <BookmarkList>[].obs;

  getSaved() async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getShopBookmark);

    if (response.statusCode == 200) {
      bookmarkList.value = List<BookmarkList>.from(
          response.body["data"].map((x) => BookmarkList.fromJson(x)));
      setRxRequestStatus(Status.completed);
      refresh();

      if (kDebugMode) {
        debugPrint('xxx bookmarked list length: ${bookmarkList.length}');
      }
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  var isWatched = false.obs;

  void toggleWatched(String movieId) {
    isWatched.value = !isWatched.value;

    addHistory(id: movieId);
  }

  RxBool isHistory = false.obs;

  addHistory({required String id}) async {
    setRxRequestStatus(Status.loading);
    isHistory.value = true;
    refresh();
    Map<String, String> body = {};
    var response =
        await ApiClient.postData(ApiUrl.savedBookmark(id), jsonEncode(body));
    if (response.statusCode == 200) {
      getSaved();
      if (Get.isRegistered<HomeController>()) {
        final homeCtrl = Get.find<HomeController>();
        homeCtrl.getTopRateShop();
        homeCtrl.getNearByShop();
      }
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
    } else {
      ApiChecker.checkApi(response);
    }
    isHistory.value = false;
    refresh();
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡GetSingleShop💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  Rx<SingleShopData> singleShopData = SingleShopData().obs;
  RxList<BusinessHourList> shopBusinessHours = <BusinessHourList>[].obs;

  getSingleShop({required String shopId}) async {
    setRxRequestStatus(Status.loading);
    shopBusinessHours.clear();
    refresh();
    var response = await ApiClient.getData(ApiUrl.singleShop(shopId));

    if (response.statusCode == 200) {
      singleShopData.value = SingleShopData.fromJson(response.body["data"]);
      setRxRequestStatus(Status.completed);
      refresh();

      // the single-shop response now carries the full week (Monday first);
      // the separate business-hour endpoint is only a fallback for older backends
      final weekHours = singleShopData.value.businessHours ?? [];
      if (weekHours.isNotEmpty) {
        final items = weekHours
            .map((x) => BusinessHourList.fromJson(x.toJson()))
            .toList();
        items.sort((a, b) => DateConverter.getWeekdayOrder(a.day)
            .compareTo(DateConverter.getWeekdayOrder(b.day)));
        shopBusinessHours.assignAll(items);
        refresh();
        return;
      }

      // fetch the full weekly opening hours schedule for this shop
      try {
        final hoursResponse =
            await ApiClient.getData(ApiUrl.getShopBusinessHour(shopId));
        if (hoursResponse.statusCode == 200 &&
            hoursResponse.body["data"] != null) {
          final List list = hoursResponse.body["data"];
          final items = list.map((x) => BusinessHourList.fromJson(x)).toList();
          items.sort((a, b) => DateConverter.getWeekdayOrder(a.day)
              .compareTo(DateConverter.getWeekdayOrder(b.day)));
          shopBusinessHours.assignAll(items);
          refresh();
        }
      } catch (e) {
        if (kDebugMode) {
          print("Failed to fetch shop business hours: $e");
        }
      }
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  @override
  void onInit() {
    getSaved();
    super.onInit();
  }
}
