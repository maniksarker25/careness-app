import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/nav_bar/nav_bar.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class SavedScreen extends StatelessWidget {
  SavedScreen({super.key});

  final SavedController savedController = Get.find<SavedController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.saved.tr,
        iconData: Icons.arrow_back,
      ),
      bottomNavigationBar: const NavBar(
        currentIndex: 2,
      ),
        body: RefreshIndicator(
          onRefresh: () async {
            await savedController.getSaved();
          },
          child: Obx(() {
            switch (savedController.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader();

              case Status.internetError:
                return NoInternetScreen(onTap: savedController.getSaved);

              case Status.error:
                return GeneralErrorScreen(onTap: savedController.getSaved);

              case Status.completed:
                if (savedController.bookmarkList.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.7,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(20.r),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor
                                      .withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: Assets.icons.saved.svg(
                                  height: 48.r,
                                  width: 48.r,
                                  colorFilter: const ColorFilter.mode(
                                      AppColors.primaryColor,
                                      BlendMode.srcIn),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              CustomText(
                                text: "Keine gespeicherten Salons".tr,
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: AppColors.black,
                              ),
                              SizedBox(height: 8.h),
                              CustomText(
                                text:
                                    "Speichern Sie Salons, um sie schnell wiederzufinden."
                                        .tr,
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                color: AppColors.bodyGrayMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 120.h),
                  itemCount: savedController.bookmarkList.length,
                  itemBuilder: (context, index) {
                    final data = savedController.bookmarkList[index];
                    final imageUrl =
                        (data.shop?.shopImages?.isNotEmpty ?? false)
                            ? '${ApiUrl.networkUrl}${data.shop!.shopImages![0]}'
                            : AppConstants.profileImage;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: GestureDetector(
                          onTap: () {
                            if (data.shop?.id != null) {
                              Get.toNamed(AppRoute.userShopBooking,
                                  arguments: data.shop!.id);
                            }
                          },
                          child: Container(
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: AppColors.bodyGrayLight),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    CustomNetworkImage(
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(8),
                                        bottomRight: Radius.circular(8),
                                      ),
                                      imageUrl: imageUrl,
                                      height: 145.h,
                                      width: MediaQuery.of(context).size.width,
                                    ),
                                    if (data.discountPercentage != null &&
                                        data.discountPercentage! > 0)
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
                                                size: 14.r,
                                              ),
                                              SizedBox(width: 4.w),
                                              CustomText(
                                                text: Get.locale
                                                            ?.languageCode ==
                                                        'de'
                                                    ? "Bis zu ${data.discountPercentage}% Rabatt"
                                                    : "Save up to ${data.discountPercentage}%",
                                                color: AppColors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 10.sp,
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
                                        text: data.shop?.shopName ??
                                            "Unknown Shop",
                                        color: AppColors.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.sp,
                                      ),
                                      Row(
                                        children: [
                                          CustomText(
                                            text: data.shop!.totalRating
                                                .toString(),
                                            color: AppColors.black,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          SizedBox(
                                            width: 5.w,
                                          ),
                                          const Icon(
                                            Icons.star,
                                            color: AppColors.rating,
                                            size: 16,
                                          )
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Assets.icons.location.svg(),
                                          Gap(5.w),
                                          Expanded(
                                            child: CustomText(
                                              textAlign: TextAlign.start,
                                              text: '',
                                              color: AppColors.bodyGrayMedium,
                                              fontSize: 12.sp,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const Spacer(),
                                          InkWell(
                                            onTap: () {
                                              savedController.addHistory(
                                                  id: data.shop!.id.toString());
                                            },
                                            child: const Icon(
                                              Icons.favorite,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                    );
                  },
                );
            }
          }),
        ),
      );
  }
}
