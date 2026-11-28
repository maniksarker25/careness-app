import 'package:carenes/app/controller/owner_controller/review_controller.dart';
import 'package:carenes/app/data/models/review_model.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/review_item/review_item.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReviewScreen extends StatelessWidget {
  ReviewScreen({super.key});

  final ReviewController infoController = Get.find<ReviewController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.reviews.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: RefreshIndicator(
          onRefresh: () async {
            infoController.rxRequestStatus.value = Status.loading;
            await infoController.getReview();
          },
          child: Obx(() {
            switch (infoController.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader();

              case Status.internetError:
                return NoInternetScreen(onTap: () {
                  infoController.getReview();
                });

              case Status.error:
                return Center(
                  child: GestureDetector(
                    onTap: () {
                      infoController.getReview();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.redAccent,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          CustomText(
                            text:
                                "You have not proper access right now . Contact with admin"
                                    .tr,
                            maxLines: 5,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: AppColors.secondaryDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                );

              case Status.completed:
                final reviews = infoController.reviewList.value.result ?? [];
                if (reviews.isEmpty) {
                  return Center(
                    child: CustomText(
                      text: AppStrings.noReviewDataFound.tr,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                }

                final avgRating = _calculateAverageRating(reviews);
                final percentages = _getRatingPercentages(reviews);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Rating Summary Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey[200]!),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Left Side: Big Average Number & stars
                          Expanded(
                            flex: 4,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomText(
                                  text: avgRating.toStringAsFixed(1),
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondaryDark,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    return Icon(
                                      Icons.star,
                                      size: 16,
                                      color: index < avgRating.round()
                                          ? AppColors.reviewColor
                                          : Colors.grey[200],
                                    );
                                  }),
                                ),
                                const SizedBox(height: 6),
                                CustomText(
                                  text: Get.locale?.languageCode == 'de'
                                      ? (reviews.length == 1
                                          ? "1 Bewertung"
                                          : "${reviews.length} Bewertungen")
                                      : (reviews.length == 1
                                          ? "1 Review"
                                          : "${reviews.length} Reviews"),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.bodyGrayMedium,
                                ),
                              ],
                            ),
                          ),
                          // Vertical Divider
                          Container(
                            height: 80,
                            width: 1,
                            color: Colors.grey[200],
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          // Right Side: Progress Bars
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [5, 4, 3, 2, 1].map((star) {
                                final pct = percentages[star] ?? 0.0;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    children: [
                                      CustomText(
                                        text: "$star",
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.secondaryDark,
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.star,
                                        size: 12,
                                        color: AppColors.reviewColor,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: pct,
                                            backgroundColor: Colors.grey[100],
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(
                                              AppColors.reviewColor,
                                            ),
                                            minHeight: 6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      SizedBox(
                                        width: 30,
                                        child: CustomText(
                                          text:
                                              "${(pct * 100).toStringAsFixed(0)}%",
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.bodyGrayMedium,
                                          textAlign: TextAlign.end,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // List of Reviews Header Label
                    CustomText(
                      text: '${AppStrings.reviews.tr} (${reviews.length})',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.secondaryDark,
                      bottom: 12,
                    ),

                    // Scrollable list of user reviews
                    Expanded(
                      child: ListView.separated(
                        itemCount: reviews.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final review = reviews[index];
                          return ReviewItem(
                            comment: review.shopRatingDescription ?? "",
                            userName:
                                '${review.customer?.firstName ?? ""} ${review.customer?.lastName ?? ""}'
                                    .trim(),
                            location: review.customer?.city ?? "",
                            rating: review.shopRating.toString(),
                          );
                        },
                      ),
                    ),
                  ],
                );
            }
          }),
        ),
      ),
      );
  }

  double _calculateAverageRating(List<ReviewList> reviews) {
    if (reviews.isEmpty) return 0.0;
    double sum =
        reviews.fold(0.0, (sum, review) => sum + (review.shopRating ?? 0));
    return sum / reviews.length;
  }

  Map<int, double> _getRatingPercentages(List<ReviewList> reviews) {
    Map<int, int> counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    if (reviews.isEmpty) return {5: 0.0, 4: 0.0, 3: 0.0, 2: 0.0, 1: 0.0};
    for (var review in reviews) {
      int rating = review.shopRating ?? 0;
      if (rating >= 1 && rating <= 5) {
        counts[rating] = (counts[rating] ?? 0) + 1;
      }
    }
    return counts.map((key, value) => MapEntry(key, value / reviews.length));
  }
}
