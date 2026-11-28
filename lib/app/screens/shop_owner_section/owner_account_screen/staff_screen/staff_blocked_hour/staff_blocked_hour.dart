import 'package:carenes/app/controller/owner_controller/staff_business_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/day_schedule_card/day_schedule_card.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StaffBlockedHour extends StatelessWidget {
  StaffBlockedHour({super.key});

  final StaffBusinessController businessController =
      Get.find<StaffBusinessController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,

        ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡blockedHours Appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
        appBar: CustomAppBar(
          appBarContent: AppStrings.blockedHours.tr,
          iconData: Icons.arrow_back,
        ),
        body: Obx(() {
          if (businessController.rxRequestStatus.value == Status.loading) {
            return const Center(
                child: CustomLoader()); // Show loader during initial load
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: RefreshIndicator(
              onRefresh: () async {
                businessController.rxRequestStatus.value =
                    Status.loading; // Show loader while refreshing
                await businessController.initializeBusinessHours();
              },
              child: Obx(() {
                switch (businessController.rxRequestStatus.value) {
                  case Status.internetError:
                    return NoInternetScreen(
                      onTap: () {
                        businessController.initializeBusinessHours();
                      },
                    );

                  case Status.error:
                    return GeneralErrorScreen(
                      onTap: () {
                        businessController.initializeBusinessHours();
                      },
                    );

                  case Status.completed:
                    return ListView.builder(
                      itemCount: businessController.businessHourList.length,
                      itemBuilder: (context, index) {
                        var data = businessController.businessHourList[index];
                        bool hasBlockedHours = data.blockHours != null &&
                            data.blockHours!.isNotEmpty;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: DayScheduleCard(
                            day: data.day ?? "",
                            timeRange: hasBlockedHours
                                ? "${data.blockHours!.length} ${(data.blockHours!.length > 1 ? 'Blocked Slots' : 'Blocked Slot').tr}"
                                : "No Blocked Hours".tr,
                            onEditTap: () {
                              Get.toNamed(
                                AppRoute.staffEditBlockedHour,
                                arguments: [
                                  data.day ?? "",
                                  data.entityId ?? "",
                                  hasBlockedHours
                                      ? data.blockHours!.length.toString()
                                      : "0",
                                  hasBlockedHours
                                      ? data.blockHours![0].id ?? ""
                                      : null,
                                ],
                              );
                            },
                            isChecked: false,
                          ),
                        );
                      },
                    );

                  default:
                    return const SizedBox(); // Fallback for unexpected status
                }
              }),
            ),
          );
        }),
      );
  }
}
