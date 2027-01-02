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

  static bool isTokenExpired(Response response, {String? uri}) {
    if (uri != null) {
      final lowerUri = uri.toLowerCase();
      // Auth and notification endpoints must never trigger logout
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

    // Backend sends 401 "not authorized" for role errors too: token is valid, no logout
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

  /// Full logout: wipe storage, disconnect sockets, go to sign in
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

      // Unregister the push token while the token is valid; never block logout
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

      // Wipe ALL local storage so nothing leaks into the next session
      await SharePrefsHelper.clearAll(preserveLanguage: true);

      ApiClient.bearerToken = "";

      if (Get.isRegistered<AuthController>()) {
        final AuthController auth = Get.find<AuthController>();
        auth.clearCredentials();
        auth.isRemember.value = false;
      }

      try {
        SocketApi.disconnect();
      } catch (e) {
        debugPrint("🚨 [LOGOUT] Socket disconnect error: $e");
      }

      try {
        NotificationService().logoutUser();
      } catch (e) {
        debugPrint("🚨 [LOGOUT] Notification logout error: $e");
      }

      // Delete all GetX controllers so no account state survives
      Get.deleteAll(force: true);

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

      // Clear the navigation stack, go to sign in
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
