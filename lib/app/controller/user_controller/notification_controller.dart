import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'package:carenes/app/data/models/notification_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/notification_router.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/pending_request_service.dart';
import 'package:carenes/app/data/services/socket_service.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController {
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  Rx<NotificationData> notificationData = NotificationData().obs;

  int page = 1;
  RxBool isMoreLoading = false.obs;
  ScrollController scrollController = ScrollController();

  void addScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        int totalPage = notificationData.value.meta?.totalPage ?? 1;
        if (page < totalPage && !isMoreLoading.value) {
          getNotification(isLoadMore: true);
        }
      }
    });
  }

  /// Opens the booking / chat a notification refers to (no-op for old types).
  void openNotification(Result data) {
    NotificationRouter.open(
      type: data.type,
      bookingId: data.bookingId,
      conversationId: data.conversationId,
    );
  }

  /// Refreshes the unread badge from GET /notification/unread-count.
  Future<void> fetchUnreadCount() async {
    try {
      final String token =
          await SharePrefsHelper.getString(AppConstants.bearerToken);
      if (token.isEmpty) return;
      final response = await ApiClient.getData(ApiUrl.notificationUnreadCount);
      if (response.statusCode == 200 && response.body is Map) {
        final count = response.body['data']?['count'];
        if (count is num) notificationCount.value = count.toInt();
      }
    } catch (_) {}
  }

  // fetch notifications
  getNotification({bool isLoadMore = false}) async {
    // Abort if unauthenticated to avoid 401 unauthorized errors on notification endpoint
    final String token =
        await SharePrefsHelper.getString(AppConstants.bearerToken);
    if (token.isEmpty) {
      setRxRequestStatus(Status.completed);
      return;
    }

    if (isLoadMore) {
      page++;
      isMoreLoading.value = true;
    } else {
      fetchUnreadCount();
      page = 1;
      setRxRequestStatus(Status.loading);
    }
    refresh();

    var response =
        await ApiClient.getData("${ApiUrl.notificationApi}?page=$page");

    if (response.statusCode == 200) {
      try {
        var newData = NotificationData.fromJson(response.body["data"]);
        if (isLoadMore) {
          notificationData.value.result?.addAll(newData.result ?? []);
          notificationData.value.meta = newData.meta;
          isMoreLoading.value = false;
        } else {
          notificationData.value = newData;
          setRxRequestStatus(Status.completed);
        }
      } catch (e) {
        if (isLoadMore) {
          page--;
          isMoreLoading.value = false;
        } else {
          setRxRequestStatus(Status.error);
        }
      }
    } else {
      if (isLoadMore) {
        page--;
        isMoreLoading.value = false;
      } else {
        if (response.statusText == ApiClient.noInternetMessage) {
          setRxRequestStatus(Status.internetError);
        } else {
          setRxRequestStatus(Status.error);
        }
        ApiChecker.checkApi(response);
      }
    }
    notificationData.refresh();
  }

  /// Accept Booking
  RxBool isAcceptLoading = false.obs;

  acceptBooking({required String id, required String status, String? bookingId, String? reason}) async {
    isAcceptLoading.value = true;

    Map<String, String> body = {"status": status};

    try {
      // Declines with a booking id go through the pending-request endpoint,
      // which stores the optional reason
      if (status == 'reject' && bookingId != null && bookingId.isNotEmpty) {
        // the service shows the confirmation toast
        await PendingRequestService.respond(
            bookingId: bookingId, accept: false, reason: reason);
        return;
      }
      var response =
          await ApiClient.patchData(ApiUrl.bookingAccept(id), jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(
            message: PendingRequestService.answeredMessage(status == 'accept',
                informCustomer: await NotificationRouter.isOwner()));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isAcceptLoading.value = false;
    }
  }

  /// seeNotification
  RxBool isSeen = false.obs;

  seeNotification() async {
    isSeen.value = true;

    Map<String, String> body = {};

    try {
      var response =
          await ApiClient.patchData(ApiUrl.seeNotification, jsonEncode(body));
      if (response.statusCode == 200) {
        notificationCount.value = 0; // Reset count after marking as seen
        notificationData.value.result?.clear();
        getNotification();
        onNotification();
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isSeen.value = false;
    }
  }

  /// Reschedule Booking
  RxBool isRescheduleLoading = false.obs;

  rescheduleAc({required String id, required String status, String? bookingId, String? reason}) async {
    isRescheduleLoading.value = true;

    Map<String, String> body = {"status": status};

    try {
      if (status == 'reject' && bookingId != null && bookingId.isNotEmpty) {
        // the service shows the confirmation toast
        await PendingRequestService.respond(
            bookingId: bookingId, accept: false, reason: reason);
        return;
      }
      var response = await ApiClient.patchData(
          ApiUrl.rescheduleAccept(id), jsonEncode(body));
      if (response.statusCode == 200) {
        toastMessage(
            message: PendingRequestService.answeredMessage(status == 'accept',
                informCustomer: await NotificationRouter.isOwner()));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isRescheduleLoading.value = false;
    }
  }

  /// Notification Count
  var notificationCount = 0.obs; // Observable variable

  /// Notification Socket
  onNotification() {
    SocketApi.socket?.on('notification', (value) {
      try {
        if (value is Map<String, dynamic>) {
          if (value.containsKey('unseenCount') && value['unseenCount'] is int) {
            notificationCount.value = value['unseenCount'];
          }

          if (value.containsKey('latestNotification') &&
              value['latestNotification'] is Map<String, dynamic>) {
            var newNotification = Result.fromJson(value['latestNotification']);

            notificationData.value.result?.insert(0, newNotification);
            notificationData.refresh();
          }
        } else {}
      } catch (e) {
        debugPrint('Error handling socket notification: $e');
      }
    });
  }

  @override
  void onInit() {
    onNotification();
    addScrollListener();
    super.onInit();
  }
}
