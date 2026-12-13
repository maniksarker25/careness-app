import 'dart:convert';

import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/staff_available_time.dart';
import 'package:carenes/app/data/models/user/staff_available_date_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class UserRescheduleController extends GetxController {
  // ======================= Reschedule Variables =======================
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;
  final rescheduleDateController = TextEditingController();
  final rescheduleTimeController = TextEditingController();
  RxBool isReschedule = false.obs;

  reschedule({required String bookingId}) async {
    isReschedule.value = true;
    update();

    Map<String, String> body = {
      "bookingId": bookingId,
      "rescheduleDate": rescheduleDateController.text,
      "rescheduleTime": rescheduleTimeController.text
    };

    var response = await ApiClient.postData(
      ApiUrl.rescheduleApi,
      jsonEncode(body),
    );

    if (response.statusCode == 200) {
      Get.dialog(const Aleart(), barrierDismissible: false);
    } else {
      ApiChecker.checkApi(response);
    }

    isReschedule.value = false;
    update();
  }

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getAvailableDate💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxList<StaffDateList> staffDateList = <StaffDateList>[].obs;

  getAvailableDate(
      {required String staffId,
      int? durationMinutes,
      String? excludeBookingId}) async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getAvailableDates(staffId,
        durationMinutes: durationMinutes, excludeBookingId: excludeBookingId));

    if (response.statusCode == 200) {
      staffDateList.value = List<StaffDateList>.from(
          response.body["data"].map((x) => StaffDateList.fromJson(x)));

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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getTime Available💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

  RxList<StaffAvailableTimeList> staffAvailableTimeList =
      <StaffAvailableTimeList>[].obs;

  getTime(
      {required String staffId,
      required String date,
      int? durationMinutes,
      String? excludeBookingId}) async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getAvailableTime(
        staffId, date,
        durationMinutes: durationMinutes, excludeBookingId: excludeBookingId));

    if (response.statusCode == 200) {
      staffAvailableTimeList.value = StaffAvailableTimeList.parseRawData(response.body["data"]);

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

class Aleart extends StatelessWidget {
  const Aleart({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Spacer(),
              GestureDetector(
                  onTap: () {
                    // close the dialog and leave the reschedule screen so the
                    // caller can refresh the booking
                    Get.back();
                    Get.back(result: true);
                  },
                  child: Assets.icons.closeSmall.svg()),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.primaryColor,
              shape: BoxShape.circle,
            ),
            child: Assets.icons.right.svg(),
          ),
          // localize confirmation message and CTA to stay consistent with active app language
          CustomText(
            top: 15,
            bottom: 15,
            maxLines: 3,
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: AppColors.black,
            text: AppStrings.rescheduleSuccessMessage.tr,
          ),
          SizedBox(
            height: 20.h,
          ),
          CustomButton(
            isRadius: true,
            onTap: () {
              Get.offAllNamed(AppRoute.homeScreen);
            },
            title: AppStrings.backToHome.tr,
          ),
        ],
      ),
    );
  }
}
