import 'dart:convert';
import 'package:carenes/app/data/services/social_auth_service.dart';

import 'package:flutter/foundation.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/core/dependency_injection/dependency.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/api_error_message.dart';
import 'package:carenes/app/data/services/notification_service.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:carenes/app/data/services/socket_service.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:get/get.dart';

class ApiChecker {
  static bool _isLoggingOut = false;

  /// Check if the response indicates token expiration or 401 unauthorized
  static bool isTokenExpired(Response response, {String? uri}) {
    if (uri != null) {
      final lowerUri = uri.toLowerCase();
      // Exclude authentication/login endpoints and notification queries where authorization checks must not logout
      if (lowerUri.contains('/auth/login') ||
          lowerUri.contains('/user/verify') ||
          lowerUri.contains('/auth/verify') ||
          lowerUri.contains('/auth/reset') ||
          lowerUri.contains('/user/register') ||
          lowerUri.contains('/notification')) {
        return false;
      }
    }

    final body = response.body;
    String? message;
    if (body != null && body is Map && body["message"] != null) {
      message = body["message"].toString().toLowerCase();
    } else if (response.statusText != null) {
      message = response.statusText!.toLowerCase();
    }

    // Role-based or endpoint-level authorization failures (e.g. backend returning 401 with
    // "Your are not authorized 1", "Your are not authorized 2", "not authorized 3" instead of 403)
    // must NOT log out the user, as the authentication token itself is completely valid.
    if (message != null &&
        (message.contains("not authorized") ||
            message.contains("permission denied") ||
            message.contains("forbidden") ||
            message.contains("not allowed"))) {
      return false;
    }

    if (message != null) {
      if (message.contains("jwt expired") ||
          message.contains("token expired") ||
          message.contains("token is expired") ||
          message.contains("invalid token") ||
          message.contains("jwt malformed") ||
          message.contains("token invalid") ||
          message.contains("session expired") ||
          message.contains("jwt must be provided")) {
        return true;
      }
    }

    if (response.statusCode == 401) return true;

    return false;
  }

  // handle full logout and data cleanup
  /// Perform full clean logout when user logs out, token expires, or 401 is returned.
  /// Wipes all local storage entries, clears credentials, terminates sockets, and redirects to sign in.
  static Future<void> handleLogout({
    String? message,
    bool showMessage = true,
  }) async {
    if (_isLoggingOut) return;
    _isLoggingOut = true;

    try {
      debugPrint('========================================================');
      debugPrint('🚪 [LOGOUT] Initiating complete logout and data cleanup...');
      debugPrint('========================================================');

      // 0. Unregister this device's push token server-side while the token is
      // still valid. Errors and slow networks must never block the logout.
      try {
        final String token =
            await SharePrefsHelper.getString(AppConstants.bearerToken);
        final String playerId = OneSignal.User.pushSubscription.id ?? '';
        if (token.isNotEmpty && playerId.isNotEmpty) {
          await ApiClient.postData(
            ApiUrl.deviceLogout,
            jsonEncode({"playerId": playerId}),
          ).timeout(const Duration(seconds: 4));
        }
      } catch (e) {
        debugPrint("🚨 [LOGOUT] Device logout error: $e");
      }

      // forget the Google account choice, so the next sign-in asks again
      await SocialAuthService.signOut();

      // 1. Completely wipe ALL data from local storage without preserving any keys
      // Clearing every local storage entry guarantees no user credentials, session tokens,
      // or cached preferences leak into subsequent sessions or role changes.
      await SharePrefsHelper.clearAll(preserveLanguage: true);

      // 2. Clear in-memory token
      ApiClient.bearerToken = "";

      // 3. Clear text editing controllers and form credentials in AuthController
      if (Get.isRegistered<AuthController>()) {
        final AuthController auth = Get.find<AuthController>();
        auth.clearCredentials();
        auth.isRemember.value = false;
      }

      // 4. Disconnect active socket connection and log disconnection
      try {
        SocketApi.disconnect();
      } catch (e) {
        debugPrint("🚨 [LOGOUT] Socket disconnect error: $e");
      }

      // 5. Disconnect OneSignal user session
      try {
        NotificationService().logoutUser();
      } catch (e) {
        debugPrint("🚨 [LOGOUT] Notification logout error: $e");
      }

      // 6. Forcefully delete ALL GetX controllers to ensure no previous account info or state is retained
      Get.deleteAll(force: true);

      // 7. Re-inject clean bindings for the next session
      DependencyInjection().dependencies();

      if (showMessage) {
        showCustomSnackBar(
          message ?? "Session expired. Please log in again.".tr,
          getXSnackBar: false,
        );
      }

      debugPrint('========================================================');
      debugPrint(
          '✅ [LOGOUT] Successfully cleaned all local storage and state.');
      debugPrint('========================================================');

      // 7. Clear entire navigation stack and redirect to sign in screen
      Get.offAllNamed(AppRoute.signInScreen);
    } catch (e) {
      debugPrint("🚨 [LOGOUT] Error during logout: $e");
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        _isLoggingOut = false;
      });
    }
  }

  static void checkApi(Response response,
      {bool getXSnackBar = false, String? uri}) {
    if (isTokenExpired(response, uri: uri)) {
      handleLogout();
    } else {
      final errorMessage = ApiErrorMessage.from(response);

      if (errorMessage.isNotEmpty) {
        showCustomSnackBar(errorMessage, getXSnackBar: getXSnackBar);
      }
    }
  }
}
