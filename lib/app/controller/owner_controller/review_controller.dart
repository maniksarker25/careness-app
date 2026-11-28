import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/data/models/pay_on_shop_model.dart';
import 'package:carenes/app/data/models/review_model.dart';
import 'package:carenes/app/data/models/shop_transaction_model.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:get/get.dart';

class ReviewController extends GetxController {
  final rxRequestStatus = Status.loading.obs;

  void setRxRequestStatus(Status value) => rxRequestStatus.value = value;

  ///=============================Review =======================

  Rx<ReviewData> reviewList = ReviewData().obs;
  getReview() async {
    setRxRequestStatus(Status.loading);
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡GetPayOnShop💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  Rx<PayOnShopData> payOnShopData = PayOnShopData().obs;
  getPayOnShop() async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.payOnShop);

    if (response.statusCode == 200) {
      payOnShopData.value = PayOnShopData.fromJson(response.body["data"]);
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

  ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡getTransactionModel💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
  Rx<TransactionData> transactionData = TransactionData().obs;
  getShopTransaction() async {
    setRxRequestStatus(Status.loading);
    refresh();
    var response = await ApiClient.getData(ApiUrl.getShopTransaction);

    if (response.statusCode == 200) {
      transactionData.value = TransactionData.fromJson(response.body["data"]);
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

  @override
  void onInit() {
    getReview();
    getPayOnShop();
    getShopTransaction();
    super.onInit();
  }
}
