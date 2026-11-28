import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ShopMapShowScreen extends StatelessWidget {
  const ShopMapShowScreen({
    super.key,
    this.latLng,
    required this.appBarTitle,
  });

  final LatLng? latLng;
  final String appBarTitle;

  @override
  Widget build(BuildContext context) {
    LatLng validLatLng = const LatLng(48.8306, 9.3146); // Default Waiblingen, Germany
    if (latLng != null &&
        latLng!.latitude >= -90.0 &&
        latLng!.latitude <= 90.0 &&
        latLng!.longitude >= -180.0 &&
        latLng!.longitude <= 180.0 &&
        !latLng!.latitude.isNaN &&
        !latLng!.longitude.isNaN) {
      validLatLng = latLng!;
    }

    return Scaffold(
      appBar: CustomAppBar(
        appBarContent: appBarTitle,
        iconData: Icons.arrow_back,
      ),
      body: SizedBox(
        height: Get.height,
        width: Get.width,
        child: GoogleMap(
          initialCameraPosition: CameraPosition(
            target: validLatLng,
            zoom: 15,
          ),
          onMapCreated: (controller) {},
          myLocationButtonEnabled: false,
          zoomControlsEnabled: true,
          markers: {
            Marker(
              markerId: const MarkerId("selected-location"),
              position: validLatLng,
              infoWindow: InfoWindow(
                title: appBarTitle,
                snippet: AppStrings.shopLocation.tr,
              ),
            ),
          },
        ),
      ),
    );
  }
}
