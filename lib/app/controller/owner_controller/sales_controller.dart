import 'package:carenes/app/data/models/sales_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';

class SalesController extends GetxController {
  static List<String> dropdownOptions = [
    "today",
    "this-week",
    "this-month",
    "last-month",
    "this-year",
    "last-year",
  ];

  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  /// Observable sales data
  final Rx<SalesDataMap> salesDataMap = SalesDataMap().obs;

  /// Active filters (period and staff can be combined).
  final RxnString selectedPeriod = RxnString();
  final RxnString selectedStaffId = RxnString();

  /// Fetch overall sales data (clears all filters).
  Future<void> getSales() async {
    selectedPeriod.value = null;
    selectedStaffId.value = null;
    await _load();
  }

  /// Fetch sales data for a specific staff (keeps the active period).
  Future<void> getStaffSales({required String staffId}) async {
    selectedStaffId.value = staffId;
    await _load();
  }

  /// Fetch sales data for a specific period (keeps the active staff filter).
  Future<void> getSalesTimeRange({required String timRange}) async {
    selectedPeriod.value = timRange;
    await _load();
  }

  /// Remove only the staff filter.
  Future<void> clearStaff() async {
    selectedStaffId.value = null;
    await _load();
  }

  /// Remove only the period filter.
  Future<void> clearPeriod() async {
    selectedPeriod.value = null;
    await _load();
  }

  /// Re-fetch with the currently active filters.
  Future<void> reload() => _load();

  Future<void> _load() async {
    setRxRequestStatus(Status.loading);
    try {
      var response = await ApiClient.getData(ApiUrl.getSalesFiltered(
        timeRange: selectedPeriod.value,
        staffId: selectedStaffId.value,
      ));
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
