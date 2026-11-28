import 'package:carenes/app/controller/owner_complete_profile_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/screens/shop_owner_section/shop_inactive_screen/widgets/review_edit_notice_card.dart';
import 'package:carenes/app/screens/shop_owner_section/shop_inactive_screen/widgets/review_status_header.dart';
import 'package:carenes/app/screens/shop_owner_section/shop_inactive_screen/widgets/review_timeline_card.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

// main shop inactive / profile review screen informing owners about profile verification progress
class ShopInactiveScreen extends StatefulWidget {
  const ShopInactiveScreen({super.key});

  @override
  State<ShopInactiveScreen> createState() => _ShopInactiveScreenState();
}

class _ShopInactiveScreenState extends State<ShopInactiveScreen> {
  final ProfileController profileController = Get.put(ProfileController());
  final OwnerCompleteProfileController ownerCompleteProfileController =
      Get.put(OwnerCompleteProfileController());

  final RxBool isCheckingStatus = false.obs;

  // verifies latest account approval status from the backend
  Future<void> _checkStatus() async {
    isCheckingStatus.value = true;
    try {
      await profileController.getProfile();
      final profileData = profileController.profileData.value;
      if (profileData.status == null ||
          profileData.status!.toLowerCase() != "inactive") {
        // route approved shop owner into dashboard immediately
        toastMessage(message: "Your account is active!".tr);
        Get.offAllNamed(AppRoute.ownerHomeScreen);
      } else {
        // notify user that account review is still in progress
        toastMessage(message: AppStrings.stillReviewingProfile.tr);
      }
    } catch (e) {
      debugPrint("Error checking profile status: $e");
      toastMessage(
        message: "Failed to check status. Please try again.".tr,
      );
    } finally {
      isCheckingStatus.value = false;
    }
  }

  // displays confirmation dialog preventing accidental logout
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: CustomText(
          text: "Log Out".tr,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryDark,
        ),
        content: CustomText(
          text: "Are you sure you want to log out from this account?".tr,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.bodyGrayHigh,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: CustomText(
              text: "Cancel".tr,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.bodyGrayMedium,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              // Wipes all data from local storage directly to guarantee clean state before routing to sign in
              await SharePrefsHelper.clearAll(preserveLanguage: false);
              await ApiChecker.handleLogout(showMessage: false);
            },
            child: Text(
              "Log Out".tr,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        title: CustomText(
          text: AppStrings.accountStatus.tr,
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: AppColors.secondaryDark,
        ),
        actions: [
          IconButton(
            tooltip: "Log Out".tr,
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.warning,
            ),
            onPressed: () => _showLogoutDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _checkStatus,
          color: AppColors.primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Gap(16.h),

                // profile review completion headline and badge
                const ReviewStatusHeader(),
                Gap(24.h),

                // progress milestones timeline card
                const ReviewTimelineCard(),
                Gap(16.h),

                // note on editable details while review is active
                const ReviewEditNoticeCard(),
                Gap(32.h),

                // primary button checking if admin review is concluded
                Obx(() {
                  if (isCheckingStatus.value) {
                    return const Center(child: CustomLoader());
                  }
                  return CustomButton(
                    isRadius: true,
                    title: AppStrings.checkStatus.tr,
                    fillColor: AppColors.primaryColor,
                    textColor: AppColors.white,
                    onTap: _checkStatus,
                  );
                }),
                Gap(14.h),

                // secondary button opening shop profile editor for revisions
                CustomButton(
                  isRadius: true,
                  title: AppStrings.editShopProfile.tr,
                  fillColor: Colors.transparent,
                  textColor: AppColors.primaryColor,
                  borderColor: AppColors.primaryColor,
                  onTap: () async {
                    // allows owner to adjust photos, categories or address before final approval
                    await Get.toNamed(AppRoute.editShopProfile);
                    _checkStatus();
                  },
                ),
                Gap(20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
