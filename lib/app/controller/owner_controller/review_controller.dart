import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/data/models/review_model.dart';
import 'package:carenes/app/data/models/shop_transaction_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class ReviewController extends GetxController {
  final rxReviewStatus = Status.loading.obs;
  final rxTransactionStatus = Status.loading.obs;

  Rx<ReviewData> reviewList = ReviewData().obs;
  getReview() async {
    final silent = rxReviewStatus.value == Status.completed;
    if (!silent) rxReviewStatus.value = Status.loading;
    refresh();

    String myShopId = await SharePrefsHelper.getString(AppConstants.shopId);
    if (myShopId.isEmpty && Get.isRegistered<ProfileController>()) {
      myShopId = Get.find<ProfileController>().profileData.value.id ?? '';
    }

    final String url = myShopId.isNotEmpty
        ? "${ApiUrl.getReview}?shop=$myShopId"
        : ApiUrl.getReview;

    var response = await ApiClient.getData(url);

    if (response.statusCode == 200) {
      final data = ReviewData.fromJson(response.body["data"]);
      if (myShopId.isNotEmpty && data.result != null) {
        data.result = data.result!.where((r) => r.shop == myShopId).toList();
      }
      reviewList.value = data;
      rxReviewStatus.value = Status.completed;
      refresh();
    } else {
      if (silent) {
        // keep the data on screen
      } else if (response.statusText == ApiClient.noInternetMessage) {
        rxReviewStatus.value = Status.internetError;
      } else {
        rxReviewStatus.value = Status.error;
      }
      ApiChecker.checkApi(response);
    }
  }


  Rx<TransactionData> transactionData = TransactionData().obs;
  int transactionPage = 1;
  RxBool isTransactionMoreLoading = false.obs;
  final ScrollController transactionScrollController = ScrollController();

  bool _transactionListenerAdded = false;

  /// Loads the next transaction page when the list is scrolled near its end.
  void addTransactionScrollListener() {
    if (_transactionListenerAdded) return;
    _transactionListenerAdded = true;
    transactionScrollController.addListener(() {
      final position = transactionScrollController.position;
      if (position.pixels >= position.maxScrollExtent - 200) {
        final int totalPage = transactionData.value.meta?.totalPage ?? 1;
        if (transactionPage < totalPage && !isTransactionMoreLoading.value) {
          getShopTransaction(isLoadMore: true);
        }
      }
    });
  }

  int _transactionSeq = 0;
  bool _isRefreshingTransactions = false;

  getShopTransaction({bool isLoadMore = false}) async {
    final silent = rxTransactionStatus.value == Status.completed;
    if (isLoadMore) {
      if (_isRefreshingTransactions) return;
      isTransactionMoreLoading.value = true;
    } else {
      _transactionSeq++;
      _isRefreshingTransactions = true;
      isTransactionMoreLoading.value = false;
      if (!silent) rxTransactionStatus.value = Status.loading;
      refresh();
    }
    final int seq = _transactionSeq;
    final int requestedPage = isLoadMore ? transactionPage + 1 : 1;
    var response = await ApiClient.getData(ApiUrl.getShopTransaction,
        query: {"page": requestedPage});
    if (seq != _transactionSeq) return; // list was reloaded meanwhile
    if (!isLoadMore) _isRefreshingTransactions = false;

    if (response.statusCode == 200) {
      final newData = TransactionData.fromJson(response.body["data"]);
      if (isLoadMore) {
        transactionPage = requestedPage;
        transactionData.value.result?.addAll(newData.result ?? []);
        transactionData.value.meta = newData.meta;
        transactionData.refresh();
        isTransactionMoreLoading.value = false;
      } else {
        transactionPage = 1;
        transactionData.value = newData;
        rxTransactionStatus.value = Status.completed;
        refresh();
      }
    } else if (isLoadMore) {
      isTransactionMoreLoading.value = false;
    } else {
      if (silent) {
        // keep the data on screen
      } else if (response.statusText == ApiClient.noInternetMessage) {
        rxTransactionStatus.value = Status.internetError;
      } else {
        rxTransactionStatus.value = Status.error;
      }
      ApiChecker.checkApi(response);
    }
  }
}
