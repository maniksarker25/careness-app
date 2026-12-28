import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Q7a: "who cancelled · when" for cancelled bookings in the customer history.
class CancelInfo {
  CancelInfo._();

  /// "Von Ihnen storniert" / "Vom Salon storniert" / "Storniert"
  static String who(String? canceledBy) {
    switch (canceledBy) {
      case 'customer':
        return "Cancelled by you".tr;
      case 'client':
        return "Cancelled by the salon".tr;
      default:
        return "Cancelled".tr;
    }
  }

  static String? date(DateTime? canceledAt) => canceledAt == null
      ? null
      : DateFormat('dd.MM.yyyy').format(DateConverter.toSalonTime(canceledAt));

  /// e.g. "Vom Salon storniert · 28.12.2026"
  static String line(String? canceledBy, DateTime? canceledAt) {
    final when = date(canceledAt);
    return when == null ? who(canceledBy) : "${who(canceledBy)} · $when";
  }
}
