import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'package:carenes/app/data/models/booking_payment_info.dart';
import 'package:carenes/app/data/models/owner_booking_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';

class OwnerHomeController extends GetxController {
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  final bookingDateList = <Result>[].obs;
  int _requestSeq = 0;
  String? _loadedKey; // account + date of the list on screen

  Future<void> getBookingSort({required String date}) async {
    final seq = ++_requestSeq;
    final key =
        "${await SharePrefsHelper.getString(AppConstants.bearerToken)}|$date";
    if (seq != _requestSeq) return;

    // Same day already shown: refresh in place without the loader
    final silent =
        _loadedKey == key && rxRequestStatus.value == Status.completed;
    if (!silent) setRxRequestStatus(Status.loading);

    var response = await ApiClient.getData(ApiUrl.getShopDateShort(date));
    if (seq != _requestSeq) return; // a newer date was requested meanwhile

    if (response.statusCode == 200) {
      var data = OwnerBookingData.fromJson(response.body["data"]);
      bookingDateList.value = data.result ?? [];
      _loadedKey = key;
      setRxRequestStatus(Status.completed);
    } else {
      if (silent) {
        // keep the data on screen
      } else if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  RxBool isCancelBooking = false.obs;

  cancelBooking({required String bookingId}) async {
    isCancelBooking.value = true;
    Map<String, dynamic> body = {"bookingId": bookingId.toString()};
    try {
      var response =
          await ApiClient.postData(ApiUrl.cancelBooking, jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(message: ApiErrorMessage.from(response));
      } else if (response.statusCode == 400) {
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isCancelBooking.value = false;
    }
  }

  RxBool isMark = false.obs;

  /// Returns true on success; the caller closes the sheet and reloads the
  /// selected day.
  Future<bool> markAdd({required String id}) async {
    isMark.value = true;

    Map<String, dynamic> body = {};
    try {
      var response =
          await ApiClient.patchData(ApiUrl.markNoSHow(id), jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(message: ApiErrorMessage.from(response));
        return true;
      }
      ApiChecker.checkApi(response);
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isMark.value = false;
    }
    return false;
  }

  RxBool isMarkComplete = false.obs;

  /// Returns true on success; the caller closes the sheet and reloads the
  /// selected day.
  Future<bool> markComplete({required String bookingId}) async {
    isMarkComplete.value = true;

    Map<String, dynamic> body = {};
    try {
      var response = await ApiClient.patchData(
          ApiUrl.bookingComplete(bookingId), jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(message: "Booking marked as complete!".tr);
        return true;
      }
      ApiChecker.checkApi(response);
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isMarkComplete.value = false;
    }
    return false;
  }

  // N-02: mark a pay-at-salon booking as cancelled
  RxBool isMarkCanceled = false.obs;

  /// Returns null on failure; else whether a walk-in customer was e-mailed
  /// (`email`; false for account customers, who get push + e-mail anyway).
  Future<Map<String, bool>?> markBookingCanceled(
      {required String bookingId, String? reason}) async {
    isMarkCanceled.value = true;
    try {
      final body = <String, dynamic>{
        if (reason != null && reason.trim().isNotEmpty) "reason": reason.trim(),
      };
      final response = await ApiClient.patchData(
          ApiUrl.markBookingCanceled(bookingId), jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(message: "The appointment was marked as cancelled.".tr);
        final data = response.body is Map ? response.body["data"] : null;
        final notified = data is Map ? data["walkInNotified"] : null;
        return {
          "email": notified is Map && notified["email"] == true,
        };
      }
      if (response.statusCode == 400 || response.statusCode == 409) {
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isMarkCanceled.value = false;
    }
    return null;
  }

  // N-01: refunds of online bookings
  RxBool isRefunding = false.obs;

  /// Payment block (refunds, refund window, payout) of one booking.
  Future<BookingPaymentInfo?> loadBookingPayment(String bookingId) async {
    try {
      final response =
          await ApiClient.getData(ApiUrl.getSingleBooking(bookingId));
      if (response.statusCode == 200 && response.body is Map) {
        final data = response.body["data"];
        return data is Map<String, dynamic>
            ? BookingPaymentInfo.fromJson(data["payment"])
            : null;
      }
      ApiChecker.checkApi(response);
    } catch (_) {}
    return null;
  }

  /// Refunds [amount] EUR to the customer; returns the updated payment block.
  Future<BookingPaymentInfo?> refundBooking({
    required String bookingId,
    required double amount,
    String? note,
  }) async {
    isRefunding.value = true;
    try {
      final body = <String, dynamic>{
        "amount": double.parse(amount.toStringAsFixed(2)),
        if (note != null && note.trim().isNotEmpty) "note": note.trim(),
      };
      final response =
          await ApiClient.postData(ApiUrl.salonRefund(bookingId), jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(message: "The refund has been issued.".tr);
        final data = response.body is Map ? response.body["data"] : null;
        return BookingPaymentInfo.fromJson(data);
      }
      if (response.statusCode == 400 || response.statusCode == 409) {
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isRefunding.value = false;
    }
    return null;
  }
}
