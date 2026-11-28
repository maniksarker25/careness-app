import 'dart:io';

import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands the salon location over to the platform's maps app for navigation.
///
/// Coordinates come from the backend as GeoJSON `[longitude, latitude]`.
/// When no coordinates are available the street address is used as the
/// destination instead.
class MapLauncherHelper {
  MapLauncherHelper._();

  static Future<void> openRoute({
    List<double>? coordinates,
    String? address,
    String? label,
  }) async {
    final bool hasCoordinates = coordinates != null && coordinates.length >= 2;
    final String trimmedAddress = address?.trim() ?? "";

    if (!hasCoordinates && trimmedAddress.isEmpty) {
      toastMessage(message: "Location not available".tr);
      return;
    }

    // GeoJSON order is [lng, lat]
    final String destination = hasCoordinates
        ? "${coordinates[1]},${coordinates[0]}"
        : trimmedAddress;

    final Uri uri = Platform.isIOS
        ? Uri.https("maps.apple.com", "/", {
            "daddr": destination,
            if (label != null && label.trim().isNotEmpty) "q": label.trim(),
          })
        : Uri.https("www.google.com", "/maps/dir/", {
            "api": "1",
            "destination": destination,
          });

    try {
      final bool opened =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        toastMessage(message: "Could not open maps".tr);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Failed to open maps: $e");
      toastMessage(message: "Could not open maps".tr);
    }
  }
}
