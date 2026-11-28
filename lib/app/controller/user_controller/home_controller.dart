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

  // Latitude and Longitude to fetch nearby shops
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var page = 1.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  void setRxRequestStatusForTop(Status value) =>
      rxRequestStatusForTop.value = value;

  // Lists to hold nearby and top-rated shop data
  RxList<NearbyShopUpdate> nearbyShopList = <NearbyShopUpdate>[].obs;
  RxList<NearbyShopUpdate> topRateShopList = <NearbyShopUpdate>[].obs;

  var isLoading = false.obs; // Flag to track loading state
  var hasMoreData = true.obs; // Flag to track if there's more data to load
  var selectedTab = 'All'.obs; // Flag to track if there's more data to load
  var selectedCategoryId = ''.obs; // Flag to track if there's more data to load

  Future<void> toggleBookmark(
      {required int index, bool isFromNearYou = true}) async {
    final shopId = isFromNearYou
        ? nearbyShopList[index].id.toString()
        : topRateShopList[index].id.toString();

    final newStatus = isFromNearYou
        ? !(nearbyShopList[index].isBookmark ?? false)
        : !(topRateShopList[index].isBookmark ?? false);

    for (var shop in nearbyShopList) {
      if (shop.id.toString() == shopId) {
        shop.isBookmark = newStatus;
      }
    }
    nearbyShopList.refresh();

    for (var shop in topRateShopList) {
      if (shop.id.toString() == shopId) {
        shop.isBookmark = newStatus;
      }
    }
    topRateShopList.refresh();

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
      getTopRateShop(),
      getNearByShop(),
    ]);
  }

  // Load more shops (either nearby or top-rated)
  loadMore(bool isTopRated) async {
    if (isLoading.isTrue || !hasMoreData.isTrue) {
      return; // Prevent loading more if already loading or no more data
    }

    isLoading(true);

    if (isTopRated) {
      await getTopRateShop();
    } else {
      await getNearByShop();
    }

    isLoading(false);
  }

  findCategoryOfShop(bool isTopRated) async {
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

  // Fetch top-rated shops
  Future<void> getTopRateShop() async {
    topRateShopList.clear();

    setRxRequestStatusForTop(Status.loading);

    var query = {"topRated": 'true', "page": page.value, 'take': "1200000"};
    // Add the category filter if selectedTab is not "All"
    if (selectedTab.value != "All") {
      query["shopCategoryId"] = selectedCategoryId.value;
    }

// Convert query map to a query string
    final queryString = Uri(
        queryParameters:
            query.map((key, value) => MapEntry(key, value.toString()))).query;

// Construct the final URL
    final url = "${ApiUrl.getNearbyShop}?$queryString";

    if (kDebugMode) debugPrint('xxx top rated endpoint: $url');

    try {
      var response = await ApiClient.getData(url, query: query);

      if (response.statusCode == 200) {
        if (response.body["data"].isEmpty) {
          hasMoreData.value = false; // No more data available
        } else {
          // Deduplicate incoming shops by shop id to ensure no duplicate cards appear
          final Map<String, NearbyShopUpdate> uniqueShops = {};
          for (final dynamic x in response.body["data"]) {
            final shop = NearbyShopUpdate.fromMap(x);
            final String sId = shop.id?.toString() ?? "";
            if (sId.isNotEmpty && !uniqueShops.containsKey(sId)) {
              uniqueShops[sId] = shop;
            }
          }

          topRateShopList.assignAll(uniqueShops.values.toList());
          topRateShopList.refresh();
        }

        setRxRequestStatusForTop(Status.completed);
      } else {
        handleApiError(response, isTopRated: true);
      }
    } catch (e) {
      setRxRequestStatusForTop(Status.error);
    }
  }

  // fetch nearby shops based on location coordinates and active category filter
  Future<void> getNearByShop() async {
    nearbyShopList.clear();
    setRxRequestStatus(Status.loading);

    // Profile coordinates act as a fast fallback when GPS hardware is inaccessible
    _applyProfileLocationFallbackIfEmpty();

    // Check cached device location quickly so API calls are not delayed waiting for a satellite lock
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

    // Only include lat/lng in query if we have real coordinates
    final bool hasLocation = latitude.value != 0.0 && longitude.value != 0.0;
    final double lat = latitude.value;
    final double lng = longitude.value;

    var query = <String, dynamic>{
      'take': "100000000",
    };
    if (hasLocation) {
      query["latitude"] = lat;
      query["longitude"] = lng;
    }
    // Add the category filter if selectedTab is not "All"
    if (selectedTab.value != "All") {
      query["shopCategoryId"] = selectedCategoryId.value;
    }

// Convert query map to a query string
    final queryString = Uri(
        queryParameters:
            query.map((key, value) => MapEntry(key, value.toString()))).query;

// Construct the final URL
    final url = "${ApiUrl.getNearbyShop}?$queryString";

    try {
      var response = await ApiClient.getData(url, query: query);

      if (response.statusCode == 200) {
        if (response.body["data"].isEmpty) {
          hasMoreData.value = false; // No more data available
        } else {
          _applyProfileLocationFallbackIfEmpty();
          final bool hasLoc = latitude.value != 0.0 && longitude.value != 0.0;
          final double currentLat = latitude.value;
          final double currentLng = longitude.value;

          // Deduplicate shops by unique id to prevent duplicate records from backend response
          final Map<String, NearbyShopUpdate> uniqueShops = {};
          for (final dynamic x in response.body["data"]) {
            final shop = NearbyShopUpdate.fromMap(x);
            final String sId = shop.id?.toString() ?? "";
            if (sId.isNotEmpty && !uniqueShops.containsKey(sId)) {
              uniqueShops[sId] = shop;
            }
          }

          final List<NearbyShopUpdate> items = uniqueShops.values.toList();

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

          nearbyShopList.assignAll(items);
          nearbyShopList.refresh();
        }

        setRxRequestStatus(Status.completed);
      } else {
        handleApiError(response, isTopRated: false);
      }
    } catch (e) {
      setRxRequestStatus(Status.error);
    }
  }

  // Handle API errors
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

  // Search shop by name
  TextEditingController searchController = TextEditingController();
  Rx<Status> searchStatus = Status.completed.obs;
  RxList<NearbyShopUpdate> searchedShopList = <NearbyShopUpdate>[].obs;

  searchShop({required String shopName}) async {
    if (shopName.trim().isEmpty) {
      searchedShopList.clear();
      if (topRateShopList.isNotEmpty) {
        searchedShopList.addAll(topRateShopList);
      } else if (nearbyShopList.isNotEmpty) {
        searchedShopList.addAll(nearbyShopList);
      }
      searchStatus.value = Status.completed;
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

  @override
  void onInit() {
    // Location fetch also fetches nearby and top-rated shops concurrently
    initLocationAndFetchShops();
    super.onInit();
  }

  // initialize gps and profile location without blocking network calls indefinitely
  Future<void> initLocationAndFetchShops() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        // Last known position is immediate and avoids UI delays
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          latitude.value = lastPosition.latitude;
          longitude.value = lastPosition.longitude;
        }

        // Limit getCurrentPosition to 3 seconds so slow GPS signals don't block subsequent API calls
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 3),
        );
        latitude.value = position.latitude;
        longitude.value = position.longitude;
      }
    } catch (e) {
      debugPrint("Silent location fetch failed: $e");
    }
    _applyProfileLocationFallbackIfEmpty();
    await Future.wait<void>([
      getTopRateShop(),
      getNearByShop(),
    ]);
  }

  void _applyProfileLocationFallbackIfEmpty() {
    if (latitude.value == 0.0 && longitude.value == 0.0) {
      if (Get.isRegistered<ProfileController>()) {
        final profile = Get.find<ProfileController>().profileData.value;
        final coords = profile.location?.coordinates;
        if (coords != null &&
            coords.length >= 2 &&
            (coords[0] != 0.0 || coords[1] != 0.0)) {
          // GeoJSON format: [longitude, latitude]
          longitude.value = coords[0];
          latitude.value = coords[1];
        }
      }
    }
  }

  // Show location permission explanation to the user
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

  // Request location permission from the user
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
      // Location is optional - just fetch shops without filtering by location
      getNearByShop();
      return;
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      getCurrentLocation().whenComplete(() =>
          getNearByShop()); // Get the current location and fetch nearby shops
    } else {
      getNearByShop();
    }
  }

  // Get the current location of the user (using LocationAccuracy.low to work with ACCESS_COARSE_LOCATION)
  Future<void> getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      latitude.value = position.latitude;
      longitude.value = position.longitude;
    } catch (e) {
      // Do not show blocking snackbar, handle gracefully
      debugPrint("Failed to get location: $e");
    }
  }
}
