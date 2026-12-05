import 'package:carenes/app/global/widgets/pending_request/pending_request_panel.dart';
import 'package:carenes/app/controller/user_controller/notification_controller.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class NotificationScreen extends StatelessWidget {
  NotificationScreen({super.key});

  final NotificationController controller = Get.find<NotificationController>();
  final RxString loadingItemId = ''.obs;
  final RxString rescheduleLoading = ''.obs;
  final RxString rejectLoadingItemId = ''.obs;
  final RxString rescheduleReject = ''.obs;

  String _requestStatusLabel(String status) {
    switch (status) {
      case 'accepted':
        return 'Accepted'.tr;
      case 'declined':
        return 'Declined'.tr;
      case 'withdrawn':
        return 'Withdrawn'.tr;
      default:
        return 'Expired'.tr;
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getNotification();
    });
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.notification.tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        switch (controller.rxRequestStatus.value) {
          case Status.loading:
            return const CustomLoader();

          case Status.internetError:
            return NoInternetScreen(onTap: () {
              controller.getNotification();
            });

          case Status.error:
            return GeneralErrorScreen(
              onTap: () {
                controller.getNotification();
              },
            );

          case Status.completed:
            final notifications =
                controller.notificationData.value.result ?? [];

            if (notifications.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  await controller.getNotification();
                },
                child: ListView(
                  children: [
                    SizedBox(height: Get.height * 0.3),
                    Center(
                      child: CustomText(
                        text: AppStrings.noNotificationsFound.tr,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                await controller.getNotification();
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: GestureDetector(
                      onTap: () {
                        controller.seeNotification();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Icon(
                            Icons.done_all,
                            size: 18,
                            color: AppColors.primaryColor,
                          ),
                          const SizedBox(width: 6),
                          CustomText(
                            text: 'Mark all as read'.tr,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: controller.isMoreLoading.value
                          ? notifications.length + 1
                          : notifications.length,
                      separatorBuilder: (context, index) => const Divider(
                        height: 24,
                        thickness: 0.8,
                        color: AppColors.gray10,
                      ),
                      itemBuilder: (context, index) {
                        if (index == notifications.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.primaryColor),
                                ),
                              ),
                            ),
                          );
                        }
                        final data = notifications[index];

                        return GestureDetector(
 behavior: HitTestBehavior.opaque,
 onTap: () => controller.openNotification(data),
 child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: Assets.icons.notification.svg(
                                colorFilter: const ColorFilter.mode(
                                  AppColors.primaryColor,
                                  BlendMode.srcIn,
                                ),
                                height: 20.h,
                                width: 20.w,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: CustomText(
                                          textAlign: TextAlign.start,
                                          maxLines: 2,
                                          text: data.title.toString().tr,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.black,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      CustomText(
                                        text: DateConverter.formatDate(
                                            data.createdAt.toString()),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.grey[500]!,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  CustomText(
                                    textAlign: TextAlign.start,
                                    maxLines: 5,
                                    text: _formatNotificationMessage(
                                        data.message ?? ""),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey[700]!,
                                  ),
                                  if (data.requestStatus != null &&
                                      data.requestStatus!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    CustomText(
                                      text: _requestStatusLabel(
                                          data.requestStatus!),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[600]!,
                                    ),
                                    if (data.requestStatus == 'declined' &&
                                        (data.declineReason ?? '')
                                            .trim()
                                            .isNotEmpty)
                                      CustomText(
                                        text:
                                            "${'Reason'.tr}: ${data.declineReason!.trim()}",
                                        fontSize: 12,
                                        maxLines: 4,
                                        textAlign: TextAlign.start,
                                        color: Colors.grey[600]!,
                                      ),
                                  ] else if ((data.type ==
                                              'BOOKING_CANCEL_REQUESTED' ||
                                          data.type ==
                                              'BOOKING_RESCHEDULE_REQUESTED') &&
                                      data.actionable == false) ...[
                                    const SizedBox(height: 8),
                                    CustomText(
                                      text: 'Expired'.tr,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[500]!,
                                    ),
                                  ] else if (data.type ==
                                      'BOOKING_CANCEL_REQUESTED') ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Obx(() {
                                            bool isLoading =
                                                rejectLoadingItemId.value ==
                                                    data.id;
                                            return isLoading
                                                ? const SizedBox(
                                                    height: 36,
                                                    child: Center(
                                                      child: SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor:
                                                              AlwaysStoppedAnimation<
                                                                      Color>(
                                                                  Colors
                                                                      .redAccent),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox(
                                                    height: 36,
                                                    child: OutlinedButton(
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        foregroundColor:
                                                            Colors.redAccent,
                                                        side: const BorderSide(
                                                            color: Colors
                                                                .redAccent),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 4),
                                                      ),
                                                      onPressed: () async {
                                                        final reason =
                                                            await showDialog<
                                                                String>(
                                                          context: context,
                                                          builder: (_) =>
                                                              const DeclineReasonDialog(),
                                                        );
                                                        if (reason == null) {
                                                          return;
                                                        }
                                                        rejectLoadingItemId
                                                                .value =
                                                            data.id ?? '';
                                                        await controller
                                                            .acceptBooking(
                                                          id: data.id ?? "",
                                                          status: 'reject',
                                                          bookingId:
                                                              data.bookingId,
                                                          reason: reason,
                                                        );
                                                        rejectLoadingItemId
                                                            .value = '';
                                                        controller
                                                            .getNotification();
                                                      },
                                                      child: Text(
                                                        'Reject'.tr,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                    ),
                                                  );
                                          }),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Obx(() {
                                            bool isLoading =
                                                loadingItemId.value == data.id;
                                            return isLoading
                                                ? const SizedBox(
                                                    height: 36,
                                                    child: Center(
                                                      child: SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor:
                                                              AlwaysStoppedAnimation<
                                                                      Color>(
                                                                  AppColors
                                                                      .primaryColor),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox(
                                                    height: 36,
                                                    child: ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .primaryColor,
                                                        foregroundColor:
                                                            Colors.white,
                                                        elevation: 0,
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 4),
                                                      ),
                                                      onPressed: () async {
                                                        loadingItemId.value =
                                                            data.id ?? '';
                                                        await controller
                                                            .acceptBooking(
                                                          id: data.id ?? "",
                                                          status: 'accept',
                                                        );
                                                        loadingItemId.value =
                                                            '';
                                                        controller
                                                            .getNotification();
                                                      },
                                                      child: Text(
                                                        'Accept'.tr,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                    ),
                                                  );
                                          }),
                                        ),
                                      ],
                                    ),
                                  ] else if (data.type ==
                                      'BOOKING_RESCHEDULE_REQUESTED') ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Obx(() {
                                            bool isLoading =
                                                rescheduleReject.value ==
                                                    data.id;
                                            return isLoading
                                                ? const SizedBox(
                                                    height: 36,
                                                    child: Center(
                                                      child: SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor:
                                                              AlwaysStoppedAnimation<
                                                                      Color>(
                                                                  Colors
                                                                      .redAccent),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox(
                                                    height: 36,
                                                    child: OutlinedButton(
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        foregroundColor:
                                                            Colors.redAccent,
                                                        side: const BorderSide(
                                                            color: Colors
                                                                .redAccent),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 4),
                                                      ),
                                                      onPressed: () async {
                                                        final reason =
                                                            await showDialog<
                                                                String>(
                                                          context: context,
                                                          builder: (_) =>
                                                              const DeclineReasonDialog(),
                                                        );
                                                        if (reason == null) {
                                                          return;
                                                        }
                                                        rescheduleReject.value =
                                                            data.id ?? '';
                                                        await controller
                                                            .rescheduleAc(
                                                          id: data.id ?? "",
                                                          status: 'reject',
                                                          bookingId:
                                                              data.bookingId,
                                                          reason: reason,
                                                        );
                                                        rescheduleReject.value =
                                                            '';
                                                        controller
                                                            .getNotification();
                                                      },
                                                      child: Text(
                                                        'Reject'.tr,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                    ),
                                                  );
                                          }),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Obx(() {
                                            bool isLoading =
                                                rescheduleLoading.value ==
                                                    data.id;
                                            return isLoading
                                                ? const SizedBox(
                                                    height: 36,
                                                    child: Center(
                                                      child: SizedBox(
                                                        height: 20,
                                                        width: 20,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor:
                                                              AlwaysStoppedAnimation<
                                                                      Color>(
                                                                  AppColors
                                                                      .primaryColor),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox(
                                                    height: 36,
                                                    child: ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .primaryColor,
                                                        foregroundColor:
                                                            Colors.white,
                                                        elevation: 0,
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 4),
                                                      ),
                                                      onPressed: () async {
                                                        rescheduleLoading
                                                                .value =
                                                            data.id ?? '';
                                                        await controller
                                                            .rescheduleAc(
                                                          id: data.id ?? "",
                                                          status: 'accept',
                                                        );
                                                        rescheduleLoading
                                                            .value = '';
                                                        controller
                                                            .getNotification();
                                                      },
                                                      child: Text(
                                                        'Accept'.tr,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                    ),
                                                  );
                                          }),
                                        ),
                                      ],
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          ],
                        ));
                      },
                    ),
                  ),
                ],
              ),
            );
        }
      }),
    );
  }

  // normalizes backend notification text and localizes dynamic or ungrammatical server messages
  String _formatNotificationMessage(String message) {
    final String trimmed = message.trim();
    if (trimmed.isEmpty) return "";

    // fix grammar and localize shop approval notification sent by the backend
    final RegExp approvalRegex = RegExp(
      r'congratulations.*admin\s+approved\s+your\s+shop.*connect\s+your\s+bank\s+information.*receive\s+payments',
      caseSensitive: false,
    );
    if (approvalRegex.hasMatch(trimmed)) {
      return "Congratulations admin approved your shop.Please connect your bank information for receive payments"
          .tr;
    }

    if (Get.locale?.languageCode != 'de') {
      return trimmed.tr;
    }

    final regex = RegExp(
      r'^(.*?)\s+(?:requesting to reschedule|requests to reschedule)\s+the booking on\s+(\d{1,2})[\/\.](\d{1,2})[\/\.](\d{2,4})\s+at\s+([\d:]+\s*(?:am|pm)?)\.?',
      caseSensitive: false,
    );
    final match = regex.firstMatch(trimmed);
    if (match != null) {
      final salon = match.group(1);
      final day = match.group(2)!.padLeft(2, '0');
      final month = match.group(3)!.padLeft(2, '0');
      String year = match.group(4)!;
      if (year.length == 2) year = '20$year';
      final time = DateConverter.convertTo24Hour(match.group(5)!);
      return "$salon bittet um eine Umbuchung des Termins am $day.$month.$year um $time Uhr.";
    }
    return trimmed.tr;
  }
}
