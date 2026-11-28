import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/data/services/app_url.dart';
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

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,

        ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡My Profile Appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
        appBar: CustomAppBar(
          appBarContent: AppStrings.myProfile.tr,
          iconData: Icons.arrow_back,
          isIcon: true,
          onTap: () {
            Get.toNamed(AppRoute.userEditProfile);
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
                  var data = profileController.profileData.value;
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 72,
                                  backgroundColor:
                                      AppColors.primaryColor.withOpacity(0.1),
                                  child: CustomNetworkImage(
                                    boxShape: BoxShape.circle,
                                    imageUrl: profileController.profileData
                                            .value.profileImage!.isEmpty
                                        ? AppConstants.profileImage
                                        : "${ApiUrl.networkUrl}${profileController.profileData.value.profileImage ?? ""}",
                                    height: 136,
                                    width: 136,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              CustomText(
                                text:
                                    "${data.firstName ?? ""} ${data.lastName ?? ""}"
                                        .trim(),
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                                color: AppColors.black,
                              ),
                              const SizedBox(height: 4),
                              CustomText(
                                text: data.email ?? "",
                                fontWeight: FontWeight.w400,
                                fontSize: 14,
                                color: Colors.grey[600]!,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildProfileDetailRow(
                                  label: AppStrings.firstName.tr,
                                  value: data.firstName ?? ""),
                              const Divider(height: 1, thickness: 0.8),
                              _buildProfileDetailRow(
                                  label: AppStrings.lastName.tr,
                                  value: data.lastName ?? ""),
                              const Divider(height: 1, thickness: 0.8),
                              _buildProfileDetailRow(
                                  label: AppStrings.phoneNumber.tr,
                                  value: data.phoneNumber ?? ""),
                              const Divider(height: 1, thickness: 0.8),
                              _buildProfileDetailRow(
                                  label: AppStrings.country.tr,
                                  value: (data.country != null &&
                                          data.country!.trim().isNotEmpty)
                                      ? data.country!.trim().tr
                                      : "-"),
                              const Divider(height: 1, thickness: 0.8),
                              _buildProfileDetailRow(
                                  label: AppStrings.gender.tr,
                                  value: (data.gender != null &&
                                          data.gender!.trim().isNotEmpty)
                                      ? data.gender!.trim().tr
                                      : "-"),
                              const Divider(height: 1, thickness: 0.8),
                              _buildProfileDetailRow(
                                  label: AppStrings.age.tr,
                                  value: (data.age != null && data.age!.isNotEmpty)
                                      ? data.age!
                                      : "-"),
                              const Divider(height: 1, thickness: 0.8),
                              _buildProfileDetailRow(
                                  label: AppStrings.address.tr,
                                  value: (data.address != null &&
                                          data.address!.isNotEmpty)
                                      ? data.address!
                                      : "-"),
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
              maxLines: 4,
              text: value.isEmpty ? "-" : value,
              fontWeight: FontWeight.w500,
              fontSize: 15,
              color: AppColors.secondaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
