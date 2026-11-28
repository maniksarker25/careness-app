import 'dart:convert';

import 'package:get/get.dart';

import '../../../data/services/api_client.dart';
import '../../../data/services/app_url.dart';
import '../../widgets/toast_message/toast_message.dart';

import 'package:carenes/app/utils/app_constants.dart';

class GenarlController extends GetxController {
// Reactive variable for role
  var selectedRole = UserRole.customer.obs;

  // Method to update role
  void updateRole(UserRole role) {
    selectedRole.value = role;
  }

  Future<void> bookMarkToggle(String shopId) async {
    try {
      var response = await ApiClient.postData(
          "${ApiUrl.shopBookmark}$shopId", jsonEncode({}));
      if (response.statusCode == 200) {
        final jsonResponse = response.body;
        if (jsonResponse['success']) {
          toastMessage(message: jsonResponse['message']);
        } else {
          toastMessage(message: jsonResponse['message']);
        }
      }
    } catch (e) {
      toastMessage(message: "Server Error".tr);
    }
  }
}
