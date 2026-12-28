import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/nav_bar/nav_bar.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  // dedicated scroll controller to guarantee explicit viewport positioning and desktop pointer scroll routing
  final ScrollController _scrollController = ScrollController();
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

  // initialize profile data on initial screen mount
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileController.getProfile();
    });
  }

  // dispose scroll controller to prevent memory leaks
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // build user account screen with responsive layout and mouse-wheel scrolling
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.white,

      ///=========================account===================
      appBar: CustomAppBar(
          appBarContent: AppStrings.account.tr, iconData: Icons.arrow_back),
      bottomNavigationBar: const NavBar(
        currentIndex: 3,
      ),
      // bottom: false ensures profile options scroll completely under the translucent navigation bar
      body: SafeArea(
        bottom: false,
        // pull-to-refresh allows customers to reload their profile info and preferences
        child: RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: () async {
            await profileController.getProfile();
          },
          // desktop pointer listener resolves mouse wheel and trackpad scroll signals cleanly on macos
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerSignal: (PointerSignalEvent event) {
              if (event is PointerScrollEvent) {
                GestureBinding.instance.pointerSignalResolver.register(
                  event,
                  (PointerSignalEvent resolvedEvent) {
                    if (resolvedEvent is PointerScrollEvent &&
                        _scrollController.hasClients) {
                      final double delta = resolvedEvent.scrollDelta.dy;
                      if (delta != 0.0) {
                        final double target = (_scrollController.offset + delta)
                            .clamp(
                              _scrollController.position.minScrollExtent,
                              _scrollController.position.maxScrollExtent,
                            );
                        _scrollController.jumpTo(target);
                      }
                    }
                  },
                );
              }
            },
            child: Scrollbar(
              controller: _scrollController,
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                children: [
                  const SizedBox(height: 16),
                  Obx(() {
                    switch (profileController.rxRequestStatus.value) {
                      case Status.loading:
                        return const CustomLoader(); // Show loading indicator

                      case Status.internetError:
                        return CustomText(
                          text: AppStrings.internetError.tr,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        );

                      case Status.error:
                        return CustomText(
                          text: AppStrings.serverError.tr,
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        );

                      case Status.completed:
                        final data = profileController.profileData.value;
                        final fullName =
                            "${data.firstName ?? ""} ${data.lastName ?? ""}"
                                .trim();
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 36,
                                  backgroundColor: AppColors.primaryColor
                                      .withValues(alpha: 0.1),
                                  child: CustomNetworkImage(
                                    boxShape: BoxShape.circle,
                                    imageUrl: data.profileImage?.isNotEmpty ==
                                            true
                                        ? "${ApiUrl.networkUrl}${data.profileImage!}"
                                        : AppConstants.profileImage,
                                    height: 68,
                                    width: 68,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: fullName.isEmpty
                                          ? "Unknown Name"
                                          : fullName,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                      color: AppColors.black,
                                    ),
                                    const SizedBox(height: 4),
                                    // long e-mail addresses stay on one line with an ellipsis
                                    CustomText(
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      text: data.email ?? "",
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      color: Colors.grey[600]!,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                    }
                  }),

                  const SizedBox(height: 24),

                  ///============================Account Settings Group===================
                  _buildSectionHeader("Account Settings"),
                  const SizedBox(height: 8),
                  _buildGroupedCard([
                    _buildAccountRow(
                      text: AppStrings.profile.tr,
                      icon: Assets.icons.profile.svg(
                          colorFilter: const ColorFilter.mode(
                              AppColors.primaryColor, BlendMode.srcIn)),
                      onTap: () {
                        Get.toNamed(AppRoute.profileScreen);
                      },
                    ),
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
                      text: AppStrings.charts.tr,
                      icon: Assets.icons.chart.svg(
                          colorFilter: const ColorFilter.mode(
                              AppColors.primaryColor, BlendMode.srcIn)),
                      onTap: () {
                        Get.toNamed(AppRoute.chartsScreen);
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

                  const SizedBox(height: 20),

                  ///============================Support & Info Group===================
                  _buildSectionHeader("Support & Info"),
                  const SizedBox(height: 8),
                  _buildGroupedCard([
                    _buildAccountRow(
                      text: AppStrings.termsAndConditions.tr,
                      icon: Assets.icons.terms.svg(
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

                  ///============================Danger & Sign Out Group===================
                  _buildSectionHeader("Actions"),
                  const SizedBox(height: 8),
                  _buildGroupedCard([
                    // L-06 (Art. 15/20 GDPR): all account data as JSON by e-mail
                    _buildAccountRow(
                      text: "Export my data".tr,
                      icon: const Icon(Icons.download_outlined,
                          color: AppColors.primaryColor),
                      onTap: () => Get.find<AuthController>().exportMyData(),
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
                    _buildAccountRow(
                      text: AppStrings.signOut.tr,
                      icon: Assets.icons.signOut.svg(
                          colorFilter: const ColorFilter.mode(
                              AppColors.warning, BlendMode.srcIn)),
                      isDanger: true,
                      showArrow: false,
                      onTap: () async {
                        // Performs complete storage wipe, resets in-memory tokens, sockets, and routes to signIn
                        await ApiChecker.handleLogout(showMessage: false);
                      },
                    ),
                  ]),
                  // 120.h bottom padding ensures the last action (Sign Out / Abmelden) can be scrolled completely above the floating navigation bar
                  SizedBox(height: 120.h),
                ],
              ),
            ),
          ),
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
