import 'package:carenes/app/data/models/privacy_model.dart';
import 'package:carenes/app/data/models/terms_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class InfoController extends GetxController {
  final rxPrivacyStatus = Status.loading.obs;
  final rxTermsStatus = Status.loading.obs;
  final rxImprintStatus = Status.loading.obs;

  Rx<PrivacyData> imprintData = PrivacyData().obs;

  Future<void> getImprint() async {
    rxImprintStatus.value = Status.loading;
    final Response response = await ApiClient.getData(ApiUrl.imprint);

    if (response.statusCode == 200) {
      try {
        final dynamic rawData =
            (response.body is Map) ? response.body['data'] : null;
        imprintData.value = rawData is Map
            ? PrivacyData.fromJson(Map<String, dynamic>.from(rawData))
            : PrivacyData(); // null until the admin saves an imprint
      } catch (e) {
        if (kDebugMode) debugPrint("Error parsing imprint data: $e");
        imprintData.value = PrivacyData();
      }
      rxImprintStatus.value = Status.completed;
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        rxImprintStatus.value = Status.internetError;
      } else {
        rxImprintStatus.value = Status.error;
      }
      ApiChecker.checkApi(response);
    }
  }

  Rx<TermsData> termsData = TermsData().obs;

  Future<void> getTerms() async {
    rxTermsStatus.value = Status.loading;
    refresh();
    final Response response = await ApiClient.getData(ApiUrl.termsCondition);

    if (response.statusCode == 200) {
      try {
        final dynamic rawData =
            (response.body is Map) ? response.body['data'] : null;

        // data may be null, a map or a list
        if (rawData is Map) {
          termsData.value =
              TermsData.fromJson(Map<String, dynamic>.from(rawData));
        } else if (rawData is List &&
            rawData.isNotEmpty &&
            rawData.first is Map) {
          termsData.value = TermsData.fromJson(
              Map<String, dynamic>.from(rawData.first as Map));
        } else {
          termsData.value = TermsData();
        }
        rxTermsStatus.value = Status.completed;
      } catch (e) {
        if (kDebugMode) debugPrint("Error parsing terms data: $e");
        termsData.value = TermsData();
        rxTermsStatus.value = Status.completed;
      }
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        rxTermsStatus.value = Status.internetError;
      } else {
        rxTermsStatus.value = Status.error;
      }
      ApiChecker.checkApi(response);
    }
  }

  Rx<PrivacyData> privacyData = PrivacyData().obs;

  Future<void> getPrivacy() async {
    rxPrivacyStatus.value = Status.loading;
    refresh();
    final Response response = await ApiClient.getData(ApiUrl.privacyPolicy);

    if (response.statusCode == 200) {
      try {
        final dynamic rawData =
            (response.body is Map) ? response.body['data'] : null;

        // data may be null or not a map
        if (rawData is Map) {
          privacyData.value =
              PrivacyData.fromJson(Map<String, dynamic>.from(rawData));
        } else if (rawData is List &&
            rawData.isNotEmpty &&
            rawData.first is Map) {
          privacyData.value = PrivacyData.fromJson(
              Map<String, dynamic>.from(rawData.first as Map));
        } else {
          privacyData.value = PrivacyData();
        }
        rxPrivacyStatus.value = Status.completed;
      } catch (e) {
        if (kDebugMode) debugPrint("Error parsing privacy data: $e");
        privacyData.value = PrivacyData();
        rxPrivacyStatus.value = Status.completed;
      }
    } else {
      if (response.statusText == ApiClient.noInternetMessage) {
        rxPrivacyStatus.value = Status.internetError;
      } else {
        rxPrivacyStatus.value = Status.error;
      }
      ApiChecker.checkApi(response);
    }
  }

  void printLongString(String text) {
    const int chunkSize = 800;
    for (var i = 0; i < text.length; i += chunkSize) {
      int endIndex =
          (i + chunkSize < text.length) ? i + chunkSize : text.length;
      if (kDebugMode) debugPrint(text.substring(i, endIndex));
    }
  }
}
