import 'package:carenes/app/data/models/sales_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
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

  final Rx<SalesDataMap> salesDataMap = SalesDataMap().obs;

  /// Active filters (period and staff can be combined).
  final RxnString selectedPeriod = RxnString();
  final RxnString selectedStaffId = RxnString();
  final RxString selectedStaffName = "".obs;

  int _requestSeq = 0;
  String? _account;
  String? _loadedKey; // filters of the data on screen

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
    final seq = ++_requestSeq;
    final account =
        await SharePrefsHelper.getString(AppConstants.bearerToken);
    if (seq != _requestSeq) return;
    if (account != _account) {
      // Another login: drop the previous account's filters and data
      if (_account != null) {
        selectedPeriod.value = null;
        selectedStaffId.value = null;
      }
      _account = account;
      _loadedKey = null;
    }

    final key = "${selectedPeriod.value}|${selectedStaffId.value}";
    final silent =
        _loadedKey == key && rxRequestStatus.value == Status.completed;
    if (!silent) setRxRequestStatus(Status.loading);
    try {
      var response = await ApiClient.getData(ApiUrl.getSalesFiltered(
        timeRange: selectedPeriod.value,
        staffId: selectedStaffId.value,
      ));
      if (seq != _requestSeq) return;
      if (response.statusCode == 200) {
        salesDataMap.value = SalesDataMap.fromJson(response.body["data"]);
        _loadedKey = key;
        setRxRequestStatus(Status.completed);
      } else if (silent) {
        ApiChecker.checkApi(response); // keep the data on screen
      } else {
        handleApiError(response);
      }
    } catch (e) {
      if (seq == _requestSeq && !silent) setRxRequestStatus(Status.error);
    }
  }

  void handleApiError(var response) {
    if (response.statusText == ApiClient.noInternetMessage) {
      setRxRequestStatus(Status.internetError);
    } else {
      setRxRequestStatus(Status.error);
    }
    ApiChecker.checkApi(response);
  }
}
