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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡GetUpcoming💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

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
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getUpcomingBooking);

    if (response.statusCode == 200) {
      final rawBooking = BookingData.fromJson(response.body["data"]);
      final allResults = rawBooking.result ?? [];

      final upcomingList = <Result>[];
      final pastList = <PreviousResultList>[];
      final now = DateTime.now();

      for (var b in allResults) {
        // an appointment stays "upcoming" until it has ended (start + duration)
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getPreviousBooking💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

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
    setRxRequestStatus(Status.loading);
    refresh();
    final responses = await Future.wait([
      ApiClient.getData(ApiUrl.getPreviousBooking),
      ApiClient.getData(ApiUrl.getCancelledBooking),
    ]);
    var response = responses[0];

    if (response.statusCode == 200) {
      final completed = PreviousBookingData.fromJson(response.body["data"]);
      // Q7a: cancelled bookings (12 months) sit in the same history list;
      // an older backend without the filter simply returns none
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡cancelBooking💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡BookingComplete💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡CreateRating💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡GetSingleBooking💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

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

  @override
  void onInit() {
    getUpcomingBooking();
    getPreviousBooking();
    super.onInit();
  }
}
