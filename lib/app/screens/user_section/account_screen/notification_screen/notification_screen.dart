import 'package:carenes/app/data/models/notification_model.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Notification list shared by customers and shop owners.
class NotificationScreen extends StatelessWidget {
  NotificationScreen({super.key});

  final NotificationController controller = Get.find<NotificationController>();

  /// "<notificationId>:<action>" of the request answer currently in flight.
  final RxString busyKey = ''.obs;

  static const Color _pageBg = Color(0xffF6F7F7);
  static const Color _border = Color(0xffEAECEC);
  static const Color _success = Color(0xff1E8E5A);
  static const Color _danger = Color(0xffD93838);
  static const Color _amber = Color(0xffD98A00);
  static const Color _blue = Color(0xff2F6FDB);
  static const Color _muted = Color(0xff8A9091);

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getNotification();
    });
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: CustomAppBar(
        appBarContent: AppStrings.notification.tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        switch (controller.rxRequestStatus.value) {
          case Status.loading:
            return const CustomLoader();
          case Status.internetError:
            return NoInternetScreen(onTap: controller.getNotification);
          case Status.error:
            return GeneralErrorScreen(onTap: controller.getNotification);
          case Status.completed:
            final notifications =
                controller.notificationData.value.result ?? [];
            return RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: () async => controller.getNotification(),
              child: notifications.isEmpty
                  ? _emptyState()
                  : _list(context, notifications),
            );
        }
      }),
    );
  }

  // ---------------------------------------------------------------- list

  Widget _list(BuildContext context, List<Result> notifications) {
    final int unread = notifications.where((n) => n.seen == false).length;

    // flatten into section headers + items
    final List<Object> rows = [];
    String? lastSection;
    for (final n in notifications) {
      final section = _sectionLabel(n.createdAt);
      if (section != lastSection) {
        rows.add(section);
        lastSection = section;
      }
      rows.add(n);
    }
    final bool loadingMore = controller.isMoreLoading.value;

    return ListView.builder(
      controller: controller.scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      itemCount: rows.length + 1 + (loadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == 0) return _summaryBar(unread);
        final i = index - 1;
        if (i >= rows.length) return _loadMoreIndicator();
        final row = rows[i];
        if (row is String) return _sectionHeader(row);
        return _NotificationCard(
          data: row as Result,
          visual: _visualFor(row.type),
          timeLabel: _timeLabel(row.createdAt),
          message: _formatNotificationMessage(row.message ?? ''),
          footer: _footer(context, row),
          onTap: () => controller.openNotification(row),
        );
      },
    );
  }

  Widget _summaryBar(int unread) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, bottom: 4.h),
      child: Row(
        children: [
          Expanded(
            child: CustomText(
              textAlign: TextAlign.start,
              text: unread > 0
                  ? '@count unread'.trParams({'count': '$unread'})
                  : "You're all caught up".tr,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _muted,
            ),
          ),
          if (unread > 0)
            Obx(() => _PillButton(
                  icon: Icons.done_all_rounded,
                  label: 'Mark all as read'.tr,
                  loading: controller.isSeen.value,
                  onTap: controller.seeNotification,
                )),
        ],
      ),
    );
  }

  Widget _sectionHeader(String label) {
    return Padding(
      padding: EdgeInsets.only(top: 18.h, bottom: 10.h, left: 2.w),
      child: CustomText(
        textAlign: TextAlign.start,
        text: label.toUpperCase(),
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: _muted,
      ),
    );
  }

  Widget _loadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: const Center(
        child: SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 40.w),
      children: [
        SizedBox(height: Get.height * 0.2),
        Center(
          child: Container(
            height: 96.r,
            width: 96.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 44.r,
              color: AppColors.primaryColor,
            ),
          ),
        ),
        SizedBox(height: 24.h),
        CustomText(
          text: "You're all caught up".tr,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.black,
        ),
        SizedBox(height: 8.h),
        CustomText(
          text: 'New updates about your appointments will appear here.'.tr,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: _muted,
          maxLines: 3,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- footer (status / actions)

  Widget? _footer(BuildContext context, Result data) {
    final status = data.requestStatus;
    if (status != null && status.isNotEmpty) {
      final reason = (data.declineReason ?? '').trim();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusChip(
            label: _requestStatusLabel(status),
            color: _requestStatusColor(status),
            icon: _requestStatusIcon(status),
          ),
          if (status == 'declined' && reason.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: _pageBg,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: "${'Reason'.tr}: ",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: reason),
                ]),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5.w,
                  color: AppColors.secondaryDark,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ],
      );
    }

    final bool isCancel = data.type == 'BOOKING_CANCEL_REQUESTED';
    final bool isReschedule = data.type == 'BOOKING_RESCHEDULE_REQUESTED';
    if (!isCancel && !isReschedule) return null;

    if (data.actionable == false) {
      return _StatusChip(
        label: 'Expired'.tr,
        color: _muted,
        icon: Icons.schedule_rounded,
      );
    }

    final String id = data.id ?? '';
    return Obx(() {
      final bool busy = busyKey.value.startsWith('$id:');
      return Row(
        children: [
          Expanded(
            child: _ActionButton(
              label: 'Reject'.tr,
              primary: false,
              loading: busyKey.value == '$id:reject',
              disabled: busy,
              onTap: () => _answer(context, data, accept: false),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: _ActionButton(
              label: 'Accept'.tr,
              primary: true,
              loading: busyKey.value == '$id:accept',
              disabled: busy,
              onTap: () => _answer(context, data, accept: true),
            ),
          ),
        ],
      );
    });
  }

  Future<void> _answer(BuildContext context, Result data,
      {required bool accept}) async {
    final String id = data.id ?? '';
    String? reason;
    if (!accept) {
      reason = await showDialog<String>(
        context: context,
        builder: (_) => const DeclineReasonDialog(),
      );
      if (reason == null) return;
    }
    busyKey.value = '$id:${accept ? 'accept' : 'reject'}';
    final status = accept ? 'accept' : 'reject';
    if (data.type == 'BOOKING_CANCEL_REQUESTED') {
      await controller.acceptBooking(
        id: id,
        status: status,
        bookingId: accept ? null : data.bookingId,
        reason: reason,
      );
    } else {
      await controller.rescheduleAc(
        id: id,
        status: status,
        bookingId: accept ? null : data.bookingId,
        reason: reason,
      );
    }
    busyKey.value = '';
    controller.getNotification();
  }

  // ---------------------------------------------------------------- helpers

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

  Color _requestStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return _success;
      case 'declined':
        return _danger;
      default:
        return _muted;
    }
  }

  IconData _requestStatusIcon(String status) {
    switch (status) {
      case 'accepted':
        return Icons.check_circle_rounded;
      case 'declined':
        return Icons.cancel_rounded;
      case 'withdrawn':
        return Icons.undo_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  /// Icon + accent colour by notification type (falls back to the bell).
  _Visual _visualFor(String? rawType) {
    final t = (rawType ?? '').toUpperCase();
    if (t.contains('FAILED') ||
        t.contains('REVERSED') ||
        t.contains('DISPUTE') ||
        t.contains('ATTENTION')) {
      return const _Visual(Icons.error_outline_rounded, _danger);
    }
    if (t.contains('CANCEL')) {
      return const _Visual(Icons.event_busy_rounded, _danger);
    }
    if (t.contains('RESCHEDULE')) {
      return const _Visual(Icons.update_rounded, _amber);
    }
    if (t.contains('PAYOUT') ||
        t.contains('PAYMENT') ||
        t.contains('TRANSFER') ||
        t.contains('REFUND') ||
        t.contains('ADMIN_FEE')) {
      return const _Visual(Icons.account_balance_wallet_outlined, _blue);
    }
    if (t.contains('REVIEW')) {
      return const _Visual(Icons.star_rounded, AppColors.reviewColor);
    }
    if (t.contains('MESSAGE') || t.contains('CHAT')) {
      return const _Visual(
          Icons.chat_bubble_outline_rounded, AppColors.primaryColor);
    }
    if (t.contains('AGENDA')) {
      return const _Visual(Icons.today_rounded, AppColors.primaryColor);
    }
    if (t.contains('SHOP')) {
      return const _Visual(Icons.storefront_rounded, AppColors.primaryColor);
    }
    if (t.contains('BOOKING') || t.contains('REMINDER')) {
      return const _Visual(Icons.event_available_rounded, _success);
    }
    return const _Visual(
        Icons.notifications_none_rounded, AppColors.primaryColor);
  }

  DateTime? _local(DateTime? d) =>
      d == null ? null : DateConverter.toSalonTime(d);

  int _dayDiff(DateTime d) {
    final now = DateConverter.toSalonTime(DateTime.now());
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(DateTime(d.year, d.month, d.day)).inDays;
  }

  String _sectionLabel(DateTime? createdAt) {
    final d = _local(createdAt);
    if (d == null) return 'Earlier'.tr;
    final diff = _dayDiff(d);
    if (diff <= 0) return 'Today'.tr;
    if (diff == 1) return 'Yesterday'.tr;
    return 'Earlier'.tr;
  }

  String _timeLabel(DateTime? createdAt) {
    final d = _local(createdAt);
    if (d == null) return '';
    final diff = _dayDiff(d);
    if (diff <= 0 &&
        DateTime.now().toUtc().difference(createdAt!.toUtc()).inMinutes < 60) {
      return DateConverter().getRelativeTime(createdAt.toIso8601String());
    }
    if (diff <= 1) return DateFormat('HH:mm').format(d);
    if (diff < 7) {
      return DateFormat('EEE, HH:mm', Get.locale?.languageCode ?? 'de')
          .format(d);
    }
    return DateFormat('dd.MM.yyyy').format(d);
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

// ==================================================================== widgets

class _Visual {
  final IconData icon;
  final Color color;
  const _Visual(this.icon, this.color);
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.data,
    required this.visual,
    required this.timeLabel,
    required this.message,
    required this.footer,
    required this.onTap,
  });

  final Result data;
  final _Visual visual;
  final String timeLabel;
  final String message;
  final Widget? footer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool unread = data.seen == false;
    final String title = (data.title ?? '').tr;

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: unread
                  ? AppColors.primaryColor.withOpacity(0.25)
                  : NotificationScreen._border,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16.r),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(14.r),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 42.r,
                    width: 42.r,
                    decoration: BoxDecoration(
                      color: visual.color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(visual.icon, color: visual.color, size: 22.r),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomText(
                                textAlign: TextAlign.start,
                                maxLines: 2,
                                text: title,
                                fontSize: 14.5,
                                fontWeight:
                                    unread ? FontWeight.w700 : FontWeight.w600,
                                color: AppColors.black,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: CustomText(
                                text: timeLabel,
                                fontSize: 11.5,
                                fontWeight:
                                    unread ? FontWeight.w600 : FontWeight.w400,
                                color: unread
                                    ? AppColors.primaryColor
                                    : NotificationScreen._muted,
                              ),
                            ),
                            if (unread) ...[
                              SizedBox(width: 6.w),
                              Padding(
                                padding: EdgeInsets.only(top: 6.h),
                                child: Container(
                                  height: 8.r,
                                  width: 8.r,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (message.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            message,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.w,
                              height: 1.4,
                              color: const Color(0xff5B6162),
                            ),
                          ),
                        ],
                        if (footer != null) ...[
                          SizedBox(height: 12.h),
                          footer!,
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(
      {required this.label, required this.color, required this.icon});

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: color),
          SizedBox(width: 5.w),
          CustomText(
            text: label,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.primary,
    required this.loading,
    required this.disabled,
    required this.onTap,
  });

  final String label;
  final bool primary;
  final bool loading;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = primary ? Colors.white : AppColors.secondaryDark;
    final child = loading
        ? SizedBox(
            height: 18.r,
            width: 18.r,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.5.w, fontWeight: FontWeight.w600),
          );
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r));
    final onPressed = disabled ? null : onTap;

    return SizedBox(
      height: 40.h,
      child: primary
          ? ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    AppColors.primaryColor.withOpacity(loading ? 1 : 0.4),
                disabledForegroundColor: Colors.white,
                elevation: 0,
                shape: shape,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
              ),
              child: child,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.secondaryDark,
                disabledForegroundColor: AppColors.bodyGrayMedium,
                side: const BorderSide(color: Color(0xffDADDDD)),
                shape: shape,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
              ),
              child: child,
            ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.icon,
    required this.label,
    required this.loading,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryColor.withOpacity(0.08),
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: loading ? null : onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              loading
                  ? SizedBox(
                      height: 14.r,
                      width: 14.r,
                      child: const CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.primaryColor),
                    )
                  : Icon(icon, size: 16.r, color: AppColors.primaryColor),
              SizedBox(width: 6.w),
              CustomText(
                text: label,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
