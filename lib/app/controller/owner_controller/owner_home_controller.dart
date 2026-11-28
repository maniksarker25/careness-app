import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';
import 'package:carenes/app/data/models/owner_booking_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OwnerHomeController extends GetxController {
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Get DateShop💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  final bookingDateList = <Result>[].obs; // List of bookings
  getBookingSort({required String date}) async {
    setRxRequestStatus(Status.loading);

    var response = await ApiClient.getData(ApiUrl.getShopDateShort(date));

    if (response.statusCode == 200) {
      var data = OwnerBookingData.fromJson(response.body["data"]);
      bookingDateList.value = data.result ?? [];
      setRxRequestStatus(Status.completed);
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        setRxRequestStatus(Status.internetError);
      } else {
        setRxRequestStatus(Status.error);
      }
      ApiChecker.checkApi(response);
    }
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡CancelBooking💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡CancelBooking💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxBool isMark = false.obs;

  markAdd({required String id}) async {
    isMark.value = true;

    Map<String, dynamic> body = {};
    try {
      var response =
          await ApiClient.patchData(ApiUrl.markNoSHow(id), jsonEncode(body));
      if (response.statusCode == 200) {
        Get.back();
        // bookingDateList.refresh();
        getBookingSort(date: DateFormat('yyyy-MM-dd').format(DateTime.now()));
        toastMessage(message: ApiErrorMessage.from(response));
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isMark.value = false;
    }
  }

  ///: <<<<<<=== Mark as Complete ===>>>>>>>
  RxBool isMarkComplete = false.obs;

  markComplete({required String bookingId}) async {
    isMarkComplete.value = true;

    Map<String, dynamic> body = {};
    try {
      var response = await ApiClient.patchData(
          ApiUrl.bookingComplete(bookingId), jsonEncode(body));
      if (response.statusCode == 200) {
        Get.back();
        getBookingSort(date: DateFormat('yyyy-MM-dd').format(DateTime.now()));
        toastMessage(message: "Booking marked as complete!".tr);
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      toastMessage(message: "Something went wrong. Please try again.".tr);
    } finally {
      isMarkComplete.value = false;
    }
  }
}
