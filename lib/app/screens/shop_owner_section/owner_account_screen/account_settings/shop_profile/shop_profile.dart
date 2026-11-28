import 'package:cached_network_image/cached_network_image.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';

class ShopProfile extends StatefulWidget {
  const ShopProfile({super.key});

  @override
  State<ShopProfile> createState() => _ShopProfileState();
}

class _ShopProfileState extends State<ShopProfile> {
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  void saveShopId() async {
    final shopId = profileController.profileData.value.id;
    if (shopId != null && shopId.isNotEmpty) {
      await SharePrefsHelper.setString(AppConstants.shopId, shopId);
    } else {}
  }

  @override
  void initState() {
    saveShopId();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.shopProfile.tr,
        iconData: Icons.arrow_back,
        isIcon: true,
        onTap: () {
          Get.toNamed(AppRoute.editShopProfile);
        },
      ),
      body: Padding(
          padding: const EdgeInsets.all(20),
          child: Obx(() {
            switch (profileController.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader(); // Show loading indicator

              case Status.internetError:
                return NoInternetScreen(onTap: () {
                  profileController.getProfile();
                });

              case Status.error:
                return GeneralErrorScreen(
                  onTap: () {
                    profileController.getProfile();
                  },
                );

              case Status.completed:
                final data = profileController.profileData.value;
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // salon images gallery with tap-to-enlarge full-resolution viewer
                      if (data.shopImages?.isNotEmpty == true) ...[
                        SizedBox(
                          height: 150,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: data.shopImages!.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => _openFullScreenGallery(
                                  context,
                                  data.shopImages!,
                                  index,
                                ),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: CustomNetworkImage(
                                      imageUrl:
                                          "${ApiUrl.networkUrl}${data.shopImages![index]}",
                                      height: 140,
                                      width: 140,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey[500]!.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.storefront_outlined,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // details card
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildProfileDetailRow(
                                label: "Shop Name".tr,
                                value: data.shopName ?? ""),
                            const Divider(height: 1, thickness: 0.8),
                            _buildProfileDetailRow(
                                label: AppStrings.phoneNumber.tr,
                                value: data.phoneNumber ?? ""),
                            const Divider(height: 1, thickness: 0.8),
                            _buildProfileDetailRow(
                                label: AppStrings.address.tr,
                                value: data.address ?? ""),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
            }
          })),
      );
  }

  // opens a full-resolution zoomable gallery modal when a shop image is tapped
  void _openFullScreenGallery(
    BuildContext context,
    List<String> images,
    int initialIndex,
  ) {
    final PageController galleryPageController =
        PageController(initialPage: initialIndex);
    final RxInt currentIndex = initialIndex.obs;

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              PageView.builder(
                controller: galleryPageController,
                itemCount: images.length,
                onPageChanged: (index) => currentIndex.value = index,
                itemBuilder: (context, index) {
                  final String rawUrl =
                      "${ApiUrl.networkUrl}${images[index]}".replaceAll(r'\', '/');
                  return InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: Center(
                      child: CachedNetworkImage(
                        imageUrl: rawUrl,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        placeholder: (context, url) =>
                            const Center(child: CustomLoader()),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white54,
                          size: 64,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                right: 16,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                  icon: const Icon(Icons.close, color: Colors.white, size: 26),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ),
              if (images.length > 1)
                Positioned(
                  bottom: MediaQuery.of(context).padding.bottom + 24,
                  left: 0,
                  right: 0,
                  child: Obx(
                    () => Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: CustomText(
                          text: "${currentIndex.value + 1} / ${images.length}",
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileDetailRow({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: label,
            fontWeight: FontWeight.w400,
            fontSize: 15,
            color: Colors.grey[600]!,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CustomText(
              textAlign: TextAlign.end,
              text: value.isEmpty ? "-" : value,
              fontWeight: FontWeight.w500,
              fontSize: 15,
              color: AppColors.secondaryDark,
              maxLines: 5,
            ),
          ),
        ],
      ),
    );
  }
}
