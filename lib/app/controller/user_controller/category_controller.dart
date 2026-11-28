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

  // Lists to hold nearby and top-rated shop data
  final RxList<NearbyShopUpdate> shopList = <NearbyShopUpdate>[].obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs; // Flag to track pagination loading state
  final RxBool hasMoreData = true.obs; // Flag to track if there's more data to load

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

  // initialize category controller with optional route arguments
  @override
  void onInit() {
    super.onInit();

    // Guard against null arguments before accessing map keys to avoid runtime type errors
    if (Get.arguments != null && Get.arguments is Map) {
      final Map<dynamic, dynamic> args = Get.arguments as Map<dynamic, dynamic>;
      if (args['categoryId'] != null) {
        selectedCategoryId.value = args['categoryId']?.toString() ?? '';
        selectedTab.value = args['categoryName']?.toString() ?? 'All';
      }
    }

    getCategoryByShop();
  }

  // fetch shops for the selected category with fresh pagination
  Future<void> getCategoryByShop() async {
    // Reset pagination counters and list to avoid appending old category results to the new selection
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
          // Deduplicate incoming shops by unique shop ID to guarantee no duplicate cards are shown
          final Map<String, NearbyShopUpdate> uniqueShops = {};
          for (final dynamic x in rawData) {
            final NearbyShopUpdate shop = NearbyShopUpdate.fromMap(x);
            final String sId = shop.id?.toString() ?? '';
            if (sId.isNotEmpty && !uniqueShops.containsKey(sId)) {
              uniqueShops[sId] = shop;
            }
          }

          shopList.assignAll(uniqueShops.values.toList());

          // If the backend returns fewer items than requested page size, no further pages exist
          if (rawData.length < _pageSize) {
            hasMoreData.value = false;
          } else {
            page.value = 2; // Next page to load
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

  // toggle bookmark status for a salon and sync with home controller
  Future<void> toggleFav(int index) async {
    shopList[index].isBookmark = !shopList[index].isBookmark!;
    shopList.refresh();

    final HomeController homeController = Get.find<HomeController>();

    homeController.getNearByShop();
    await homeController.getTopRateShop();

    if (Get.isRegistered<SavedController>()) {
      Get.find<SavedController>().getSaved();
    }

    ApiClient.postData(
      ApiUrl.savedBookmark(shopList[index].id!),
      jsonEncode({}),
    );
  }

  // load subsequent page of shops when user scrolls near the list bottom
  Future<void> loadMore() async {
    // Prevent duplicate network calls when a page fetch is already in flight or end of data reached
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

          // Deduplicate against already rendered shops so duplicate API pages do not repeat cards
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

          // If fewer items than page size returned or all items were duplicates, pagination terminates
          if (rawData.length < _pageSize || uniqueIncoming.isEmpty) {
            hasMoreData.value = false;
          } else {
            page.value = currentPage + 1; // Increment page count correctly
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

  // handle api errors and update reactive status
  void handleApiError(dynamic response) {
    if (response.statusText == ApiClient.noInternetMessage) {
      setRxRequestStatus(Status.internetError);
    } else {
      setRxRequestStatus(Status.error);
    }
    ApiChecker.checkApi(response);
  }
}
