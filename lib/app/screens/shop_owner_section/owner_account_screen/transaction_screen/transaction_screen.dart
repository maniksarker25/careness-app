import 'package:carenes/app/controller/owner_controller/review_controller.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_message_card/custom_message_card.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// transaction history screen displaying online payment logs and settlement records
class TransactionScreen extends StatelessWidget {
  TransactionScreen({super.key});

  final ReviewController reviewController = Get.find<ReviewController>();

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

              return ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount:
                    reviewController.transactionData.value.result?.length ?? 0,
                itemBuilder: (context, index) {
                  final data =
                      reviewController.transactionData.value.result?[index];
                  return CustomMessageCard(
                    isDate: true,
                    image: AppConstants.profileImage,
                    title: data?.type ?? "",
                    date: DateConverter.formatPrice(
                        data?.amount?.toDouble() ?? 0.0),
                    subtitle: DateConverter.formatDate(data?.createdAt),
                  );
                },
              );
          }
        }),
      ),
    );
  }
}
