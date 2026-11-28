import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../controller/owner_complete_profile_controller.dart';
import '../../../../controller/user_controller/category_controller.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final CategoryController controller = Get.find<CategoryController>();
  final SavedController savedController = Get.find<SavedController>();
  final ScrollController _scrollController = ScrollController();

  // attach scroll listener to trigger pagination when reaching bottom of view
  @override
  void initState() {
    super.initState();
    // Trigger fresh category fetch whenever screen mounts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getCategoryByShop();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        if (controller.isLoading.isFalse && controller.hasMoreData.isTrue) {
          controller.loadMore();
        }
      }
    });
  }

  // dispose scroll controller and delete category controller to prevent memory hold
  @override
  void dispose() {
    _scrollController.dispose();
    if (Get.isRegistered<CategoryController>()) {
      Get.delete<CategoryController>();
    }
    super.dispose();
  }

  final OwnerCompleteProfileController ownerCompleteProfileController =
      Get.find<OwnerCompleteProfileController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,

        ///============================Category screen=================
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          backgroundColor: AppColors.white,
          centerTitle: true,
          title: Obx(
            () => CustomText(
              text: controller.selectedTab.value,
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
          ),
          actions: [
            PopupMenuButton<String>(
              color: AppColors.white,
              icon: Assets.icons.filter.svg(), // Your SVG icon for filter
              onSelected: (String value) {
                if (value == "All") {
                  controller.selectedTab.value = "All";
                  controller.selectedCategoryId.value = "";
                  controller.getCategoryByShop();
                } else {
                  controller.selectedTab.value = value;
                  controller.selectedCategoryId.value =
                      ownerCompleteProfileController.myShopCategoryList
                              .firstWhereOrNull(
                                  (item) => item.categoryName == value)
                              ?.id ??
                          "";
                  controller.getCategoryByShop();
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem(
                  value: 'All',
                  child: Text('All'),
                ),
                ...ownerCompleteProfileController.myShopCategoryList
                    .map((tab) => PopupMenuItem(
                          value: tab.categoryName ?? "",
                          child: Text(tab.categoryName ?? ""),
                        ))
              ],
            ),
            const SizedBox(
              width: 10,
            )
          ],
        ),
        body: Obx(() {
          switch (controller.rxRequestStatus.value) {
            case Status.loading:
              return const CustomLoader();

            case Status.internetError:
              return NoInternetScreen(onTap: () {
                controller.onInit();
              });

            case Status.error:
              return GeneralErrorScreen(
                onTap: () {
                  controller.onInit();
                },
              );

            case Status.completed:
              if (controller.shopList.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(24.r),
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.storefront_outlined,
                            size: 64.r,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        SizedBox(height: 24.h),
                        CustomText(
                          text: "No salons found in this category".tr,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                        ),
                        SizedBox(height: 8.h),
                        CustomText(
                          text:
                              "We are expanding quickly! Please check back later or try exploring another category."
                                  .tr,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.bodyGrayMedium,
                        ),
                        SizedBox(height: 24.h),
                        ElevatedButton(
                          onPressed: () {
                            controller.selectedTab.value = "All";
                            controller.selectedCategoryId.value = "";
                            controller.shopList.clear();
                            controller.getCategoryByShop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                horizontal: 24.w, vertical: 12.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            "Explore All Salons".tr,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: CustomTextField(
                      hintText: "Search salons...".tr,
                      isRadius: true,
                      fillColor: Colors.grey[50]!,
                      fieldBorderColor: Colors.grey[200]!,
                      prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                      onChanged: (value) {
                        controller.searchQuery.value = value;
                      },
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      if (controller.filteredShopList.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 64.r,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              CustomText(
                                text: "No matches found".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[500]!,
                              ),
                            ],
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        controller: _scrollController,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 16),
                              StaggeredGrid.count(
                                crossAxisCount: (Get.width > 600 ? 2 : 1),
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                children: List.generate(
                                  controller.filteredShopList.length,
                                  (index) {
                                    final item =
                                        controller.filteredShopList[index];
                                    return GestureDetector(
                                      onTap: () {
                                        if (item.id != null) {
                                          Get.toNamed(AppRoute.userShopBooking,
                                              arguments: item.id.toString());
                                        }
                                      },
                                      child: Container(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: AppColors.bodyGrayLight),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Stack(
                                              children: [
                                                CustomNetworkImage(
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                    bottomLeft:
                                                        Radius.circular(8),
                                                    bottomRight:
                                                        Radius.circular(8),
                                                  ),
                                                  imageUrl: (item.shopImages !=
                                                              null &&
                                                          item.shopImages!
                                                              .isNotEmpty)
                                                      ? "${ApiUrl.networkUrl}${item.shopImages?.first ?? ""}"
                                                      : "",
                                                  height: 145.h,
                                                  width: MediaQuery.of(context)
                                                      .size
                                                      .width,
                                                ),
                                                if (item.discountPercentage !=
                                                        null &&
                                                    item.discountPercentage! >
                                                        0)
                                                  Positioned(
                                                    top: 10,
                                                    right: 10,
                                                    child: Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 8.w,
                                                              vertical: 4.h),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFF2E7D32),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6.r),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .local_offer_outlined,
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
                                                            color:
                                                                AppColors.white,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize: 9,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  CustomText(
                                                    text: item.shopName ?? "",
                                                    color: AppColors.black,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 14,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "${item.totalRating} * (${item.totalRatingCount})",
                                                    color: AppColors.black,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                  ),

                                                  // address and favorite icon
                                                  Row(
                                                    children: [
                                                      // icon
                                                      Assets.icons.location
                                                          .svg(),

                                                      Gap(5.w),

                                                      // address
                                                      Expanded(
                                                        child: CustomText(
                                                          textAlign:
                                                              TextAlign.start,
                                                          text: item.address ??
                                                              "",
                                                          color: AppColors
                                                              .bodyGrayMedium,
                                                          fontSize: 12,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),

                                                      const Spacer(),

                                                      // favorite button
                                                      InkWell(
                                                        onTap: () async {
                                                          final shopId =
                                                              item.id;
                                                          final shopIndex =
                                                              controller
                                                                  .shopList
                                                                  .indexWhere(
                                                                      (s) =>
                                                                          s.id ==
                                                                          shopId);
                                                          if (shopIndex != -1) {
                                                            controller
                                                                .toggleFav(
                                                                    shopIndex);
                                                          }
                                                        },
                                                        child: item.isBookmark!
                                                            ? const Icon(
                                                                Icons.favorite,
                                                                color:
                                                                    Colors.red,
                                                              )
                                                            : const Icon(
                                                                Icons.favorite,
                                                                color:
                                                                    Colors.grey,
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
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(
                                height: 30,
                              ),
                              if (controller.isLoading.isTrue)
                                const Center(
                                    child: CircularProgressIndicator()),
                              const SizedBox(
                                height: 30,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
          }
        }));
  }
}
