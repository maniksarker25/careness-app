import 'package:carenes/app/controller/owner_controller/review_controller.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/data/models/shop_transaction_model.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// transaction history screen displaying online payment logs and settlement records
class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final ReviewController reviewController = Get.find<ReviewController>();

  @override
  void initState() {
    super.initState();
    reviewController.addTransactionScrollListener();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.transactionLog.tr,
        iconData: Icons.arrow_back,
      ),
      // pull-to-refresh queries latest online transaction logs and payouts
      body: RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: () async {
          await reviewController.getShopTransaction();
        },
        child: Obx(() {
          switch (reviewController.rxRequestStatus.value) {
            case Status.loading:
              return const CustomLoader();

            case Status.internetError:
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 500,
                  child: NoInternetScreen(
                    onTap: () {
                      reviewController.getShopTransaction();
                    },
                  ),
                ),
              );

            case Status.error:
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: 500,
                  child: GeneralErrorScreen(
                    onTap: () {
                      reviewController.getShopTransaction();
                    },
                  ),
                ),
              );

            case Status.completed:
              final result = reviewController.transactionData.value.result;
              if (result == null || result.isEmpty) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 56,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            CustomText(
                              text: AppStrings.noDataFound.tr,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                            const SizedBox(height: 8),
                            CustomText(
                              text:
                                  "Das Transaktionsprotokoll erfasst nur Online-Zahlungen. Vor Ort im Salon bezahlte Termine finden Sie unter Verkäufe."
                                      .tr,
                              fontSize: 14,
                              maxLines: 4,
                              textAlign: TextAlign.center,
                              color: AppColors.bodyGrayMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                controller: reviewController.transactionScrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: result.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == result.length) {
                    return Obx(() => reviewController
                            .isTransactionMoreLoading.value
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CustomLoader(),
                          )
                        : const SizedBox.shrink());
                  }
                  return _TransactionTile(item: result[index]);
                },
              );
          }
        }),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item});

  final Result item;

  String get _typeKey {
    final key = item.typeKey;
    if (key != null && key.isNotEmpty) return key;
    // Older backend: only the raw type is available.
    return item.type == 'Booking' ? 'BOOKING_PAYMENT' : 'OTHER';
  }

  String get _title {
    switch (_typeKey) {
      case 'BOOKING_PAYMENT':
        return _isPayOnShop
            ? "Booking (paid at salon)".tr
            : "Booking payment (online)".tr;
      case 'ADMIN_FEE_PAYMENT':
        return "Platform fee paid".tr;
      case 'PAYOUT':
        return "Payout".tr;
      case 'REFUND':
        return "Refund".tr;
      default:
        return "Transaction".tr;
    }
  }

  // Direction from the shop's point of view; without it only booking
  // payments and payouts are treated as income.
  bool get _isIncome {
    final d = item.direction;
    if (d != null) return d == 'in';
    return _typeKey == 'BOOKING_PAYMENT' || _typeKey == 'PAYOUT';
  }

  bool get _isPayOnShop =>
      item.paymentMethod == 'pay-on-shop' || item.paymentMethod == 'pay_on_shop';

  String? get _method {
    switch (item.paymentMethod) {
      case 'online':
      case 'stripe':
        return "Online".tr;
      case 'card':
        return "Card".tr;
      case 'pay-on-shop':
      case 'pay_on_shop':
        return "Pay at salon".tr;
      default:
        return null;
    }
  }

  String? get _payoutLabel {
    switch (item.payoutStatus) {
      case 'pending':
        return "Pending".tr;
      case 'paid':
        return "Paid out".tr;
      case 'failed':
        return "Failed".tr;
      default:
        return null;
    }
  }

  Color _payoutColor() {
    switch (item.payoutStatus) {
      case 'paid':
        return Colors.green;
      case 'failed':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount = (item.amount ?? 0).abs();
    final color = _isIncome ? Colors.green : Colors.red;
    final details = <String>[
      if ((item.customerName ?? '').isNotEmpty) item.customerName!,
      if (_method != null) _method!,
      if (item.platformFee != null && item.platformFee! > 0)
        "${"Platform fee".tr}: ${DateConverter.formatPrice(item.platformFee!)}",
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: _title,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.start,
                  maxLines: 2,
                ),
                for (final line in details)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: CustomText(
                      text: line,
                      fontSize: 12,
                      color: AppColors.bodyGrayMedium,
                      textAlign: TextAlign.start,
                      maxLines: 2,
                    ),
                  ),
                if (_payoutLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: CustomText(
                      text: _payoutLabel!,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _payoutColor(),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: CustomText(
                    text: DateConverter.formatDate(item.createdAt),
                    fontSize: 12,
                    color: AppColors.bodyGrayMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomText(
            text:
                "${_isIncome ? '+' : '−'} ${DateConverter.formatPrice(amount)}",
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ],
      ),
    );
  }
}
