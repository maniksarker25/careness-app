import 'dart:convert';

import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/data/models/nearby_shop_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  final rxRequestStatus = Status.loading.obs;
  final rxRequestStatusForTop = Status.loading.obs;

  var latitude = 0.0.obs;
  var longitude = 0.0.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  void setRxRequestStatusForTop(Status value) =>
      rxRequestStatusForTop.value = value;

  RxList<NearbyShopUpdate> nearbyShopList = <NearbyShopUpdate>[].obs;
  RxList<NearbyShopUpdate> topRateShopList = <NearbyShopUpdate>[].obs;

  var isLoading = false.obs;
  var selectedTab = 'All'.obs;
  var selectedCategoryId = ''.obs;

  // Lists younger than this are shown again without a reload
  static const Duration _freshFor = Duration(minutes: 2);
  DateTime? _loadedAt;

  /// Updates the heart on both home lists without reloading them.
  void setBookmarkLocally(String shopId, bool isBookmark) {
    for (final shop in nearbyShopList) {
      if (shop.id.toString() == shopId) shop.isBookmark = isBookmark;
    }
    nearbyShopList.refresh();
    for (final shop in topRateShopList) {
      if (shop.id.toString() == shopId) shop.isBookmark = isBookmark;
    }
    topRateShopList.refresh();
  }

  Future<void> toggleBookmark(
      {required int index, bool isFromNearYou = true}) async {
    final shopId = isFromNearYou
        ? nearbyShopList[index].id.toString()
        : topRateShopList[index].id.toString();

    final newStatus = isFromNearYou
        ? !(nearbyShopList[index].isBookmark ?? false)
        : !(topRateShopList[index].isBookmark ?? false);

    setBookmarkLocally(shopId, newStatus);

    await ApiClient.postData(
      ApiUrl.savedBookmark(shopId),
      jsonEncode({}),
    );

    if (Get.isRegistered<SavedController>()) {
      Get.find<SavedController>().getSaved();
    }
  }

  Future<void> refreshLists() async {
    await Future.wait<void>([
      getTopRateShop(silent: true),
      getNearByShop(silent: true),
    ]);
    _loadedAt = DateTime.now();
  }

  // Shops come in pages; home shows the first page, the full lists load more on scroll
  static const int shopPageSize = 10;
  int _topPage = 1;
  int _nearPage = 1;
  int _topSeq = 0;
  int _nearSeq = 0;
  final topHasMore = false.obs;
  final nearHasMore = false.obs;
  final isLoadingMoreShops = false.obs;

  Future<void> loadMoreShops(bool topRated) async {
    if (isLoadingMoreShops.value) return;
    final status = topRated ? rxRequestStatusForTop.value : rxRequestStatus.value;
    if (status != Status.completed) return;
    if (!(topRated ? topHasMore.value : nearHasMore.value)) return;
    isLoadingMoreShops.value = true;
    try {
      if (topRated) {
        await getTopRateShop(loadMore: true);
      } else {
        await getNearByShop(loadMore: true);
      }
    } finally {
      isLoadingMoreShops.value = false;
    }
  }

  // Older backends send everything without meta: then there is no next page
  bool _hasNextPage(dynamic body) {
    final meta = body is Map ? body['meta'] : null;
    if (meta is! Map) return false;
    final page = meta['page'];
    final totalPage = meta['totalPage'];
    return page is num && totalPage is num && page < totalPage;
  }

  List<NearbyShopUpdate> _uniqueShops(
      dynamic data, List<NearbyShopUpdate> existing) {
    final Set<String> seen =
        existing.map((e) => e.id?.toString() ?? '').toSet();
    final List<NearbyShopUpdate> out = [];
    for (final dynamic x in data) {
      final shop = NearbyShopUpdate.fromMap(x);
      final String sId = shop.id?.toString() ?? "";
      if (sId.isNotEmpty && seen.add(sId)) out.add(shop);
    }
    return out;
  }

  /// After a filter change the cached home lists no longer match.
  void invalidateShopCache() => _loadedAt = null;

  findCategoryOfShop(bool isTopRated) async {
    invalidateShopCache();
    isLoading(true);
    if (isTopRated) {
      topRateShopList.clear();
      await getTopRateShop();
      isLoading(false);
    } else {
      nearbyShopList.clear();
      await getNearByShop();
      isLoading(false);
    }
  }

  Future<void> getTopRateShop(
      {bool silent = false, bool loadMore = false}) async {
    final bool keepOld = loadMore || (silent && topRateShopList.isNotEmpty);
    // a newer page-1 load makes in-flight replies (incl. load-more) stale
    final int seq = loadMore ? _topSeq : ++_topSeq;
    if (!loadMore) topHasMore.value = false;
    if (!keepOld) {
      topRateShopList.clear();
      setRxRequestStatusForTop(Status.loading);
    }

    final int requestPage = loadMore ? _topPage + 1 : 1;
    var query = <String, dynamic>{
      "topRated": 'true',
      "page": requestPage,
      'limit': shopPageSize,
    };
    if (selectedTab.value != "All") {
      query["shopCategoryId"] = selectedCategoryId.value;
    }

    final queryString = Uri(
        queryParameters:
            query.map((key, value) => MapEntry(key, value.toString()))).query;

    final url = "${ApiUrl.getNearbyShop}?$queryString";

    if (kDebugMode) debugPrint('xxx top rated endpoint: $url');

    try {
      var response = await ApiClient.getData(url, query: query);
      if (seq != _topSeq) return;

      if (response.statusCode == 200) {
        final items = _uniqueShops(
            response.body["data"], loadMore ? topRateShopList : const []);
        if (loadMore) {
          topRateShopList.addAll(items);
        } else {
          topRateShopList.assignAll(items);
        }
        _topPage = requestPage;
        topHasMore.value = _hasNextPage(response.body);

        setRxRequestStatusForTop(Status.completed);
      } else if (!keepOld) {
        handleApiError(response, isTopRated: true);
      }
    } catch (e) {
      if (!keepOld && seq == _topSeq) setRxRequestStatusForTop(Status.error);
    }
  }

  Future<void> getNearByShop(
      {bool silent = false, bool loadMore = false}) async {
    final bool keepOld = loadMore || (silent && nearbyShopList.isNotEmpty);
    final int seq = loadMore ? _nearSeq : ++_nearSeq;
    if (!loadMore) nearHasMore.value = false;
    if (!keepOld) {
      nearbyShopList.clear();
      setRxRequestStatus(Status.loading);
    }

    // Profile coordinates are the fallback when GPS is unavailable
    _applyProfileLocationFallbackIfEmpty();

    // Cached location first, to not wait for a GPS fix
    if (latitude.value == 0.0 && longitude.value == 0.0) {
      try {
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          latitude.value = lastPosition.latitude;
          longitude.value = lastPosition.longitude;
        }
      } catch (e) {
        debugPrint("Error fetching cached location: $e");
      }
    }

    // Only send lat/lng when real
    final bool hasLocation = latitude.value != 0.0 && longitude.value != 0.0;
    final double lat = latitude.value;
    final double lng = longitude.value;

    final int requestPage = loadMore ? _nearPage + 1 : 1;
    var query = <String, dynamic>{
      'page': requestPage,
      'limit': shopPageSize,
    };
    if (hasLocation) {
      query["latitude"] = lat;
      query["longitude"] = lng;
    }
    if (selectedTab.value != "All") {
      query["shopCategoryId"] = selectedCategoryId.value;
    }

    final queryString = Uri(
        queryParameters:
            query.map((key, value) => MapEntry(key, value.toString()))).query;

    final url = "${ApiUrl.getNearbyShop}?$queryString";

    try {
      var response = await ApiClient.getData(url, query: query);
      if (seq != _nearSeq) return;

      if (response.statusCode == 200) {
        if (response.body["data"].isEmpty) {
          if (!loadMore) nearbyShopList.clear();
        } else {
          _applyProfileLocationFallbackIfEmpty();
          final bool hasLoc = latitude.value != 0.0 && longitude.value != 0.0;
          final double currentLat = latitude.value;
          final double currentLng = longitude.value;

          final List<NearbyShopUpdate> items = _uniqueShops(
              response.body["data"], loadMore ? nearbyShopList : const []);

          if (hasLoc) {
            items.sort((a, b) {
              double distA = double.infinity;
              double distB = double.infinity;
              if (a.location?.coordinates != null &&
                  a.location!.coordinates!.length >= 2) {
                final aLng = a.location!.coordinates![0];
                final aLat = a.location!.coordinates![1];
                distA = Geolocator.distanceBetween(
                    currentLat, currentLng, aLat, aLng);
              }
              if (b.location?.coordinates != null &&
                  b.location!.coordinates!.length >= 2) {
                final bLng = b.location!.coordinates![0];
                final bLat = b.location!.coordinates![1];
                distB = Geolocator.distanceBetween(
                    currentLat, currentLng, bLat, bLng);
              }
              return distA.compareTo(distB);
            });
          }

          if (loadMore) {
            nearbyShopList.addAll(items);
          } else {
            nearbyShopList.assignAll(items);
          }
        }
        _nearPage = requestPage;
        nearHasMore.value = _hasNextPage(response.body);

        setRxRequestStatus(Status.completed);
      } else if (!keepOld) {
        handleApiError(response, isTopRated: false);
      }
    } catch (e) {
      if (!keepOld && seq == _nearSeq) setRxRequestStatus(Status.error);
    }
  }

  void handleApiError(var response, {bool isTopRated = false}) {
    final status = response.statusText == ApiClient.noInternetMessage
        ? Status.internetError
        : Status.error;

    if (isTopRated) {
      setRxRequestStatusForTop(status);
    } else {
      setRxRequestStatus(status);
    }
    ApiChecker.checkApi(response);
  }

  TextEditingController searchController = TextEditingController();
  Rx<Status> searchStatus = Status.completed.obs;
  RxList<NearbyShopUpdate> searchedShopList = <NearbyShopUpdate>[].obs;

  List<NearbyShopUpdate>? _allShopsForSearch;

  searchShop({required String shopName}) async {
    if (shopName.trim().isEmpty) {
      // home lists hold only one page now; the empty search lists every salon
      searchedShopList.assignAll(_allShopsForSearch ?? topRateShopList);
      searchStatus.value = Status.completed;
      if (_allShopsForSearch == null) {
        try {
          final response = await ApiClient.getData(
              "${ApiUrl.getNearbyShop}?topRated=true");
          if (response.statusCode == 200 && response.body["data"] is List) {
            _allShopsForSearch = _uniqueShops(response.body["data"], const []);
            if (searchController.text.trim().isEmpty) {
              searchedShopList.assignAll(_allShopsForSearch!);
            }
          }
        } catch (e) {
          debugPrint("Loading all shops for search failed: $e");
        }
      }
      return;
    }

    searchStatus.value = Status.loading;
    try {
      var response = await ApiClient.getData(
          "${ApiUrl.searchShopName}=${Uri.encodeComponent(shopName.trim())}");
      if (response.statusCode == 200 &&
          response.body != null &&
          response.body["data"] != null) {
        searchedShopList.value = List<NearbyShopUpdate>.from(
          response.body["data"].map((x) => NearbyShopUpdate.fromMap(x)),
        );
      } else {
        searchedShopList.clear();
      }
    } catch (e) {
      searchedShopList.clear();
    } finally {
      searchStatus.value = Status.completed;
    }
  }

  /// Called whenever the home screen opens: cached lists show at once,
  /// older ones are refreshed in the background.
  Future<void> loadHome() async {
    final bool hasData =
        nearbyShopList.isNotEmpty || topRateShopList.isNotEmpty;
    if (hasData &&
        _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) < _freshFor) {
      return;
    }
    if (hasData) {
      await Future.wait<void>([
        getTopRateShop(silent: true),
        getNearByShop(silent: true),
      ]);
      _loadedAt = DateTime.now();
      return;
    }
    await initLocationAndFetchShops();
  }

  // Lists load at once (last known or profile location); the permission prompt
  // and the GPS fix run alongside and only re-sort "near you" afterwards
  Future<void> initLocationAndFetchShops() async {
    LocationPermission permission = LocationPermission.denied;
    try {
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          latitude.value = lastPosition.latitude;
          longitude.value = lastPosition.longitude;
        }
      }
    } catch (e) {
      debugPrint("Silent location fetch failed: $e");
    }
    _applyProfileLocationFallbackIfEmpty();
    final lists = Future.wait<void>([
      getTopRateShop(),
      getNearByShop(),
    ]);
    _askPermissionAndRefine(permission);
    await lists;
    _loadedAt = DateTime.now();
  }

  Future<void> _askPermissionAndRefine(LocationPermission permission) async {
    try {
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        await _refineLocation();
      }
    } catch (e) {
      debugPrint("Location permission failed: $e");
    }
  }

  // Re-sorts "near you" only if the real position differs by more than 1 km
  Future<void> _refineLocation() async {
    try {
      final double oldLat = latitude.value;
      final double oldLng = longitude.value;
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 10),
      );
      final bool hadLocation = oldLat != 0.0 || oldLng != 0.0;
      final double moved = hadLocation
          ? Geolocator.distanceBetween(
              oldLat, oldLng, position.latitude, position.longitude)
          : double.infinity;
      if (moved > 1000) {
        latitude.value = position.latitude;
        longitude.value = position.longitude;
        await getNearByShop(silent: true);
      }
    } catch (e) {
      debugPrint("Location refresh failed: $e");
    }
  }

  void _applyProfileLocationFallbackIfEmpty() {
    if (latitude.value == 0.0 && longitude.value == 0.0) {
      if (Get.isRegistered<ProfileController>()) {
        final profile = Get.find<ProfileController>().profileData.value;
        final coords = profile.location?.coordinates;
        if (coords != null &&
            coords.length >= 2 &&
            (coords[0] != 0.0 || coords[1] != 0.0)) {
          longitude.value = coords[0];
          latitude.value = coords[1];
        }
      }
    }
  }

  Future<bool> _showLocationPermissionRationale() async {
    bool proceed = false;
    await Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.location_on_rounded,
                color: AppColors.primaryColor),
            const SizedBox(width: 8),
            Text("Location Access".tr),
          ],
        ),
        content: Text(
          "We use your location to find and show salons and shops nearby to you, allowing you to book appointments at convenient locations."
              .tr,
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () {
              proceed = false;
              Get.back();
            },
            child:
                Text("Not Now".tr, style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              proceed = true;
              Get.back();
            },
            child: Text("Continue".tr,
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    return proceed;
  }

  Future<void> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      bool proceed = await _showLocationPermissionRationale();
      if (!proceed) {
        getNearByShop();
        return;
      }
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      // Location is optional: fetch without it
      getNearByShop();
      return;
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      getCurrentLocation().whenComplete(() => getNearByShop());
    } else {
      getNearByShop();
    }
  }

  // Low accuracy works with ACCESS_COARSE_LOCATION
  Future<void> getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      latitude.value = position.latitude;
      longitude.value = position.longitude;
    } catch (e) {
      // Fail silently
      debugPrint("Failed to get location: $e");
    }
  }
}
