import 'package:carenes/app/controller/map_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LiveLocationScreen extends StatelessWidget {
  LiveLocationScreen({super.key});

  final MapController _mapController = Get.find<MapController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.liveLocation.tr,
        iconData: Icons.arrow_back,
      ),
      body: GoogleMap(
        onMapCreated: _mapController.onMapCreated,
        initialCameraPosition: CameraPosition(
          target: _mapController.currentPosition.value,
          zoom: 10.0,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        cameraTargetBounds: CameraTargetBounds.unbounded,
        markers: _mapController.currentMarkerLocation.value != null
            ? {_mapController.currentMarkerLocation.value!}
            : {},
      ),
      );
  }
}
