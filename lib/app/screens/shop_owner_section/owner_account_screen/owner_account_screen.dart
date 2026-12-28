import 'package:carenes/app/controller/owner_controller/owner_payment_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/owner_nav_bar/owner_nav_bar.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/transaction_screen/pay_on_shop_log_setting.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';

class OwnerAccountScreen extends StatefulWidget {
  const OwnerAccountScreen({super.key});

  @override
  State<OwnerAccountScreen> createState() => _OwnerAccountScreenState();
}

class _OwnerAccountScreenState extends State<OwnerAccountScreen> {
  // dedicated scroll controller to guarantee explicit viewport positioning and desktop pointer scroll routing
  final ScrollController _scrollController = ScrollController();
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);
  final OwnerPaymentController paymentController =
      Get.isRegistered<OwnerPaymentController>()
          ? Get.find<OwnerPaymentController>()
          : Get.put(OwnerPaymentController());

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

  // build owner account screen with responsive layout and mouse-wheel scrolling
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
          appBarContent: AppStrings.account.tr, iconData: Icons.arrow_back),
      bottomNavigationBar: const OwnerNavBar(
        currentIndex: 3,
      ),
      // bottom: false ensures profile sections scroll under the floating blurred navigation bar
      body: SafeArea(
        bottom: false,
        // pull-to-refresh allows owners to dynamically refresh their profile, shop metrics, and configuration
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
                        final double target =
                            (_scrollController.offset + delta).clamp(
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
                                        color: Colors.black
                                            .withValues(alpha: 0.05),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                    _buildSectionHeader("Account"),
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
                        text: AppStrings.reviews.tr,
                        icon: Assets.icons.reviews.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.reviewScreen);
                        },
                      ),
                      // stripe connection row displays current status and triggers onboarding or info dialog
                      _buildStripeAccountRow(),
                    ]),

                    const SizedBox(height: 20),

                    ///============================Shop Management Group===================
                    _buildSectionHeader("Shop Management"),
                    const SizedBox(height: 8),
                    _buildGroupedCard([
                      _buildAccountRow(
                        text: AppStrings.shopProfile.tr,
                        icon: Assets.icons.profile.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.shopProfile);
                        },
                      ),
                      _buildAccountRow(
                        text: AppStrings.businessHours.tr,
                        icon: const Icon(Icons.access_time_outlined,
                            color: AppColors.primaryColor, size: 20),
                        onTap: () {
                          Get.toNamed(AppRoute.businessHours);
                        },
                      ),
                      _buildAccountRow(
                        text: AppStrings.selfBooking.tr,
                        icon: Assets.icons.self.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.barberShopScreen);
                        },
                      ),
                      _buildAccountRow(
                        text: AppStrings.services.tr,
                        icon: Assets.icons.service.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.serviceScreen);
                        },
                      ),
                      _buildAccountRow(
                        text: AppStrings.staff.tr,
                        icon: Assets.icons.staff.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.staffScreen);
                        },
                      ),
                      _buildAccountRow(
                        text: AppStrings.discounts.tr,
                        icon: Assets.icons.discount.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.discountScreen);
                        },
                      ),
                    ]),

                    const SizedBox(height: 20),

                    ///============================Financials Group===================
                    _buildSectionHeader("Financials"),
                    const SizedBox(height: 8),
                    _buildGroupedCard([
                      _buildAccountRow(
                        text: AppStrings.transactionLog.tr,
                        icon: Assets.icons.transaction.svg(
                            colorFilter: const ColorFilter.mode(
                                AppColors.primaryColor, BlendMode.srcIn)),
                        onTap: () {
                          Get.toNamed(AppRoute.transactionScreen);
                        },
                      ),
                      const PayOnShopLogSetting(),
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
                        text: AppStrings.terms.tr,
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
                      _buildAccountRow(
                        text: "Imprint".tr,
                        icon: const Icon(Icons.business_outlined, color: AppColors.primaryColor),
                        onTap: () {
                          Get.toNamed(AppRoute.imprintScreen);
                        },
                      ),
                    ]),

                    const SizedBox(height: 20),

                    ///============================Actions Group===================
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
            color: Colors.black.withValues(alpha: 0.02),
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
    Widget? trailing,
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
            if (trailing != null) ...[
              // 12px horizontal buffer ensures menu text never collides with trailing badge
              const SizedBox(width: 12),
              trailing,
            ] else if (showArrow) ...[
              // 12px horizontal buffer ensures long menu entries (e.g. Details zur Zahlung im Geschäft) never collide with chevron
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

  // stripe connection row toggles between connect flow and already-connected dialog based on isStripeConnected
  Widget _buildStripeAccountRow() {
    return Obx(() {
      final bool isConnected =
          profileController.profileData.value.isStripeConnected == true;
      final bool isConnecting = paymentController.isStripe.value;

      return _buildAccountRow(
        text: AppStrings.stripeConnection.tr,
        icon: const Icon(
          Icons.credit_card_rounded,
          color: AppColors.primaryColor,
          size: 20,
        ),
        trailing: isConnecting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isConnected
                      ? Colors.green.withValues(alpha: 0.1)
                      : AppColors.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isConnected
                        ? Colors.green.withValues(alpha: 0.3)
                        : AppColors.primaryColor.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isConnected
                          ? Icons.check_circle_rounded
                          : Icons.link_rounded,
                      size: 13,
                      color:
                          isConnected ? Colors.green : AppColors.primaryColor,
                    ),
                    const SizedBox(width: 4),
                    CustomText(
                      text: isConnected ? "Connected".tr : "Connect Now".tr,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          isConnected ? Colors.green : AppColors.primaryColor,
                    ),
                  ],
                ),
              ),
        onTap: () {
          // If already connected, show informative confirmation dialog instead of re-triggering Stripe onboarding
          if (isConnected) {
            _showStripeAlreadyConnectedDialog();
          } else {
            // Trigger Stripe OAuth onboarding flow via OwnerPaymentController
            paymentController.ownerStripeConnect();
          }
        },
      );
    });
  }

  // shows a confirmation dialog informing the shop owner that their stripe payout account is already connected
  void _showStripeAlreadyConnectedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 16),
                CustomText(
                  text: AppStrings.stripeConnected.tr,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
                const SizedBox(height: 8),
                CustomText(
                  text: AppStrings.stripeAlreadyConnectedMsg.tr,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey[700]!,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  title: "OK".tr,
                  isRadius: true,
                  onTap: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
