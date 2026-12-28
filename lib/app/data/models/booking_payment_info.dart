/// Payment block of a single booking (`payment` in get-single-booking):
/// refunds, the 48 hour refund window and the payout state of online bookings.
class BookingPaymentInfo {
  /// 'destination' (in-app refunds possible) or 'legacy' (paid before that)
  final String chargeModel;
  final double amount;
  final double refundedAmount;
  final double pendingRefundAmount;
  final double refundableAmount;
  final DateTime? refundableUntil;
  final bool canRefund;

  /// 'held' | 'released' | 'paid_out'
  final String? payoutStatus;
  final List<BookingRefundInfo> refunds;

  const BookingPaymentInfo({
    required this.chargeModel,
    this.amount = 0,
    this.refundedAmount = 0,
    this.pendingRefundAmount = 0,
    this.refundableAmount = 0,
    this.refundableUntil,
    this.canRefund = false,
    this.payoutStatus,
    this.refunds = const [],
  });

  static double _num(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

  static BookingPaymentInfo? fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    return BookingPaymentInfo(
      chargeModel: json['chargeModel']?.toString() ?? 'legacy',
      amount: _num(json['amount']),
      refundedAmount: _num(json['refundedAmount']),
      pendingRefundAmount: _num(json['pendingRefundAmount']),
      refundableAmount: _num(json['refundableAmount']),
      refundableUntil: json['refundableUntil'] == null
          ? null
          : DateTime.tryParse(json['refundableUntil'].toString()),
      canRefund: json['canRefund'] == true,
      payoutStatus: json['payoutStatus']?.toString(),
      refunds: json['refunds'] is List
          ? (json['refunds'] as List)
              .whereType<Map<String, dynamic>>()
              .map(BookingRefundInfo.fromJson)
              .toList()
          : const [],
    );
  }

  bool get isDestination => chargeModel == 'destination';
}

class BookingRefundInfo {
  final String id;
  final double amount;

  /// salon_refund | customer_cancellation | salon_cancellation |
  /// late_cancellation | no_show | unclaimed_payment
  final String reason;
  final String? note;

  /// pending | processing | succeeded | failed | needs_review
  final String status;
  final DateTime? createdAt;

  const BookingRefundInfo({
    required this.id,
    required this.amount,
    required this.reason,
    required this.status,
    this.note,
    this.createdAt,
  });

  factory BookingRefundInfo.fromJson(Map<String, dynamic> json) =>
      BookingRefundInfo(
        id: json['id']?.toString() ?? '',
        amount: BookingPaymentInfo._num(json['amount']),
        reason: json['reason']?.toString() ?? '',
        note: json['note']?.toString(),
        status: json['status']?.toString() ?? '',
        createdAt: json['createdAt'] == null
            ? null
            : DateTime.tryParse(json['createdAt'].toString()),
      );

  bool get succeeded => status == 'succeeded';
  bool get failed => status == 'failed';
}
