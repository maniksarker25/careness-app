import 'dart:async';

import 'package:carenes/app/controller/user_controller/home_controller.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/service_card/service_card.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:get/get.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final HomeController homeController = Get.find<HomeController>();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeController.searchController.text.isNotEmpty) {
        homeController.searchShop(
            shopName: homeController.searchController.text);
      } else if (homeController.searchedShopList.isEmpty) {
        if (homeController.topRateShopList.isNotEmpty) {
          homeController.searchedShopList
              .addAll(homeController.topRateShopList);
        } else if (homeController.nearbyShopList.isNotEmpty) {
          homeController.searchedShopList.addAll(homeController.nearbyShopList);
        }
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      homeController.searchShop(shopName: query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
        appBar: CustomAppBar(
          appBarContent: AppStrings.search.tr,
          iconData: Icons.arrow_back,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Column(
            children: [
              /// Search Input Field
              CustomTextField(
                isHeight48: true,
                isColor: false,
                textEditingController: homeController.searchController,
                inputTextStyle: const TextStyle(color: AppColors.gray10),
                onChanged: _onSearchChanged,
                onFieldSubmitted: (value) {
                  homeController.searchShop(shopName: value);
                },
                hintText: AppStrings.searchSalon.tr,
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.bodyGrayHigh,
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: homeController.searchController,
                  builder: (context, value, __) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                      onPressed: () {
                        homeController.searchController.clear();
                        homeController.searchShop(shopName: "");
                      },
                    );
                  },
                ),
                isRadius: true,
                textInputAction: TextInputAction.search,
              ),

              SizedBox(height: 12.h),

              /// Results or Empty State
              Expanded(
                child: Obx(() {
                  if (homeController.searchStatus.value == Status.loading) {
                    return const Center(child: CustomLoader());
                  }

                  if (homeController.searchStatus.value == Status.internetError) {
                    return NoInternetScreen(onTap: () {
                      homeController.searchShop(
                          shopName: homeController.searchController.text);
                    });
                  }

                  if (homeController.searchStatus.value == Status.error) {
                    return GeneralErrorScreen(onTap: () {
                      homeController.searchShop(
                          shopName: homeController.searchController.text);
                    });
                  }

                  if (homeController.searchedShopList.isEmpty) {
                    final query = homeController.searchController.text.trim();
                    return Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.all(24.w),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 64.r,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16.h),
                              CustomText(
                                text: query.isNotEmpty
                                    ? "${'No salons found for'.tr} \"$query\""
                                    : "Search for your favorite salon".tr,
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: AppColors.black,
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 8.h),
                              CustomText(
                                text: query.isNotEmpty
                                    ? "Try checking your spelling or search by city, treatment or brand."
                                        .tr
                                    : "Find hair, nail, spa, and beauty experts nearby."
                                        .tr,
                                fontSize: 13.sp,
                                color: Colors.grey[600]!,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: homeController.searchedShopList.length,
                    itemBuilder: (context, index) {
                      final data = homeController.searchedShopList[index];
                      final addressDisplay = (data.address != null &&
                              data.address!.trim().isNotEmpty)
                          ? data.address!
                          : (data.shopName ?? "Salon");

                      return GestureDetector(
                        onTap: () {
                          if (data.id != null) {
                            Get.toNamed(AppRoute.userShopBooking,
                                arguments: data.id.toString());
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: ServiceCard(
                            isSave: data.discountPercentage != null &&
                                data.discountPercentage! > 0,
                            isLove: false,
                            imageUrl:
                                '${ApiUrl.baseUrl}/${data.shopImages != null && data.shopImages!.isNotEmpty ? data.shopImages![0] : ''}',
                            title: data.shopName ?? "Unnamed Shop",
                            subtitle:
                                "${data.totalRating?.toString() ?? "0"} ★ (${data.totalRatingCount?.toString() ?? "0"})",
                            location: addressDisplay,
                            discount: data.discountPercentage != null &&
                                    data.discountPercentage! > 0
                                ? (Get.locale?.languageCode == 'de'
                                    ? "Bis zu ${data.discountPercentage}% Rabatt"
                                    : "Save up to ${data.discountPercentage}%")
                                : "",
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      );
  }
}
