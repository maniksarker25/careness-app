import 'dart:convert';

import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/notification_router.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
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
    final ok = _handle(response);
    if (ok) {
      // the other party is notified by the backend; tell the user so
      final isOwner = await NotificationRouter.isOwner();
      toastMessage(message: _answeredMessage(accept, informCustomer: isOwner));
    }
    return ok;
  }

  /// Confirmation toast after answering a request (also used by legacy paths).
  static String answeredMessage(bool accept, {required bool informCustomer}) =>
      _answeredMessage(accept, informCustomer: informCustomer);

  static String _answeredMessage(bool accept, {required bool informCustomer}) {
    if (informCustomer) {
      return accept
          ? "Request accepted – the customer has been informed.".tr
          : "Request declined – the customer has been informed.".tr;
    }
    return accept
        ? "Request accepted – the salon has been informed.".tr
        : "Request declined – the salon has been informed.".tr;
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
