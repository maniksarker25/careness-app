import 'package:carenes/app/data/services/api_error_message.dart';
import 'dart:convert';

import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/pay_on_shop/payment_screen/owner_web_view_screen.dart';
import 'package:get/get.dart';

class UserPaymentController extends GetxController {
  ///================================StripeConnect===============================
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
}
