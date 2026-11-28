import 'package:carenes/app/controller/user_controller/notification_controller.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_category_item/custom_category_item.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/nav_bar/nav_bar.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/global/widgets/selection_with_view/selection-with_view.dart';
import 'package:carenes/app/screens/user_section/home_screen/inner_widgets/home_app_bar.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../controller/owner_complete_profile_controller.dart';
import '../../../controller/profile_controller.dart';
import '../../../controller/user_controller/home_controller.dart';
import '../../../global/widgets/custom_network_image/custom_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final OwnerCompleteProfileController ownerCompleteProfileController =
      Get.find<OwnerCompleteProfileController>();

  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);
  final NotificationController notificationController =
      Get.find<NotificationController>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  HomeController controller = Get.find<HomeController>();
  SavedController savedController = Get.find<SavedController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ownerCompleteProfileController.getMyShopCategory();
      await profileController.getProfile();

      if (profileController.profileData.value.isProfileCompleted == false) {
        Get.offAllNamed(AppRoute.userCompleteProfile);
        return;
      }
      notificationController.getNotification();
      // Initialize location & fetch nearby shops initially with user location / GPS
      controller.initLocationAndFetchShops();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      backgroundColor: AppColors.white,
      color: AppColors.primaryColor,
      onRefresh: () async {
        await controller.refreshLists();
      },
      child: Scaffold(
          extendBody: true,
          backgroundColor: AppColors.white,
          key: scaffoldKey,
          bottomNavigationBar: const NavBar(currentIndex: 0),
          body: Obx(() {
            switch (controller.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader();

              case Status.internetError:
                return NoInternetScreen(onTap: () {
                  ownerCompleteProfileController.getMyShopCategory();
                });

              case Status.error:
                return GeneralErrorScreen(
                  onTap: () {
                    ownerCompleteProfileController.getMyShopCategory();
                  },
                );

              case Status.completed:
                // bottom: false allows scrollable home content to flow beneath the translucent navigation bar
                return SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ///=====================Home Appbar==================
                        HomeAppBar(
                          onSearchTap: () {
                            Get.toNamed(AppRoute.searchScreen);
                          },
                          scaffoldKey: scaffoldKey,
                          name: profileController.profileData.value.firstName ??
                              "",
                          image: profileController.profileData.value
                                      .profileImage?.isNotEmpty ==
                                  true
                              ? "${ApiUrl.networkUrl}${profileController.profileData.value.profileImage!}"
                              : AppConstants.profileImage,
                          icon: GestureDetector(
                            onTap: () async {
                              await Get.toNamed(AppRoute.notificationScreen);
                              notificationController.fetchUnreadCount();
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  height: 44.h,
                                  width: 44.h,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.grey[200]!,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.notifications_none_outlined,
                                      color: AppColors.black,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Obx(
                                    () => notificationController
                                                .notificationCount.value >
                                            0
                                        ? Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 16,
                                              minHeight: 16,
                                            ),
                                            child: Center(
                                              child: Text(
                                                notificationController
                                                    .notificationCount.value
                                                    .toString(),
                                                style: const TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          )
                                        : const SizedBox(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ///==========================Categories==================
                              CustomText(
                                text: AppStrings.categories.tr,
                                color: AppColors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: 24,
                                bottom: 14,
                              ),
                              Obx(() {
                                final activeCategories =
                                    ownerCompleteProfileController
                                        .myShopCategoryList
                                        .where((category) =>
                                            (category.totalServices ?? 0) > 0 &&
                                            (category.categoryName
                                                    ?.toLowerCase()
                                                    .contains("tailor") !=
                                                true))
                                        .toList();
                                return SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(
                                        activeCategories.length, (index) {
                                      final data = activeCategories[index];
                                      return GestureDetector(
                                        onTap: () {
                                          Get.toNamed(AppRoute.categoryScreen,
                                              arguments: {
                                                "categoryId": data.id,
                                                "categoryName":
                                                    data.categoryName
                                              });
                                        },
                                        child: CustomCategoryItemCard(
                                          imageUrl:
                                              "${ApiUrl.networkUrl}${data.image}",
                                          categoryName:
                                              data.categoryName.toString(),
                                          onTap: () {
                                            Get.toNamed(AppRoute.categoryScreen,
                                                arguments: {
                                                  "categoryId": data.id,
                                                  "categoryName":
                                                      data.categoryName
                                                });
                                          },
                                        ),
                                      );
                                    }),
                                  ),
                                );
                              }),
                              Gap(24.h),

                              ///==========================Near You==================

                              SectionWithViewAll(
                                title: AppStrings.nearYou.tr,
                                onViewAllTap: () {
                                  // if (controller
                                  //         .nearbyShopList.isNotEmpty) {
                                  //   Get.toNamed(AppRoute.nearYouScreen);
                                  // }

                                  Get.toNamed(AppRoute.nearYouScreen);
                                },
                              ),
                              Gap(14.h),
                              Obx(() {
                                switch (controller.rxRequestStatus.value) {
                                  case Status.loading:
                                    return const CustomLoader();
                                  case Status.internetError:
                                    return SizedBox(
                                      height: 260.h,
                                      child: NoInternetScreen(onTap: () {
                                        controller.onInit();
                                      }),
                                    );
                                  case Status.error:
                                    return SizedBox(
                                      height: 260.h,
                                      child: GeneralErrorScreen(
                                        onTap: () {
                                          controller.onInit();
                                        },
                                      ),
                                    );
                                  case Status.completed:
                                    return controller.nearbyShopList.isNotEmpty
                                        ? SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: List.generate(
                                                  controller.nearbyShopList
                                                      .length, (index) {
                                                final item = controller
                                                    .nearbyShopList[index];

                                                return GestureDetector(
                                                  onTap: () {
                                                    if (item.id != null) {
                                                      Get.toNamed(
                                                          AppRoute
                                                              .userShopBooking,
                                                          arguments: item.id
                                                              .toString());
                                                    }
                                                  },
                                                  child: Container(
                                                    width: 240.w,
                                                    margin:
                                                        const EdgeInsets.only(
                                                            right: 14,
                                                            bottom: 8,
                                                            top: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                        color:
                                                            Colors.grey[200]!,
                                                        width: 1,
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withOpacity(
                                                                  0.04),
                                                          blurRadius: 6,
                                                          offset: const Offset(
                                                              0, 3),
                                                        ),
                                                      ],
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        ClipRRect(
                                                          borderRadius:
                                                              const BorderRadius
                                                                  .only(
                                                            topLeft:
                                                                Radius.circular(
                                                                    12),
                                                            topRight:
                                                                Radius.circular(
                                                                    12),
                                                          ),
                                                          child: Stack(
                                                            children: [
                                                              CustomNetworkImage(
                                                                imageUrl: (item.shopImages !=
                                                                            null &&
                                                                        item.shopImages!
                                                                            .isNotEmpty)
                                                                    ? "${ApiUrl.networkUrl}${item.shopImages?.first ?? ""}"
                                                                    : "",
                                                                height: 125.h,
                                                                width: double
                                                                    .infinity,
                                                              ),
                                                              if (item.discountPercentage !=
                                                                      null &&
                                                                  item.discountPercentage! >
                                                                      0)
                                                                Positioned(
                                                                  top: 10,
                                                                  right: 10,
                                                                  child:
                                                                      Container(
                                                                    padding: EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            8.w,
                                                                        vertical:
                                                                            4.h),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: const Color(
                                                                          0xFF2E7D32),
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              6.r),
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      children: [
                                                                        Icon(
                                                                          Icons
                                                                              .local_offer_outlined,
                                                                          color:
                                                                              Colors.white,
                                                                          size:
                                                                              12.r,
                                                                        ),
                                                                        SizedBox(
                                                                            width:
                                                                                4.w),
                                                                        CustomText(
                                                                          text: Get.locale?.languageCode == 'de'
                                                                              ? "Bis zu ${item.discountPercentage}% Rabatt"
                                                                              : "Save up to ${item.discountPercentage}%",
                                                                          color:
                                                                              AppColors.white,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                          fontSize:
                                                                              9.sp,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                            ],
                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(10),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomText(
                                                                text:
                                                                    item.shopName ??
                                                                        "",
                                                                color: AppColors
                                                                    .black,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                fontSize: 14.sp,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                              const SizedBox(
                                                                  height: 4),
                                                              Row(
                                                                children: [
                                                                  const Icon(
                                                                    Icons.star,
                                                                    color: AppColors
                                                                        .rating,
                                                                    size: 14,
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 4),
                                                                  CustomText(
                                                                    text:
                                                                        "${item.totalRating ?? 0.0}",
                                                                    color: AppColors
                                                                        .black,
                                                                    fontSize:
                                                                        12.sp,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 4),
                                                                  CustomText(
                                                                    text:
                                                                        "(${item.totalRatingCount ?? 0})",
                                                                    color: Colors
                                                                            .grey[
                                                                        500]!,
                                                                    fontSize:
                                                                        11.sp,
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 6),
                                                              Row(
                                                                children: [
                                                                  Assets.icons
                                                                      .location
                                                                      .svg(
                                                                    width: 14,
                                                                    height: 14,
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 4),
                                                                  Expanded(
                                                                    child:
                                                                        CustomText(
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      text: item
                                                                              .address ??
                                                                          "",
                                                                      color: AppColors
                                                                          .bodyGrayMedium,
                                                                      fontSize:
                                                                          12.sp,
                                                                      overflow:
                                                                          TextOverflow
                                                                              .ellipsis,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 8),
                                                                  GestureDetector(
                                                                    onTap:
                                                                        () async {
                                                                      controller
                                                                          .toggleBookmark(
                                                                        index:
                                                                            index,
                                                                      );
                                                                    },
                                                                    child: Icon(
                                                                      (item.isBookmark ??
                                                                              false)
                                                                          ? Icons
                                                                              .favorite
                                                                          : Icons
                                                                              .favorite_border,
                                                                      color: (item.isBookmark ??
                                                                              false)
                                                                          ? Colors
                                                                              .red
                                                                          : Colors
                                                                              .grey[400],
                                                                      size: 20,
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
                                              }),
                                            ),
                                          )
                                        : Center(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 16.h,
                                                  horizontal: 16.w),
                                              child: Column(
                                                children: [
                                                  Icon(
                                                    Icons.location_off_outlined,
                                                    size: 32.r,
                                                    color: Colors.grey[400],
                                                  ),
                                                  SizedBox(height: 8.h),
                                                  CustomText(
                                                    textAlign: TextAlign.center,
                                                    text:
                                                        "No salons found near your location"
                                                            .tr,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 13.sp,
                                                    color: AppColors
                                                        .bodyGrayMedium,
                                                  ),
                                                  SizedBox(height: 12.h),
                                                  CustomButton(
                                                    onTap: () {
                                                      controller
                                                          .requestLocationPermission();
                                                    },
                                                    title:
                                                        AppStrings.tryAgain.tr,
                                                    // wide enough for the German label
                                                    width: 180,
                                                  )
                                                ],
                                              ),
                                            ),
                                          );
                                }
                              }),
                              Gap(24.h),

                              ///==========================Top Rated==================
                              SectionWithViewAll(
                                title: AppStrings.topRated.tr,
                                onViewAllTap: () {
                                  Get.toNamed(AppRoute.nearYouScreen,
                                      arguments: 'topRated');
                                },
                              ),
                              Gap(14.h),
                              Obx(() {
                                switch (
                                    controller.rxRequestStatusForTop.value) {
                                  case Status.loading:
                                    return const CustomLoader();
                                  case Status.internetError:
                                    return SizedBox(
                                      height: 260.h,
                                      child: NoInternetScreen(
                                        onTap: () {
                                          controller.getTopRateShop();
                                        },
                                      ),
                                    );
                                  case Status.error:
                                    return SizedBox(
                                      height: 260.h,
                                      child: GeneralErrorScreen(
                                        onTap: () {
                                          controller.getTopRateShop();
                                        },
                                      ),
                                    );
                                  case Status.completed:
                                    if (controller.topRateShopList.isEmpty) {
                                      return Center(
                                        child: CustomText(
                                          text: AppStrings.noDataFound.tr,
                                          color: AppColors.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      );
                                    }
                                    return SizedBox(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: List.generate(
                                            controller.topRateShopList.length,
                                            (index) {
                                              final item = controller
                                                  .topRateShopList[index];

                                              return GestureDetector(
                                                onTap: () {
                                                  if (item.id != null) {
                                                    Get.toNamed(
                                                        AppRoute
                                                            .userShopBooking,
                                                        arguments:
                                                            item.id.toString());
                                                  }
                                                },
                                                child: Container(
                                                  width: 240.w,
                                                  margin: const EdgeInsets.only(
                                                      right: 14,
                                                      bottom: 8,
                                                      top: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    border: Border.all(
                                                      color: Colors.grey[200]!,
                                                      width: 1,
                                                    ),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black
                                                            .withOpacity(0.04),
                                                        blurRadius: 6,
                                                        offset:
                                                            const Offset(0, 3),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius:
                                                            const BorderRadius
                                                                .only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  12),
                                                          topRight:
                                                              Radius.circular(
                                                                  12),
                                                        ),
                                                        child: Stack(
                                                          children: [
                                                            CustomNetworkImage(
                                                              imageUrl: (item.shopImages !=
                                                                          null &&
                                                                      item.shopImages!
                                                                          .isNotEmpty)
                                                                  ? "${ApiUrl.networkUrl}${item.shopImages?.first ?? ""}"
                                                                  : "",
                                                              height: 125.h,
                                                              width: double
                                                                  .infinity,
                                                            ),
                                                            if (item.discountPercentage !=
                                                                    null &&
                                                                item.discountPercentage! >
                                                                    0)
                                                              Positioned(
                                                                top: 10,
                                                                right: 10,
                                                                child:
                                                                    Container(
                                                                  padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          8.w,
                                                                      vertical:
                                                                          4.h),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: AppColors
                                                                        .primaryColor,
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                            6.r),
                                                                  ),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .local_offer_outlined,
                                                                        color: Colors
                                                                            .white,
                                                                        size: 12
                                                                            .r,
                                                                      ),
                                                                      SizedBox(
                                                                          width:
                                                                              4.w),
                                                                      CustomText(
                                                                        text: Get.locale?.languageCode ==
                                                                                'de'
                                                                            ? "Bis zu ${item.discountPercentage}% Rabatt"
                                                                            : "Save up to ${item.discountPercentage}%",
                                                                        color: AppColors
                                                                            .white,
                                                                        fontWeight:
                                                                            FontWeight.w600,
                                                                        fontSize:
                                                                            9.sp,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(10),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            CustomText(
                                                              text:
                                                                  item.shopName ??
                                                                      "",
                                                              color: AppColors
                                                                  .black,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 14.sp,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                            const SizedBox(
                                                                height: 4),
                                                            Row(
                                                              children: [
                                                                const Icon(
                                                                  Icons.star,
                                                                  color: AppColors
                                                                      .rating,
                                                                  size: 14,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                CustomText(
                                                                  text:
                                                                      "${item.totalRating ?? 0.0}",
                                                                  color:
                                                                      AppColors
                                                                          .black,
                                                                  fontSize:
                                                                      12.sp,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                CustomText(
                                                                  text:
                                                                      "(${item.totalRatingCount ?? 0})",
                                                                  color: Colors
                                                                          .grey[
                                                                      500]!,
                                                                  fontSize:
                                                                      11.sp,
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                                height: 6),
                                                            Row(
                                                              children: [
                                                                Assets.icons
                                                                    .location
                                                                    .svg(
                                                                  width: 14,
                                                                  height: 14,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                Expanded(
                                                                  child:
                                                                      CustomText(
                                                                    textAlign:
                                                                        TextAlign
                                                                            .start,
                                                                    text:
                                                                        item.address ??
                                                                            "",
                                                                    color: AppColors
                                                                        .bodyGrayMedium,
                                                                    fontSize:
                                                                        12.sp,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 8),
                                                                GestureDetector(
                                                                  onTap:
                                                                      () async {
                                                                    controller
                                                                        .toggleBookmark(
                                                                      index:
                                                                          index,
                                                                      isFromNearYou:
                                                                          false,
                                                                    );
                                                                  },
                                                                  child: Icon(
                                                                    (item.isBookmark ??
                                                                            false)
                                                                        ? Icons
                                                                            .favorite
                                                                        : Icons
                                                                            .favorite_border,
                                                                    color: (item.isBookmark ??
                                                                            false)
                                                                        ? Colors
                                                                            .red
                                                                        : Colors
                                                                            .grey[400],
                                                                    size: 20,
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
                                      ),
                                    );
                                }
                              }),

                              Gap(120.h),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
            }
          })),
    );
  }
}
