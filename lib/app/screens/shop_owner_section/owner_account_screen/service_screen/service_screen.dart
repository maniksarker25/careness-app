import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/service_screen/inner_widgets/category_service_section.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  final OwnerServiceController ownerServiceController =
      Get.find<OwnerServiceController>();

  @override
  void initState() {
    super.initState();
    ownerServiceController.rxRequestStatus.value = Status.loading;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ownerServiceController.getMyService();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
        appBar: CustomAppBar(
          appBarContent: AppStrings.services.tr,
          iconData: Icons.arrow_back,
          onBackTap: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Get.offAllNamed(AppRoute.ownerHomeScreen);
            }
          },
        ),
        // pull-to-refresh synchronizes services and categories with backend
        body: RefreshIndicator(
          color: AppColors.primaryColor,
          onRefresh: () async {
            await ownerServiceController.getMyService();
          },
          child: Obx(() {
            switch (ownerServiceController.rxRequestStatus.value) {
              case Status.loading:
                return const CustomLoader();

              case Status.internetError:
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500.h,
                    child: NoInternetScreen(onTap: () {
                      ownerServiceController.getMyService();
                    }),
                  ),
                );

              case Status.error:
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: 500.h,
                    child: Center(
                      child: GestureDetector(
                        onTap: () {
                          ownerServiceController.getMyService();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: CustomText(
                            text:
                                "You do not have proper access rights right now. Please contact the administrator."
                                    .tr,
                            maxLines: 5,
                            textAlign: TextAlign.center,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                            color: AppColors.bodyGrayHigh,
                          ),
                        ),
                      ),
                    ),
                  ),
                );

              case Status.completed:
                return ownerServiceController.myServiceList.isEmpty
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: 480.h,
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: const BoxDecoration(
                                  color: AppColors.chatBg,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.room_service_outlined,
                                  size: 64,
                                  color: AppColors.bodyGrayMedium,
                                ),
                              ),
                              const Gap(24),
                              // heading allows multi-line wrapping with visible overflow so long German text is never truncated
                              CustomText(
                                text: "No Services Found".tr,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.black,
                                maxLines: 2,
                                overflow: TextOverflow.visible,
                                textAlign: TextAlign.center,
                              ),
                              const Gap(10),
                              // body instruction text in German with ample line capacity to prevent clipping on small displays
                              CustomText(
                                text:
                                    "You haven't added any categories or services yet. Create a category first, then add services to populate your booking menu."
                                        .tr,
                                fontSize: 14,
                                maxLines: 5,
                                overflow: TextOverflow.visible,
                                textAlign: TextAlign.center,
                                color: AppColors.bodyGrayHigh,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: ownerServiceController.myServiceList.length,
                        itemBuilder: (context, index) {
                          final category =
                              ownerServiceController.myServiceList[index];
                          return CategorySection(category: category);
                        },
                      );
            }
          }),
        ),
        floatingActionButton: SafeArea(
          child: FloatingActionButton(
            onPressed: () => _showAddBottomSheet(context),
            backgroundColor: AppColors.primaryColor,
            child: const Icon(Icons.add, color: AppColors.white),
          ),
        ),
      );
  }

  /// Show beautiful Bottom Sheet for choosing Category or Service
  void _showAddBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.gray10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const Gap(20),
                CustomText(
                  text: AppStrings.whatWouldYouLikeToAdd.tr,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.black,
                ),
                const Gap(16),
                // Option 1: Add New Category
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Get.toNamed(AppRoute.addCategory);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(color: AppColors.gray10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.category_outlined,
                            color: AppColors.primaryColor,
                            size: 24,
                          ),
                        ),
                        const Gap(16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: AppStrings.newCategory.tr,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              const Gap(4),
                              // explanatory description in localized language, allowing up to 3 lines without clipping
                              CustomText(
                                text: AppStrings
                                    .createGroupToOrganizeServices.tr,
                                fontSize: 12,
                                color: AppColors.bodyGrayMedium,
                                maxLines: 3,
                                overflow: TextOverflow.visible,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.bodyGrayMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(12),
                // Option 2: Add New Service
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Get.toNamed(AppRoute.addService);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(color: AppColors.gray10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_task_outlined,
                            color: AppColors.primaryColor,
                            size: 24,
                          ),
                        ),
                        const Gap(16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: AppStrings.newService.tr,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              const Gap(4),
                              // explanatory description in localized language, allowing up to 3 lines without clipping
                              CustomText(
                                text: AppStrings
                                    .addServiceOptionForClientsToBook.tr,
                                fontSize: 12,
                                color: AppColors.bodyGrayMedium,
                                maxLines: 3,
                                overflow: TextOverflow.visible,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.bodyGrayMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(16),
              ],
            ),
          ),
        );
      },
    );
  }
}
