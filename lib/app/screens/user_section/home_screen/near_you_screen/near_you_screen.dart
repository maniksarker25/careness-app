import 'package:carenes/app/global/helper/rating_text.dart';
import 'package:carenes/app/controller/user_controller/home_controller.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/nearby_shop_model.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/controllers/genarel_controller/genarel_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../controller/owner_complete_profile_controller.dart';

class NearYouScreen extends StatefulWidget {
  const NearYouScreen({super.key});

  @override
  State<NearYouScreen> createState() => _NearYouScreenState();
}

class _NearYouScreenState extends State<NearYouScreen> {
  final GenarlController controller = Get.find<GenarlController>();
  final HomeController homeController = Get.find<HomeController>();
  final SavedController savedController = Get.find<SavedController>();
  final OwnerCompleteProfileController ownerCompleteProfileController =
      Get.isRegistered<OwnerCompleteProfileController>()
          ? Get.find<OwnerCompleteProfileController>()
          : Get.put(OwnerCompleteProfileController());

  late final bool topRated;
  bool _isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    topRated = Get.arguments == 'topRated' ||
        (Get.arguments is Map && Get.arguments['topRated'] == true);

    // Defer observable updates: avoids markNeedsBuild() during the first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _isInitialLoading = false;
        });
      }

      // Reset the category filter from previous visits
      final bool wasUnfiltered = homeController.selectedTab.value == "All";
      homeController.selectedTab.value = "All";

      if (ownerCompleteProfileController.myShopCategoryList.isEmpty) {
        ownerCompleteProfileController.getMyShopCategory();
      }

      // unfiltered home data can stay on screen while it refreshes
      if (topRated) {
        homeController.getTopRateShop(silent: wasUnfiltered);
      } else {
        homeController.getNearByShop(silent: wasUnfiltered);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        appBarContent:
            topRated ? AppStrings.topRated.tr : AppStrings.nearYou.tr,
        iconData: Icons.arrow_back,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (topRated) {
            await homeController.getTopRateShop();
          } else {
            await homeController.getNearByShop();
          }
        },
        // next page when the user nears the end of the list
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.axis == Axis.vertical &&
                n.metrics.pixels >= n.metrics.maxScrollExtent - 400) {
              homeController.loadMoreShops(topRated);
            }
            return false;
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Obx(
                    () => Column(
                      children: [
                        if (ownerCompleteProfileController
                            .myShopCategoryList.isNotEmpty)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    homeController.selectedTab.value = "All";
                                    homeController.nearbyShopList.clear();
                                    homeController.topRateShopList.clear();
                                    if (topRated) {
                                      homeController.getTopRateShop();
                                    } else {
                                      homeController.getNearByShop();
                                    }
                                  },
                                  child: Container(
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 10),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 16),
                                    decoration: BoxDecoration(
                                      color: homeController.selectedTab.value ==
                                              "All"
                                          ? Colors.teal
                                          : Colors.grey[200],
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: Text(
                                      "All",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color:
                                            homeController.selectedTab.value ==
                                                    "All"
                                                ? Colors.white
                                                : Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: ownerCompleteProfileController
                                      .myShopCategoryList
                                      .map((tab) {
                                    bool isSelected =
                                        homeController.selectedTab.value ==
                                            tab.categoryName;
                                    return GestureDetector(
                                      onTap: () {
                                        homeController.selectedTab.value =
                                            tab.categoryName!;
                                        homeController
                                            .selectedCategoryId.value = tab.id!;
                                        homeController
                                            .findCategoryOfShop(topRated);
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 4, vertical: 10),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8, horizontal: 16),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.teal
                                              : Colors.grey[200],
                                          borderRadius:
                                              BorderRadius.circular(25),
                                        ),
                                        child: Text(
                                          tab.categoryName ?? "",
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  Obx(() {
                    final requestStatus = topRated
                        ? homeController.rxRequestStatusForTop.value
                        : homeController.rxRequestStatus.value;

                    if (_isInitialLoading ||
                        homeController.isLoading.isTrue ||
                        requestStatus == Status.loading) {
                      return Padding(
                        padding: EdgeInsets.only(top: Get.height * 0.25),
                        child: const Center(child: CustomLoader()),
                      );
                    }

                    if (requestStatus == Status.error) {
                      return SizedBox(
                        height: Get.height * 0.6,
                        child: GeneralErrorScreen(
                          onTap: () {
                            if (topRated) {
                              homeController.getTopRateShop();
                            } else {
                              homeController.getNearByShop();
                            }
                          },
                        ),
                      );
                    }

                    if (requestStatus == Status.internetError) {
                      return SizedBox(
                        height: Get.height * 0.6,
                        child: NoInternetScreen(
                          onTap: () {
                            if (topRated) {
                              homeController.getTopRateShop();
                            } else {
                              homeController.getNearByShop();
                            }
                          },
                        ),
                      );
                    }

                    final rawShopList = topRated
                        ? homeController.topRateShopList
                        : homeController.nearbyShopList;

                    // De-duplicate shops by id
                    final Set<String> seenShopIds = <String>{};
                    final List<NearbyShopUpdate> shopList =
                        rawShopList.where((item) {
                      final String sId = item.id?.toString() ?? "";
                      if (sId.isEmpty) return true;
                      return seenShopIds.add(sId);
                    }).toList();

                    if (shopList.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.only(top: Get.height * 0.2),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.storefront_outlined,
                                size: 64,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              CustomText(
                                text: "No shops found".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[500]!,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      primary: false,
                      padding: const EdgeInsets.only(bottom: 30),
                      itemCount: shopList.length,
                      itemBuilder: (context, index) {
                        final item = shopList[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () {
                              if (item.id != null) {
                                Get.toNamed(AppRoute.userShopBooking,
                                    arguments: item.id.toString());
                              }
                            },
                            child: Container(
                              width: MediaQuery.of(context).size.width,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                                border: Border.all(
                                    color: Colors.grey[150] ??
                                        const Color(0xFFF1F1F1)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      CustomNetworkImage(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(16),
                                          topRight: Radius.circular(16),
                                        ),
                                        imageUrl: (item.shopImages != null &&
                                                item.shopImages!.isNotEmpty)
                                            ? "${ApiUrl.networkUrl}${item.shopImages!.first}"
                                            : AppConstants.emptyImage,
                                        height: 160.h,
                                        width:
                                            MediaQuery.of(context).size.width,
                                      ),
                                      if (item.discountPercentage != null &&
                                          item.discountPercentage! > 0)
                                        Positioned(
                                          top: 10,
                                          right: 10,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 8.w, vertical: 4.h),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF2E7D32),
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.local_offer_outlined,
                                                  color: Colors.white,
                                                  size: 12.r,
                                                ),
                                                SizedBox(width: 4.w),
                                                CustomText(
                                                  text: Get.locale
                                                              ?.languageCode ==
                                                          'de'
                                                      ? "Bis zu ${item.discountPercentage}% Rabatt"
                                                      : "Save up to ${item.discountPercentage}%",
                                                  color: AppColors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 9,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.shopName ?? "",
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.black,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: Colors.amber,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  RatingText.format(
                                                      item.totalRating,
                                                      item.totalRatingCount),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.grey[700],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.location_on_outlined,
                                              size: 16,
                                              color: Colors.grey[500],
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                item.address ?? "",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            GestureDetector(
                                              onTap: () async {
                                                homeController.toggleBookmark(
                                                  index: index,
                                                  isFromNearYou: !topRated,
                                                );
                                              },
                                              child: Icon(
                                                (item.isBookmark ?? false)
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color:
                                                    (item.isBookmark ?? false)
                                                        ? Colors.red
                                                        : Colors.grey[400],
                                                size: 22,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                  Obx(() => homeController.isLoadingMoreShops.value
                      ? const Padding(
                          padding: EdgeInsets.only(bottom: 24),
                          child: CustomLoader(),
                        )
                      : const SizedBox.shrink()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
