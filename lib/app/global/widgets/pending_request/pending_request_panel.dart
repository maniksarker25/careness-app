import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/data/models/pending_request.dart';
import 'package:carenes/app/data/services/pending_request_service.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Orange chip for displayStatus values reschedule_requested /
/// cancellation_requested. Returns an empty widget for any other value.
Widget pendingStatusChip(String? displayStatus) {
  String label;
  switch (displayStatus) {
    case 'reschedule_requested':
      label = 'Reschedule requested'.tr;
      break;
    case 'cancellation_requested':
      label = 'Cancellation requested'.tr;
      break;
    default:
      return const SizedBox.shrink();
  }
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
    decoration: BoxDecoration(
      color: Colors.orange.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: CustomText(
      text: label,
      fontSize: 12.sp,
      fontWeight: FontWeight.w600,
      color: Colors.orange.shade800,
    ),
  );
}

/// Formats the requested time like "Montag, 01.12.2026, 14:30".
String formatRequestedTime(DateTime? time) {
  if (time == null) return '';
  final locale = Get.locale?.toString() ?? 'de_DE';
  return DateFormat('EEEE, dd.MM.yyyy, HH:mm', locale).format(DateConverter.toSalonTime(time));
}

/// Card describing a pending request plus the matching actions:
/// Withdraw (requester) or Accept / Decline (other party).
class PendingRequestPanel extends StatefulWidget {
  const PendingRequestPanel({
    super.key,
    required this.bookingId,
    required this.request,
    required this.viewerIsCustomer,
    required this.onChanged,
  });

  final String bookingId;
  final PendingRequest request;
  final bool viewerIsCustomer;
  final VoidCallback onChanged;

  @override
  State<PendingRequestPanel> createState() => _PendingRequestPanelState();
}

class _PendingRequestPanelState extends State<PendingRequestPanel> {
  bool _busy = false;

  bool get _isOwnRequest =>
      widget.request.requestedBy ==
      (widget.viewerIsCustomer ? 'customer' : 'client');

  String get _description {
    final r = widget.request;
    final time = formatRequestedTime(r.requestedStartTime);
    if (_isOwnRequest) {
      if (r.isCancel) {
        return widget.viewerIsCustomer
            ? "Cancellation requested – waiting for the salon's confirmation."
                .tr
            : "Cancellation requested – waiting for the customer's confirmation."
                .tr;
      }
      final text = widget.viewerIsCustomer
          ? "Requested: @time – waiting for the salon's confirmation.".tr
          : "Requested: @time – waiting for the customer's confirmation.".tr;
      return text.replaceAll('@time', time);
    }
    if (r.isCancel) {
      return widget.viewerIsCustomer
          ? "The salon wants to cancel this appointment.".tr
          : "The customer requests to cancel this appointment.".tr;
    }
    final text = widget.viewerIsCustomer
        ? "The salon proposes a new time: @time.".tr
        : "The customer requests a new time: @time.".tr;
    return text.replaceAll('@time', time);
  }

  Future<void> _run(Future<bool> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) widget.onChanged();
  }

  Future<void> _decline() async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const DeclineReasonDialog(),
    );
    if (reason == null) return;
    await _run(() => PendingRequestService.respond(
        bookingId: widget.bookingId, accept: false, reason: reason));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: _description,
            fontSize: 13.sp,
            color: AppColors.black,
            maxLines: 6,
            textAlign: TextAlign.start,
          ),
          SizedBox(height: 12.h),
          if (_busy)
            const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (_isOwnRequest)
            CustomButton(
              fillColor: Colors.white,
              textColor: AppColors.black,
              borderColor: AppColors.black,
              isRadius: true,
              title: 'Withdraw request'.tr,
              onTap: () =>
                  _run(() => PendingRequestService.withdraw(widget.bookingId)),
            )
          else
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    fillColor: Colors.white,
                    textColor: Colors.red,
                    borderColor: Colors.red,
                    isRadius: true,
                    title: 'Decline'.tr,
                    onTap: _decline,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: CustomButton(
                    fillColor: AppColors.primaryColor,
                    isRadius: true,
                    title: 'Accept'.tr,
                    onTap: () => _run(() => PendingRequestService.respond(
                        bookingId: widget.bookingId, accept: true)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class DeclineReasonDialog extends StatefulWidget {
  const DeclineReasonDialog();

  @override
  State<DeclineReasonDialog> createState() => DeclineReasonDialogState();
}

class DeclineReasonDialogState extends State<DeclineReasonDialog> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Decline request'.tr),
      content: TextField(
        controller: _reason,
        maxLength: 300,
        maxLines: 3,
        decoration: InputDecoration(
          hintText: 'Reason (optional)'.tr,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Back'.tr),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_reason.text),
          child: Text('Decline'.tr, style: const TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
