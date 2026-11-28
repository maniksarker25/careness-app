import 'package:carenes/app/data/models/place_search_model.dart';
import 'package:carenes/app/data/services/google_places_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddressController extends GetxController {
  final GooglePlacesService _placesService = GooglePlacesService();

  var places = <PlaceSearchModel>[].obs;

  Rx<LatLng?> destinationLatLng = Rx<LatLng?>(null);

  Future<void> searchPlace(String input) async {
    if (input.isEmpty) return;

    try {
      List<PlaceSearchModel> results = await _placesService.searchPlaces(input);

      places.assignAll(results);
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to fetch search results. Please check your internet connection.",
      );
    }
  }

  Future<void> selectPlace(
      String description, TextEditingController textController) async {
    try {
      List<Location> locations = await locationFromAddress(description);

      if (locations.isNotEmpty) {
        destinationLatLng.value =
            LatLng(locations.first.latitude, locations.first.longitude);
        textController.text = description;
        places.clear();
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to get the location for the selected place. Please try again.",
      );
    }
  }
}
