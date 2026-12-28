import 'package:carenes/app/controller/owner_controller/owner_home_controller.dart';
import 'package:carenes/app/data/models/booking_payment_info.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// N-01: payment block of a completed online booking in the owner sheet:
/// paid / refunded amounts, the 48 hour refund window and the refund action.
class OwnerPaymentPanel extends StatefulWidget {
  final String bookingId;
  const OwnerPaymentPanel({super.key, required this.bookingId});

  @override
  State<OwnerPaymentPanel> createState() => _OwnerPaymentPanelState();
}

class _OwnerPaymentPanelState extends State<OwnerPaymentPanel> {
  final OwnerHomeController _controller = Get.find<OwnerHomeController>();
  BookingPaymentInfo? _payment;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final payment = await _controller.loadBookingPayment(widget.bookingId);
    if (!mounted) return;
    setState(() {
      _payment = payment;
      _loading = false;
    });
  }

  String _formatDateTime(DateTime value) {
    final local = DateConverter.toSalonTime(value);
    return "${DateFormat('dd.MM.yyyy, HH:mm').format(local)} ${"o'clock".tr}"
        .trim();
  }

  static String reasonLabel(String reason) {
    switch (reason) {
      case 'salon_refund':
        return "Refund by the salon".tr;
      case 'customer_cancellation':
        return "Cancellation by the customer".tr;
      case 'salon_cancellation':
        return "Cancellation by the salon".tr;
      case 'late_cancellation':
        return "Late cancellation (50 %)".tr;
      case 'no_show':
        return "No-show (50 %)".tr;
      default:
        return "Refund".tr;
    }
  }

  static String statusLabel(String status) {
    switch (status) {
      case 'succeeded':
        return "Refunded".tr;
      case 'failed':
        return "Failed".tr;
      case 'needs_review':
        return "Under review".tr;
      default:
        return "In progress".tr;
    }
  }

  Future<void> _openRefundDialog(BookingPaymentInfo payment) async {
    final result = await Get.dialog<BookingPaymentInfo>(
      _RefundDialog(
        bookingId: widget.bookingId,
        refundableAmount: payment.refundableAmount,
      ),
    );
    if (result != null && mounted) setState(() => _payment = result);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const Center(child: CustomLoader()),
      );
    }
    final payment = _payment;
    if (payment == null) return const SizedBox.shrink();

    final children = <Widget>[
      CustomText(
        text: "Payment & refund".tr,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.black,
      ),
      SizedBox(height: 8.h),
    ];

    if (!payment.isDestination) {
      children.add(_note(
          "This booking was paid before in-app refunds were available. Please contact support if you want to refund it."
              .tr));
    } else {
      children.add(_row("Paid".tr, DateConverter.formatPrice(payment.amount)));
      if (payment.refundedAmount > 0) {
        children.add(_row(
            "Refunded".tr, DateConverter.formatPrice(payment.refundedAmount)));
      }
      if (payment.pendingRefundAmount > 0) {
        children.add(_row("Refund in progress".tr,
            DateConverter.formatPrice(payment.pendingRefundAmount)));
      }
      if (payment.refunds.isNotEmpty) {
        children.add(SizedBox(height: 6.h));
        for (final refund in payment.refunds) {
          children.add(_refundTile(refund));
        }
      }
      children.add(SizedBox(height: 8.h));
      if (payment.canRefund && payment.refundableUntil != null) {
        children.add(_note("Refund possible until @date"
            .trParams({'date': _formatDateTime(payment.refundableUntil!)})));
        children.add(SizedBox(height: 10.h));
        children.add(Obx(() => _controller.isRefunding.value
            ? const Center(child: CustomLoader())
            : SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openRefundDialog(payment),
                  icon: const Icon(Icons.currency_exchange),
                  label: Text("Refund".tr),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryColor,
                    side: BorderSide(
                        color: AppColors.primaryColor.withValues(alpha: 0.4)),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                ),
              )));
      } else if (payment.payoutStatus == 'released' ||
          payment.payoutStatus == 'paid_out') {
        children.add(_note(
            "The refund period has ended. The remaining amount has been released for payout."
                .tr));
      } else if (payment.refundableAmount <= 0) {
        children.add(_note("The full amount has been refunded.".tr));
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        child: Row(
          children: [
            Expanded(
              child: CustomText(
                text: label,
                fontSize: 13,
                color: AppColors.bodyGrayMedium,
                textAlign: TextAlign.start,
              ),
            ),
            CustomText(
              text: value,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ],
        ),
      );

  Widget _note(String text) => CustomText(
        text: text,
        fontSize: 12,
        color: AppColors.bodyGrayMedium,
        textAlign: TextAlign.start,
        maxLines: 4,
        overflow: TextOverflow.visible,
      );

  Widget _refundTile(BookingRefundInfo refund) => Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              refund.failed ? Icons.error_outline : Icons.undo,
              size: 16.r,
              color: refund.failed ? Colors.red : AppColors.bodyGrayMedium,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: CustomText(
                text: [
                  reasonLabel(refund.reason),
                  if (refund.createdAt != null)
                    DateFormat('dd.MM.yyyy')
                        .format(DateConverter.toSalonTime(refund.createdAt!)),
                  statusLabel(refund.status),
                  if (refund.note != null && refund.note!.isNotEmpty)
                    refund.note!,
                ].join(' · '),
                fontSize: 12,
                color: AppColors.black,
                textAlign: TextAlign.start,
                maxLines: 3,
                overflow: TextOverflow.visible,
              ),
            ),
            SizedBox(width: 6.w),
            CustomText(
              text: DateConverter.formatPrice(refund.amount),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
          ],
        ),
      );
}

/// Full or partial refund, capped at what is still refundable.
class _RefundDialog extends StatefulWidget {
  final String bookingId;
  final double refundableAmount;
  const _RefundDialog({required this.bookingId, required this.refundableAmount});

  @override
  State<_RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends State<_RefundDialog> {
  final OwnerHomeController _controller = Get.find<OwnerHomeController>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _full = true;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  double? _parsedAmount() {
    if (_full) return widget.refundableAmount;
    final raw = _amount.text.trim().replaceAll(' ', '').replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(raw)) return null;
    return double.tryParse(raw);
  }

  Future<void> _submit() async {
    final amount = _parsedAmount();
    if (amount == null || amount <= 0) {
      setState(() => _error = "Please enter a valid refund amount.".tr);
      return;
    }
    if (amount > widget.refundableAmount + 0.0001) {
      setState(() => _error = "At most @amount can be refunded.".trParams(
          {'amount': DateConverter.formatPrice(widget.refundableAmount)}));
      return;
    }
    final confirmed = await Get.dialog<bool>(AlertDialog(
      title: Text("Confirm refund".tr),
      content: Text(
          "@amount will be refunded to the customer's original payment method. This cannot be undone."
              .trParams({'amount': DateConverter.formatPrice(amount)})),
      actions: [
        TextButton(
            onPressed: () => Get.back(result: false), child: Text("Back".tr)),
        TextButton(
            onPressed: () => Get.back(result: true),
            child: Text("Refund".tr)),
      ],
    ));
    if (confirmed != true) return;
    final result = await _controller.refundBooking(
      bookingId: widget.bookingId,
      amount: amount,
      note: _note.text,
    );
    if (result != null) Get.back(result: result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Refund".tr),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RadioListTile<bool>(
              contentPadding: EdgeInsets.zero,
              value: true,
              groupValue: _full,
              onChanged: (v) => setState(() {
                _full = true;
                _error = null;
              }),
              title: Text("Full refund (@amount)".trParams({
                'amount': DateConverter.formatPrice(widget.refundableAmount)
              })),
            ),
            RadioListTile<bool>(
              contentPadding: EdgeInsets.zero,
              value: false,
              groupValue: _full,
              onChanged: (v) => setState(() {
                _full = false;
                _error = null;
              }),
              title: Text("Partial refund".tr),
            ),
            if (!_full)
              TextField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: InputDecoration(
                  labelText: "Amount in €".tr,
                  helperText: "At most @amount".trParams({
                    'amount':
                        DateConverter.formatPrice(widget.refundableAmount)
                  }),
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
            SizedBox(height: 8.h),
            TextField(
              controller: _note,
              maxLength: 500,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: "Note (optional)".tr,
              ),
            ),
            if (_error != null)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(_error!,
                    style: TextStyle(color: Colors.red, fontSize: 12.sp)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: Text("Back".tr)),
        Obx(() => _controller.isRefunding.value
            ? const Padding(
                padding: EdgeInsets.all(8),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2)),
              )
            : TextButton(onPressed: _submit, child: Text("Continue".tr))),
      ],
    );
  }
}
