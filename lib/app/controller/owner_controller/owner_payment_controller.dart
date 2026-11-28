import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';

import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/pay_on_shop/payment_screen/owner_web_view_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/pay_on_shop/paypal_admin_web.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_home_screen/owner_stripe_connect.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class OwnerPaymentController extends GetxController {
  ///================================StripeOwner===============================
  RxBool isStripConnect = false.obs;

  adminPayStripe() async {
    isStripConnect.value = true;
    refresh();

    Map<String, dynamic> body = {"paymentMethod": "stripe"};
    var response = await ApiClient.postData(
      ApiUrl.ownerPayment,
      jsonEncode(body),
    );

    if (response.statusCode == 200) {
      String generatedLink =
          response.body["data"]['url']; // Get the link from response
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
      Get.to(() => OwnerWebViewScreen(url: generatedLink));
    } else {
      ApiChecker.checkApi(response);
    }

    isStripConnect.value = false;
    refresh();
  }

  ///================================StripeConnectOwner===============================
  RxBool isStripe = false.obs;

  ownerStripeConnect() async {
    isStripe.value = true;
    refresh();

    Map<String, dynamic> body = {};
    var response = await ApiClient.postData(
      ApiUrl.stripeConnectAccount,
      jsonEncode(body),
    );

    if (response.statusCode == 201) {
      String generatedLink =
          response.body["data"]; // Get the link from response
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
      Get.to(() => OwnerStripeConnect(url: generatedLink));
    } else {
      ApiChecker.checkApi(response);
    }

    isStripe.value = false;
    refresh();
  }

  ///================================PaypalEmailAdd===============================

  final paypalEmailController = TextEditingController();
  RxBool isPaypalAd = false.obs;

  ownerPaypalConnect() async {
    isPaypalAd.value = true;
    refresh();

    Map<String, String> body = {"paypalEmail": paypalEmailController.text};
    var response = await ApiClient.postData(
      ApiUrl.addPaypal,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
      Get.back();
    } else {
      ApiChecker.checkApi(response);
    }

    isPaypalAd.value = false;
    refresh();
  }

  ///================================PaypalEmailAdd===============================

  RxBool isPaypalConnect = false.obs;

  adminPayPaypal() async {
    isPaypalConnect.value = true;
    refresh();

    Map<String, dynamic> body = {"paymentMethod": "paypal"};
    var response = await ApiClient.postData(
      ApiUrl.ownerPayment,
      jsonEncode(body),
    );

    if (response.statusCode == 200) {
      String generatedLink =
          response.body["data"]['url']; // Get the link from response
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
      Get.to(() => PaypalAdminWeb(url: generatedLink));
    } else {
      ApiChecker.checkApi(response);
    }

    isPaypalConnect.value = false;
    refresh();
  }

  ///================================PaypalOrderId===============================

  RxBool isPaypalId = false.obs;

  paypalOrder({required String orderId}) async {
    isPaypalId.value = true;
    refresh();

    Map<String, String> body = {"orderId": orderId};
    var response = await ApiClient.postData(
      ApiUrl.feeWithAdmin,
      jsonEncode(body),
    );
    if (response.statusCode == 200) {
      toastMessage(
        message: ApiErrorMessage.from(response),
      );
      Get.back();
    } else {
      ApiChecker.checkApi(response);
    }

    isPaypalId.value = false;
    refresh();
  }
}
