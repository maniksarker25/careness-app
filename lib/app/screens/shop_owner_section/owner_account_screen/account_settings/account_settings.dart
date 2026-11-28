import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';

class AccountSettings extends StatelessWidget {
  const AccountSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.accountSetting.tr,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 16),

              ///============================Profile Settings Group===================
              _buildSectionHeader("Profile Settings"),
              const SizedBox(height: 8),
              _buildGroupedCard([
                _buildAccountRow(
                  text: AppStrings.myProfile.tr,
                  icon: Assets.icons.profile.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.ownerProfile);
                  },
                ),
                _buildAccountRow(
                  text: AppStrings.shopProfile.tr,
                  icon: Assets.icons.editshop.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.shopProfile);
                  },
                ),
              ]),

              const SizedBox(height: 20),

              ///============================Security & Notifications Group===================
              _buildSectionHeader("Security & Notifications"),
              const SizedBox(height: 8),
              _buildGroupedCard([
                _buildAccountRow(
                  text: AppStrings.changePassword.tr,
                  icon: Assets.icons.key.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.changePasswordScreen);
                  },
                ),
                _buildAccountRow(
                  text: AppStrings.notification.tr,
                  icon: Assets.icons.notificationOff.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.notificationSettingsScreen);
                  },
                ),
                _buildAccountRow(
                  text: "Delete Account".tr,
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.warning),
                  isDanger: true,
                  onTap: () {
                    Get.toNamed(AppRoute.deleteAccount);
                  },
                ),
              ]),

              const SizedBox(height: 20),

              ///============================Feedback & Legal Group===================
              _buildSectionHeader("Feedback & Legal"),
              const SizedBox(height: 8),
              _buildGroupedCard([
                _buildAccountRow(
                  text: AppStrings.reviews.tr,
                  icon: Assets.icons.reviews.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.reviewScreen);
                  },
                ),
                _buildAccountRow(
                  text: AppStrings.terms.tr,
                  icon: Assets.icons.discount.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.termsScreen);
                  },
                ),
                _buildAccountRow(
                  text: AppStrings.privacyPolicy.tr,
                  icon: Assets.icons.privacy.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.privacyScreen);
                  },
                ),
                // imprint (Impressum) required by § 5 DDG
                _buildAccountRow(
                  text: "Imprint".tr,
                  icon: const Icon(
                    Icons.business_outlined,
                    color: AppColors.primaryColor,
                  ),
                  onTap: () {
                    Get.toNamed(AppRoute.imprintScreen);
                  },
                ),
              ]),

              const SizedBox(height: 20),

              ///============================Preferences Group===================
              _buildSectionHeader("Preferences"),
              const SizedBox(height: 8),
              _buildGroupedCard([
                _buildAccountRow(
                  text: AppStrings.language.tr,
                  icon: Assets.icons.language.svg(
                      colorFilter: const ColorFilter.mode(
                          AppColors.primaryColor, BlendMode.srcIn)),
                  onTap: () {
                    Get.toNamed(AppRoute.languageScreen);
                  },
                ),
              ]),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: CustomText(
          text: title.tr,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600]!,
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(children.length, (index) {
          if (index == children.length - 1) {
            return children[index];
          }
          return Column(
            children: [
              children[index],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child:
                    Divider(height: 1, thickness: 0.8, color: Colors.grey[200]),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildAccountRow({
    required String text,
    required Widget icon,
    required VoidCallback onTap,
    bool isDanger = false,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 16),
            Expanded(
              // maxLines: 2 with ellipsis and dedicated trailing padding prevents text collision with chevron
              child: CustomText(
                textAlign: TextAlign.start,
                text: text,
                fontSize: 15,
                fontWeight: FontWeight.w400,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                color: isDanger ? AppColors.warning : AppColors.black,
              ),
            ),
            if (showArrow) ...[
              // 12px horizontal buffer ensures menu text never collides with chevron
              const SizedBox(width: 12),
              Assets.icons.arrowRight.svg(
                colorFilter: ColorFilter.mode(
                  isDanger
                      ? AppColors.warning.withValues(alpha: 0.5)
                      : Colors.grey[400]!,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
