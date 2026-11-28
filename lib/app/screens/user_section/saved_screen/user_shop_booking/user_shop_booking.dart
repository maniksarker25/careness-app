import 'dart:developer';

import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/controller/user_controller/home_controller.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/map_launcher_helper.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/image_view/image_gallery_view.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/screens/shop_map_show/shop_map_show.dart';
import 'package:carenes/app/screens/user_section/saved_screen/inner_widgets/custom_service.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class UserShopBooking extends StatefulWidget {
  const UserShopBooking({super.key});

  @override
  State<UserShopBooking> createState() => _UserShopBookingState();
}

class _UserShopBookingState extends State<UserShopBooking> {
  final shopId = Get.arguments;
  final SavedController savedController = Get.find<SavedController>();
  final PageController _pageController = PageController(viewportFraction: 0.9);
  final ScrollController _scrollController = ScrollController();
  final RxInt _currentImagePage = 0.obs;
  final RxSet<String> expandedCategoryIds = <String>{}.obs;

  // retrieve effective address with fallback to homeController shops if single shop response lacks it
  String _getEffectiveShopAddress() {
    final String? addr = savedController.singleShopData.value.address?.trim();
    if (addr != null && addr.isNotEmpty) {
      return addr;
    }
    try {
      if (Get.isRegistered<HomeController>()) {
        final homeCtrl = Get.find<HomeController>();
        for (final s in homeCtrl.nearbyShopList) {
          if (s.id == shopId &&
              s.address != null &&
              s.address!.trim().isNotEmpty) {
            return s.address!.trim();
          }
        }
        for (final s in homeCtrl.topRateShopList) {
          if (s.id == shopId &&
              s.address != null &&
              s.address!.trim().isNotEmpty) {
            return s.address!.trim();
          }
        }
      }
    } catch (_) {}
    return "";
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      savedController.getSingleShop(shopId: shopId);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.black, size: 22.r),
          onPressed: () => Get.back(),
        ),
        title: Obx(() {
          final data = savedController.singleShopData.value;
          return CustomText(
            text: _cleanShopName(data.shopName),
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.black,
          );
        }),
        centerTitle: true,
        actions: [
          Obx(() {
            final data = savedController.singleShopData.value;
            final String effectiveShopId =
                (data.id != null && data.id!.isNotEmpty)
                    ? data.id!
                    : (shopId?.toString() ?? "");
            if (effectiveShopId.isEmpty) return const SizedBox.shrink();
            return IconButton(
              icon: Icon(
                Icons.message_rounded,
                color: AppColors.black,
                size: 22.r,
              ),
              onPressed: () {
                // Initialize chat controller conversation session prior to screen navigation
                final String firstImage =
                    (data.shopImages != null && data.shopImages!.isNotEmpty)
                        ? data.shopImages!.first
                        : "";
                final String shopTitle = data.shopName ?? "";

                final chatController = Get.isRegistered<SocketChatController>()
                    ? Get.find<SocketChatController>()
                    : Get.put(SocketChatController());
                log("ajay : receiverProfileId : $effectiveShopId Name: $shopTitle Image : $firstImage isFromShopBooking : true ");
                chatController.openConversation(
                  receiverProfileId: effectiveShopId,
                  receiverName: shopTitle,
                  receiverImage: firstImage,
                  isFromShopBooking: true,
                );

                Get.toNamed(
                  AppRoute.messagingScreen,
                  arguments: {
                    "receiverProfileId": effectiveShopId,
                    "receiverName": shopTitle,
                    "receiverImage": firstImage,
                    "isFromShopBooking": true,
                  },
                );
              },
            );
          }),
          Obx(() {
            final data = savedController.singleShopData.value;
            if (data.id == null) return const SizedBox.shrink();
            return IconButton(
              icon:
                  Icon(Icons.map_outlined, color: AppColors.black, size: 22.r),
              onPressed: () => _openShopMapWithPermissionCheck(
                shopName: data.shopName,
                coordinates: data.location?.coordinates,
              ),
            );
          }),
          SizedBox(width: 8.w),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final isSelectedEmpty = savedController.selectedServiceIds.isEmpty;
        return Container(
          padding: EdgeInsets.fromLTRB(
            16.w,
            12.h,
            16.w,
            (12 + MediaQuery.of(context).padding.bottom).h,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10.r,
                offset: const Offset(0, -4),
              ),
            ],
            borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
          ),
          child: CustomButton(
            fillColor: isSelectedEmpty
                ? CupertinoColors.systemGrey
                : AppColors.primaryColor,
            isRadius: true,
            onTap: () {
              if (isSelectedEmpty) {
                return;
              }

              Get.toNamed(
                AppRoute.userStaffSchedule,
                arguments: {
                  "selectedServiceIds": savedController.selectedServiceIds,
                  "data": shopId,
                },
              );
            },
            title: AppStrings.continues.tr,
          ),
        );
      }),
      // pull-to-refresh allows users to refresh shop details, available services, and promotional info
      body: RefreshIndicator(
        color: AppColors.primaryColor,
        onRefresh: () async {
          // Re-fetch shop details, services, discount and review data on pull-to-refresh
          await savedController.getSingleShop(shopId: shopId);
        },
        child: Obx(() {
          final status = savedController.rxRequestStatus.value;
          if (status == Status.loading) {
            return const Center(child: CustomLoader());
          } else if (status == Status.internetError) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(
                  child: NoInternetScreen(onTap: () {
                    savedController.getSingleShop(shopId: shopId);
                  }),
                ),
              ),
            );
          } else if (status == Status.error) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: Center(
                  child: GeneralErrorScreen(onTap: () {
                    savedController.getSingleShop(shopId: shopId);
                  }),
                ),
              ),
            );
          }

          // Status.completed
          return SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderCarousel(),
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shop Details Card Panel
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.all(16.w),
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10.r,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(color: Colors.grey[100]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: _cleanShopName(savedController
                                  .singleShopData.value.shopName),
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                              color: AppColors.black,
                              textAlign: TextAlign.start,
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber,
                                  size: 18,
                                ),
                                SizedBox(width: 4.w),
                                CustomText(
                                  text: () {
                                    final count = savedController.singleShopData
                                            .value.totalRatingCount ??
                                        0;
                                    final label =
                                        count == 1 ? 'Rating'.tr : 'Ratings'.tr;
                                    final rating = (savedController
                                                .singleShopData
                                                .value
                                                .totalRating
                                                ?.toDouble() ??
                                            0.0)
                                        .toStringAsFixed(1);
                                    return "$rating ($count $label)";
                                  }(),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: AppColors.bodyGrayMedium,
                                ),
                              ],
                            ),
                            // shop street address; tapping it (or "Route") opens the maps app
                            () {
                              final effectiveAddress =
                                  _getEffectiveShopAddress();
                              final shopData =
                                  savedController.singleShopData.value;
                              final coordinates = shopData.location?.coordinates;
                              final hasCoordinates = coordinates != null &&
                                  coordinates.length >= 2;
                              if (effectiveAddress.isEmpty && !hasCoordinates) {
                                return const SizedBox.shrink();
                              }
                              void openRoute() => MapLauncherHelper.openRoute(
                                    coordinates: coordinates,
                                    address: effectiveAddress,
                                    label: _cleanShopName(shopData.shopName),
                                  );
                              return Column(
                                children: [
                                  SizedBox(height: 6.h),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: openRoute,
                                          borderRadius:
                                              BorderRadius.circular(6.r),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.location_on_rounded,
                                                color: AppColors.primaryColor,
                                                size: 16.r,
                                              ),
                                              SizedBox(width: 6.w),
                                              Expanded(
                                                child: CustomText(
                                                  text: effectiveAddress
                                                          .isNotEmpty
                                                      ? effectiveAddress
                                                      : "Show on map".tr,
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 13,
                                                  color: AppColors.primaryColor,
                                                  textAlign: TextAlign.start,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      TextButton.icon(
                                        onPressed: openRoute,
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              AppColors.primaryColor,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10.w, vertical: 4.h),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          backgroundColor: AppColors
                                              .primaryColor
                                              .withValues(alpha: 0.08),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12.r),
                                          ),
                                        ),
                                        icon: Icon(Icons.directions_rounded,
                                            size: 16.r),
                                        label: Text(
                                          "Route".tr,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }(),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.h),
                              child: Divider(color: Colors.grey[100]),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_filled_rounded,
                                  color: AppColors.primaryColor,
                                  size: 16.r,
                                ),
                                SizedBox(width: 6.w),
                                CustomText(
                                  text: 'Opening Hours'.tr,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.black,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Obx(() {
                              if (savedController.shopBusinessHours.isEmpty) {
                                final singleHour = savedController
                                    .singleShopData.value.businessHour;
                                if (singleHour == null) {
                                  return CustomText(
                                    text: "Opening hours not available".tr,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13,
                                    color: AppColors.bodyGrayMedium,
                                  );
                                }
                                return Padding(
                                  padding: EdgeInsets.only(left: 22.w),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      CustomText(
                                        text: (singleHour.day ?? "Open").tr,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                        color: AppColors.bodyGrayMedium,
                                      ),
                                      CustomText(
                                        text:
                                            "${singleHour.openTime ?? ''} - ${singleHour.closeTime ?? ''}",
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: AppColors.bodyGrayMedium,
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return Padding(
                                padding: EdgeInsets.only(left: 22.w),
                                child: Column(
                                  children: savedController.shopBusinessHours
                                      .map((hour) {
                                    final isOpen = hour.isClosed != true;
                                    const weekdays = [
                                      'Monday',
                                      'Tuesday',
                                      'Wednesday',
                                      'Thursday',
                                      'Friday',
                                      'Saturday',
                                      'Sunday'
                                    ];
                                    final todayName = weekdays[DateTime.now().weekday - 1];
                                    final isToday = hour.day?.toLowerCase() == todayName.toLowerCase();

                                    return Container(
                                      margin: EdgeInsets.symmetric(vertical: 2.h),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isToday ? 8.w : 0,
                                        vertical: 3.h,
                                      ),
                                      decoration: isToday
                                          ? BoxDecoration(
                                              color: AppColors.primaryColor.withValues(alpha: 0.08),
                                              borderRadius: BorderRadius.circular(6.r),
                                            )
                                          : null,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              CustomText(
                                                text: (hour.day ?? "").tr,
                                                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                                                fontSize: 13,
                                                color: isToday ? AppColors.primaryColor : AppColors.bodyGrayMedium,
                                              ),
                                              if (isToday) ...[
                                                SizedBox(width: 6.w),
                                                Container(
                                                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primaryColor,
                                                    borderRadius: BorderRadius.circular(4.r),
                                                  ),
                                                  child: CustomText(
                                                    text: "Today".tr,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          CustomText(
                                            text: isOpen
                                                ? "${hour.openTime ?? ''} - ${hour.closeTime ?? ''}"
                                                : "Closed".tr,
                                            fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                                            fontSize: 13,
                                            color: isOpen
                                                ? (isToday ? AppColors.primaryColor : AppColors.bodyGrayMedium)
                                                : Colors.red,
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              );
                            }),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Divider(color: Colors.grey[100]),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 4.w,
                                      height: 16.h,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor,
                                        borderRadius:
                                            BorderRadius.circular(2.r),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    CustomText(
                                      text: AppStrings.services.tr,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                      color: AppColors.black,
                                      textAlign: TextAlign.start,
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: CustomText(
                                    text:
                                        '@count selected'.trParams({'count': '${savedController.selectedServiceIds.length}'}),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Services categories list
                      _buildCategoriesList(),
                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeaderCarousel() {
    final images = savedController.singleShopData.value.shopImages;
    if (images == null || images.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: CustomNetworkImage(
            imageUrl: AppConstants.profileImage,
            height: 208.h,
            width: MediaQuery.of(context).size.width,
          ),
        ),
      );
    }
    return SizedBox(
      height: 240.h,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            itemCount: images.length,
            onPageChanged: (page) => _currentImagePage.value = page,
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double value = 1.0;
                  if (_pageController.position.haveDimensions) {
                    value = _pageController.page! - index;
                    value = (1 - (value.abs() * 0.05)).clamp(0.0, 1.0);
                  }
                  return Center(
                    child: SizedBox(
                      height: value * 240.h,
                      width: value * MediaQuery.of(context).size.width,
                      child: child,
                    ),
                  );
                },
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
                  child: GestureDetector(
                    onTap: () {
                      Get.to(
                        () => ImageGalleryView(
                          imageUrls: images
                              .map((img) => "${ApiUrl.networkUrl}$img")
                              .toList(),
                          initialIndex: index,
                        ),
                        fullscreenDialog: true,
                        transition: Transition.fadeIn,
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8.r,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Stack(
                          children: [
                            CustomNetworkImage(
                              imageUrl: "${ApiUrl.networkUrl}${images[index]}",
                              height: 208.h,
                              width: MediaQuery.of(context).size.width,
                            ),
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.45),
                                    ],
                                    stops: const [0.6, 1.0],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Left Arrow Button
          if (images.length > 1)
            Obx(() {
              if (_currentImagePage.value == 0) return const SizedBox.shrink();
              return Positioned(
                left: 24.w,
                top: 0,
                bottom: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4.r,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Icon(Icons.chevron_left,
                          color: Colors.black, size: 24.r),
                    ),
                  ),
                ),
              );
            }),
          // Right Arrow Button
          if (images.length > 1)
            Obx(() {
              if (_currentImagePage.value == images.length - 1) {
                return const SizedBox.shrink();
              }
              return Positioned(
                right: 24.w,
                top: 0,
                bottom: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4.r,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Icon(Icons.chevron_right,
                          color: Colors.black, size: 24.r),
                    ),
                  ),
                ),
              );
            }),
          // Page Indicators
          if (images.length > 1)
            Positioned(
              bottom: 24.h,
              left: 0,
              right: 0,
              child: Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final isSelected = _currentImagePage.value == index;
                    return GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isSelected ? 16.w : 6.w,
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryColor
                              : Colors.white.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    );
                  }),
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList() {
    final categories = savedController.singleShopData.value.categories;
    if (categories == null || categories.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(top: 40.h, bottom: 40.h),
          child: CustomText(
            text: 'No Categories Found'.tr,
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: AppColors.bodyGrayMedium,
          ),
        ),
      );
    }

    // Keep all categories collapsed initially so the user only expands the ones they want to browse
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final services = category.services;
        if (services == null || services.isEmpty) {
          return const SizedBox.shrink();
        }

        final categoryId =
            category.id ?? category.categoryName ?? index.toString();

        return Obx(() {
          final isExpanded = expandedCategoryIds.contains(categoryId);

          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8.r,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(color: Colors.grey[100]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Collapsible Header
                InkWell(
                  onTap: () {
                    if (isExpanded) {
                      expandedCategoryIds.remove(categoryId);
                    } else {
                      expandedCategoryIds.add(categoryId);
                    }
                  },
                  borderRadius: BorderRadius.circular(12.r),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 4.w,
                                height: 16.h,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor,
                                  borderRadius: BorderRadius.circular(2.r),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Flexible(
                                child: CustomText(
                                  text:
                                      "${category.categoryName ?? ""} (${services.length})",
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AppColors.secondaryDark,
                                  textAlign: TextAlign.start,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.bodyGrayMedium,
                          size: 24.r,
                        ),
                      ],
                    ),
                  ),
                ),

                // Services inside this category with smooth transition animation
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey[50]!),
                      ),
                    ),
                    padding:
                        EdgeInsets.only(left: 12.w, right: 12.w, bottom: 8.h),
                    child: Column(
                      children: List.generate(services.length, (serviceIndex) {
                        final service = services[serviceIndex];
                        return Obx(() {
                          final isSelected = savedController.selectedServiceIds
                              .contains(service.id);
                          return CustomService(
                            id: service.id ?? "",
                            serviceName: service.serviceName.toString(),
                            price: service.price?.toDouble() ?? 0.0,
                            discountPrice: service.discountPrice?.toDouble(),
                            duretionMinite:
                                service.durationMinutes?.toDouble() ?? 0.0,
                            isSelected: isSelected,
                            onTap: () {
                              if (isSelected) {
                                savedController.selectedServiceIds
                                    .remove(service.id);
                              } else {
                                savedController.selectedServiceIds
                                    .add(service.id!);
                              }
                            },
                          );
                        });
                      }),
                    ),
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 250),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  // verify location permission before opening the shop map screen
  Future<void> _openShopMapWithPermissionCheck({
    required String? shopName,
    required List<double>? coordinates,
  }) async {
    bool serviceEnabled = false;
    LocationPermission permission = LocationPermission.denied;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      permission = await Geolocator.checkPermission();

      // prompt once when OS allows asking so users can grant access without leaving the flow
      if (serviceEnabled && permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
    } catch (e) {
      debugPrint("Location permission check failed: $e");
    }

    final bool isPermissionGranted = serviceEnabled &&
        (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always);

    if (!isPermissionGranted) {
      // block map navigation when permission is missing and guide user to enable it
      await Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: AppColors.primaryColor,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text("Location Access".tr),
              ),
            ],
          ),
          content: Text(
            AppStrings.pleaseAllowLocationPermission.tr,
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                AppStrings.cancel.tr,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onPressed: () async {
                Get.back();
                if (!serviceEnabled) {
                  await Geolocator.openLocationSettings();
                } else {
                  await Geolocator.openAppSettings();
                }
              },
              child: Text(
                AppStrings.openSettings.tr,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
      return;
    }

    double lat = 48.8306;
    double lng = 9.3146;
    if (coordinates != null && coordinates.length >= 2) {
      lng = coordinates[0];
      lat = coordinates[1];
    }

    Get.to(
      ShopMapShowScreen(
        appBarTitle: _cleanShopName(shopName),
        latLng: LatLng(lat, lng),
      ),
    );
  }

  String _cleanShopName(String? name) {
    if (name == null) return "";
    if (name.startsWith("Shop Name:")) {
      return name.replaceFirst("Shop Name:", "").trim();
    }
    if (name.startsWith("Shop Name :")) {
      return name.replaceFirst("Shop Name :", "").trim();
    }
    return name;
  }
}
