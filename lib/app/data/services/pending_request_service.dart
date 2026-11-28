import 'dart:convert';

import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:get/get.dart';

/// Calls for responding to / withdrawing a pending booking change request.
class PendingRequestService {
  /// Accept or decline a request made by the other party. Returns true on success.
  static Future<bool> respond({
    required String bookingId,
    required bool accept,
    String? reason,
  }) async {
    final body = <String, dynamic>{
      'action': accept ? 'accept' : 'decline',
      if (!accept && reason != null && reason.trim().isNotEmpty)
        'reason': reason.trim(),
    };
    final response = await ApiClient.patchData(
        ApiUrl.pendingRequestRespond(bookingId), jsonEncode(body));
    return _handle(response);
  }

  /// Withdraw the request made by the current user. Returns true on success.
  static Future<bool> withdraw(String bookingId) async {
    final response =
        await ApiClient.deleteData(ApiUrl.pendingRequest(bookingId));
    return _handle(response);
  }

  static bool _handle(Response response) {
    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }
    ApiChecker.checkApi(response);
    return false;
  }
}
