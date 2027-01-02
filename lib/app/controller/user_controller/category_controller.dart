import 'dart:convert';
import 'package:flutter/foundation.dart';

import 'package:carenes/app/controller/user_controller/home_controller.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';
import '../../data/models/nearby_shop_model.dart';
import '../../data/services/api_check.dart';
import '../../data/services/api_client.dart';
import '../../data/services/app_url.dart';

class CategoryController extends GetxController {
  final Rx<Status> rxRequestStatus = Status.loading.obs;
  final RxInt page = 1.obs;
  static const int _pageSize = 12;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  final RxString selectedTab = 'All'.obs;
  final RxString selectedCategoryId = ''.obs;

  final RxList<NearbyShopUpdate> shopList = <NearbyShopUpdate>[].obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool hasMoreData = true.obs;

  List<NearbyShopUpdate> get filteredShopList {
    if (searchQuery.isEmpty) {
      return shopList;
    } else {
      final String query = searchQuery.value.toLowerCase();
      return shopList
          .where((shop) =>
              (shop.shopName ?? '').toLowerCase().contains(query) ||
              (shop.address ?? '').toLowerCase().contains(query))
          .toList();
    }
  }

  @override
  void onInit() {
    super.onInit();

    // Arguments may be null
    if (Get.arguments != null && Get.arguments is Map) {
      final Map<dynamic, dynamic> args = Get.arguments as Map<dynamic, dynamic>;
      if (args['categoryId'] != null) {
        selectedCategoryId.value = args['categoryId']?.toString() ?? '';
        selectedTab.value = args['categoryName']?.toString() ?? 'All';
      }
    }

    getCategoryByShop();
  }

  Future<void> getCategoryByShop() async {
    // Reset pagination so old category results are not appended
    page.value = 1;
    hasMoreData.value = true;
    isLoading.value = false;
    shopList.clear();
    searchQuery.value = '';
    setRxRequestStatus(Status.loading);

    final Map<String, dynamic> query = {
      'page': 1,
      'take': _pageSize,
      if (selectedCategoryId.value.isNotEmpty &&
          selectedCategoryId.value != 'All')
        'shopCategoryId': selectedCategoryId.value,
    };

    final String queryString = Uri(
      queryParameters:
          query.map((key, value) => MapEntry(key, value.toString())),
    ).query;
    final String url = '${ApiUrl.getNearbyShop}?$queryString';

    try {
      final response = await ApiClient.getData(url, query: query);

      if (response.statusCode == 200) {
        final List<dynamic> rawData =
            response.body is Map && response.body['data'] is List
                ? response.body['data'] as List<dynamic>
                : [];

        if (rawData.isEmpty) {
          hasMoreData.value = false;
        } else {
          // Deduplicate by shop id
          final Map<String, NearbyShopUpdate> uniqueShops = {};
          for (final dynamic x in rawData) {
            final NearbyShopUpdate shop = NearbyShopUpdate.fromMap(x);
            final String sId = shop.id?.toString() ?? '';
            if (sId.isNotEmpty && !uniqueShops.containsKey(sId)) {
              uniqueShops[sId] = shop;
            }
          }

          shopList.assignAll(uniqueShops.values.toList());

          // Short page: no more results
          if (rawData.length < _pageSize) {
            hasMoreData.value = false;
          } else {
            page.value = 2;
          }
        }

        setRxRequestStatus(Status.completed);
      } else {
        handleApiError(response);
      }
    } catch (e) {
      if (!isLoading.value) {
        setRxRequestStatus(Status.error);
      }
    }
  }

  // Saves first, then updates the other lists locally (no full shop reload)
  Future<void> toggleFav(int index) async {
    final shop = shopList[index];
    final String shopId = shop.id.toString();
    final bool newStatus = !(shop.isBookmark ?? false);
    shop.isBookmark = newStatus;
    shopList.refresh();

    final response =
        await ApiClient.postData(ApiUrl.savedBookmark(shopId), jsonEncode({}));
    if (response.statusCode != 200 && response.statusCode != 201) {
      shop.isBookmark = !newStatus;
      shopList.refresh();
      ApiChecker.checkApi(response);
      return;
    }

    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().setBookmarkLocally(shopId, newStatus);
    }
    if (Get.isRegistered<SavedController>()) {
      Get.find<SavedController>().getSaved();
    }
  }

  Future<void> loadMore() async {
    // Skip if already loading or at the end
    if (isLoading.value || !hasMoreData.value) {
      return;
    }
    isLoading.value = true;

    final int currentPage = page.value;
    final Map<String, dynamic> query = {
      'page': currentPage,
      'take': _pageSize,
      if (selectedCategoryId.value.isNotEmpty &&
          selectedCategoryId.value != 'All')
        'shopCategoryId': selectedCategoryId.value,
    };

    final String queryString = Uri(
      queryParameters:
          query.map((key, value) => MapEntry(key, value.toString())),
    ).query;
    final String url = '${ApiUrl.getNearbyShop}?$queryString';

    try {
      final response = await ApiClient.getData(url, query: query);

      if (response.statusCode == 200) {
        final List<dynamic> rawData =
            response.body is Map && response.body['data'] is List
                ? response.body['data'] as List<dynamic>
                : [];

        if (rawData.isEmpty) {
          hasMoreData.value = false;
        } else {
          final List<NearbyShopUpdate> incomingShops = rawData
              .map((x) => NearbyShopUpdate.fromMap(x))
              .toList();

          // Deduplicate against shops already shown
          final Set<String> existingIds =
              shopList.map((s) => s.id?.toString() ?? '').toSet();

          final List<NearbyShopUpdate> uniqueIncoming = incomingShops
              .where((s) =>
                  s.id != null &&
                  s.id.toString().isNotEmpty &&
                  !existingIds.contains(s.id.toString()))
              .toList();

          if (uniqueIncoming.isNotEmpty) {
            shopList.addAll(uniqueIncoming);
          }

          // Short or all-duplicate page ends pagination
          if (rawData.length < _pageSize || uniqueIncoming.isEmpty) {
            hasMoreData.value = false;
          } else {
            page.value = currentPage + 1;
          }
        }
      } else {
        hasMoreData.value = false;
      }
    } catch (e) {
      debugPrint('Error loading more categories: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void handleApiError(dynamic response) {
    if (response.statusText == ApiClient.noInternetMessage) {
      setRxRequestStatus(Status.internetError);
    } else {
      setRxRequestStatus(Status.error);
    }
    ApiChecker.checkApi(response);
  }
}
