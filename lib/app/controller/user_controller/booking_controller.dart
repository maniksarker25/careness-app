import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';

import 'package:carenes/app/data/models/user/booking_model.dart';
import 'package:carenes/app/data/models/user/previous_booking_model.dart';
import 'package:carenes/app/data/models/user/single_booking_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class BookingController extends GetxController {
  var isUpcoming = true.obs;

  // booking details screen
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  // list tabs: own status each; loader only until the first successful load
  final upcomingStatus = Status.loading.obs;
  final previousStatus = Status.loading.obs;
  bool _upcomingLoaded = false;
  bool _previousLoaded = false;

  Status get listStatus =>
      isUpcoming.value ? upcomingStatus.value : previousStatus.value;

  Rx<BookingData> bookingData = BookingData().obs;
  final List<PreviousResultList> _pastFromUpcoming = [];

  DateTime? _appointmentEnd(Result b) {
    final end = DateTime.tryParse(b.endTime ?? '');
    if (end != null) return end;
    final start = DateTime.tryParse(b.startTime ?? '');
    if (start == null) return null;
    return start.add(Duration(minutes: b.totalDuration ?? 0));
  }

  getUpcomingBooking() async {
    if (!_upcomingLoaded) upcomingStatus.value = Status.loading;
    var response = await ApiClient.getData(ApiUrl.getUpcomingBooking);

    if (response.statusCode == 200) {
      final rawBooking = BookingData.fromJson(response.body["data"]);
      final allResults = rawBooking.result ?? [];

      final upcomingList = <Result>[];
      final pastList = <PreviousResultList>[];
      final now = DateTime.now();

      for (var b in allResults) {
        // Upcoming until it has ended (start + duration)
        bool isPast = false;
        final end = _appointmentEnd(b);
        if (end != null && !end.isAfter(now)) {
          isPast = true;
        }
        if (b.status?.toLowerCase() == 'completed' ||
            b.status?.toLowerCase() == 'cancelled') {
          isPast = true;
        }

        if (isPast) {
          try {
            pastList.add(PreviousResultList.fromJson(
                Map<String, dynamic>.from(b.toJson())));
          } catch (_) {}
        } else {
          upcomingList.add(b);
        }
      }

      rawBooking.result = upcomingList;
      bookingData.value = rawBooking;

      _pastFromUpcoming.clear();
      _pastFromUpcoming.addAll(pastList);
      _mergePastBookings();

      _upcomingLoaded = true;
      upcomingStatus.value = Status.completed;
    } else if (!_upcomingLoaded) {
      upcomingStatus.value = response.statusText == ApiClient.noInternetMessage
          ? Status.internetError
          : Status.error;
      ApiChecker.checkApi(response);
    }
  }

  Rx<PreviousBookingData> previousBookingData = PreviousBookingData().obs;

  void _mergePastBookings() {
    if (_pastFromUpcoming.isEmpty) return;
    final currentList = previousBookingData.value.result ?? [];
    final existingIds = currentList.map((e) => e.id ?? "").toSet();

    final toAdd = <PreviousResultList>[];
    for (var p in _pastFromUpcoming) {
      final id = p.id ?? "";
      if (id.isNotEmpty && !existingIds.contains(id)) {
        toAdd.add(p);
      }
    }
    if (toAdd.isNotEmpty) {
      previousBookingData.value = PreviousBookingData(
        meta: previousBookingData.value.meta,
        result: [...toAdd, ...currentList],
      );
    }
  }

  getPreviousBooking() async {
    if (!_previousLoaded) previousStatus.value = Status.loading;
    final responses = await Future.wait([
      ApiClient.getData(ApiUrl.getPreviousBooking),
      ApiClient.getData(ApiUrl.getCancelledBooking),
    ]);
    var response = responses[0];

    if (response.statusCode == 200) {
      final completed = PreviousBookingData.fromJson(response.body["data"]);
      // Q7a: cancelled bookings (12 months) are merged into history
      final cancelledResponse = responses[1];
      final cancelled = cancelledResponse.statusCode == 200
          ? (PreviousBookingData.fromJson(cancelledResponse.body["data"])
                  .result ??
              [])
          : <PreviousResultList>[];
      final merged = <PreviousResultList>[
        ...(completed.result ?? <PreviousResultList>[]),
        ...cancelled,
      ]
        ..sort((a, b) => (b.startTime ?? DateTime(0))
            .compareTo(a.startTime ?? DateTime(0)));
      previousBookingData.value =
          PreviousBookingData(meta: completed.meta, result: merged);
      _mergePastBookings();

      _previousLoaded = true;
      previousStatus.value = Status.completed;
    } else if (!_previousLoaded) {
      previousStatus.value = response.statusText == ApiClient.noInternetMessage
          ? Status.internetError
          : Status.error;
      ApiChecker.checkApi(response);
    }
  }

  RxBool isCancelBooking = false.obs;

  cancelBooking({required String id}) async {
    isCancelBooking.value = true;

    Map<String, dynamic> body = {"bookingId": id.toString()};

    try {
      var response =
          await ApiClient.postData(ApiUrl.cancelBooking, jsonEncode(body));
      if (response.statusCode == 200) {
        Get.back();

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

  RxBool isCompleteBooking = false.obs;

  completeBooking({required String bookingId}) async {
    isCompleteBooking.value = true;
    try {
      var response = await ApiClient.patch(
          url: ApiUrl.bookingComplete(bookingId), body: {});
      if (response.statusCode == 200) {
        Get.back();

        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isCompleteBooking.value = false;
    }
  }

  final shopRatingDescriptionController = TextEditingController();

  RxBool isRatingLoading = false.obs;

  ratingCreate(
      {required String shopId,
      required String staffId,
      required int shopRating,
      required int staffRating}) async {
    isRatingLoading.value = true;

    Map<String, dynamic> body = {
      "shop": shopId.toString(),
      "staff": staffId.toString(),
      "shopRating": shopRating,
      "shopRatingDescription": shopRatingDescriptionController.text,
      "staffRating": staffRating
    };

    try {
      var response =
          await ApiClient.postData(ApiUrl.ratingCreate, jsonEncode(body));
      if (response.statusCode == 201) {
        Get.back();

        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isRatingLoading.value = false;
    }
  }

  Rx<SingleBookingData> singleBookingData = SingleBookingData().obs;

  getSingleBooking({required String bookingId}) async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getSingleBooking(bookingId));

    if (response.statusCode == 200) {
      singleBookingData.value =
          SingleBookingData.fromJson(response.body["data"]);
      setRxRequestStatus(Status.completed);
      refresh();
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

}
