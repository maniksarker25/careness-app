import 'package:carenes/app/data/models/sales_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';

class SalesController extends GetxController {
  static List<String> dropdownOptions = ["today", "last-month", "last-year"];

  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  /// Observable sales data
  final Rx<SalesDataMap> salesDataMap = SalesDataMap().obs;
  final Rx<SalesDataMap> salesStaffData = SalesDataMap().obs;
  final Rx<SalesDataMap> salesTimeRange = SalesDataMap().obs;

  /// Fetch overall sales data
  Future<void> getSales() async {
    setRxRequestStatus(Status.loading);
    try {
      var response = await ApiClient.getData(ApiUrl.getSales);
      if (response.statusCode == 200) {
        salesDataMap.value = SalesDataMap.fromJson(response.body["data"]);
        setRxRequestStatus(Status.completed);
      } else {
        handleApiError(response);
      }
    } catch (e) {
      setRxRequestStatus(Status.error);
    }
  }

  /// Fetch sales data for a specific staff
  Future<void> getStaffSales({required String staffId}) async {
    setRxRequestStatus(Status.loading);
    try {
      var response = await ApiClient.getData(ApiUrl.getSalesStaff(staffId));
      if (response.statusCode == 200) {
        salesStaffData.value = SalesDataMap.fromJson(response.body["data"]);
        setRxRequestStatus(Status.completed);
      } else {
        handleApiError(response);
      }
    } catch (e) {
      setRxRequestStatus(Status.error);
    }
  }

  /// Fetch sales data for a specific time range
  Future<void> getSalesTimeRange({required String timRange}) async {
    setRxRequestStatus(Status.loading);
    try {
      var response = await ApiClient.getData(ApiUrl.getSalesTime(timRange));
      if (response.statusCode == 200) {
        salesTimeRange.value = SalesDataMap.fromJson(response.body["data"]);
        setRxRequestStatus(Status.completed);
      } else {
        handleApiError(response);
      }
    } catch (e) {
      setRxRequestStatus(Status.error);
    }
  }

  /// Handle API error response
  void handleApiError(var response) {
    if (response.statusText == ApiClient.noInternetMessage) {
      setRxRequestStatus(Status.internetError);
    } else {
      setRxRequestStatus(Status.error);
    }
    ApiChecker.checkApi(response);
  }
}
