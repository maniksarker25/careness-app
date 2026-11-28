import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/controller/owner_controller/self_booking_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/screens/user_section/saved_screen/inner_widgets/custom_service.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class BarberShopScreen extends StatefulWidget {
  const BarberShopScreen({super.key});

  @override
  State<BarberShopScreen> createState() => _BarberShopScreenState();
}

class _BarberShopScreenState extends State<BarberShopScreen> {
  final OwnerServiceController ownerServiceController =
      Get.find<OwnerServiceController>();
  final SelfBookingController selfBookingController =
      Get.find<SelfBookingController>();
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  final PageController _pageController = PageController(viewportFraction: 0.9);
  final ScrollController _scrollController = ScrollController();
  final RxInt _currentImagePage = 0.obs;

  final RxSet<String> selectedServiceIds = <String>{}.obs;

  @override
  void initState() {
    super.initState();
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
      appBar: CustomAppBar(
        // display self-booking title in appbar so salon name in body card is not duplicated
        appBarContent: AppStrings.selfBooking.tr,
        iconData: Icons.arrow_back,
      ),
      bottomNavigationBar: Obx(() {
        final isSelectedEmpty = selectedServiceIds.isEmpty;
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
            fillColor: isSelectedEmpty ? Colors.grey : AppColors.primaryColor,
            isRadius: true,
            onTap: () {
              if (isSelectedEmpty) {
                return;
              }
              var data = profileController.profileData.value.id;
              Get.toNamed(
                AppRoute.staffSchedule,
                arguments: {
                  "selectedServiceIds": selectedServiceIds,
                  "data": data,
                },
              );
            },
            title: AppStrings.continues.tr,
          ),
        );
      }),
      body: Obx(() {
        final status = profileController.rxRequestStatus.value;
        if (status == Status.loading) {
          return const Center(child: CustomLoader());
        } else if (status == Status.internetError) {
          return Center(
            child: NoInternetScreen(onTap: () {
              profileController.getProfile();
            }),
          );
        } else if (status == Status.error) {
          return Center(
            child: GeneralErrorScreen(onTap: () {
              profileController.getProfile();
            }),
          );
        }

        // Status.completed
        return SingleChildScrollView(
          controller: _scrollController,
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
                            text:
                                profileController.profileData.value.shopName ??
                                    "",
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            color: AppColors.black,
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_filled_rounded,
                                color: AppColors.primaryColor,
                                size: 16.r,
                              ),
                              SizedBox(width: 6.w),
                              CustomText(
                                text:
                                    "${AppStrings.businessHours.tr}: 09:00 - 18:00 Uhr",
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                                color: AppColors.bodyGrayMedium,
                                textAlign: TextAlign.start,
                              ),
                            ],
                          ),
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
                                      borderRadius: BorderRadius.circular(2.r),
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
                                child: Obx(() {
                                  return CustomText(
                                    text:
                                        '${selectedServiceIds.length} ${'selected'.tr}',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color: AppColors.primaryColor,
                                  );
                                }),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Services list from OwnerServiceController
                    Obx(() {
                      switch (ownerServiceController.rxRequestStatus.value) {
                        case Status.loading:
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 40),
                              child: CustomLoader(),
                            ),
                          );

                        case Status.internetError:
                          return Center(
                            child: NoInternetScreen(onTap: () {
                              ownerServiceController.getMyService();
                            }),
                          );

                        case Status.error:
                          return Center(
                            child: GeneralErrorScreen(onTap: () {
                              ownerServiceController.getMyService();
                            }),
                          );

                        case Status.completed:
                          if (ownerServiceController.myServiceList.isEmpty) {
                            return Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 40),
                                child: CustomText(
                                  maxLines: 4,
                                  text: AppStrings.pleaseCreateAService.tr,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  color: AppColors.black,
                                ),
                              ),
                            );
                          }
                          return _buildCategoriesList();
                      }
                    }),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCategoriesList() {
    final categories = ownerServiceController.myServiceList;
    if (categories.isEmpty) {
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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Section Title
            Padding(
              padding: EdgeInsets.only(top: 16.h, bottom: 12.h),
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
                  CustomText(
                    text: category.categoryName ?? "",
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.secondaryDark,
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            // Services inside this category
            Column(
              children: List.generate(services.length, (serviceIndex) {
                final service = services[serviceIndex];
                return Obx(() {
                  final isSelected = selectedServiceIds.contains(service.id);
                  return CustomService(
                    id: service.id ?? "",
                    serviceName: service.serviceName.toString(),
                    price: service.price?.toDouble() ?? 0.0,
                    duretionMinite: service.durationMinutes?.toDouble() ?? 0.0,
                    isSelected: isSelected,
                    onTap: () {
                      if (isSelected) {
                        selectedServiceIds.remove(service.id);
                      } else {
                        selectedServiceIds.add(service.id!);
                      }
                    },
                  );
                });
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeaderCarousel() {
    final images = profileController.profileData.value.shopImages;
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
}
