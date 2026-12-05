import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// One rating format for the whole app.
///
/// The API sends `totalRating` as the SUM of all ratings and
/// `totalRatingCount` as the number of ratings, so the average is derived here.
class RatingText {
  RatingText._();

  static num _num(dynamic v) => v is num ? v : (num.tryParse('$v') ?? 0);

  static double average(dynamic totalRating, dynamic totalRatingCount) {
    final count = _num(totalRatingCount);
    if (count <= 0) return 0;
    return _num(totalRating) / count;
  }

  /// "4,5 (12 Bewertungen)" or "Noch keine Bewertungen".
  static String format(dynamic totalRating, dynamic totalRatingCount) {
    final count = _num(totalRatingCount).toInt();
    if (count <= 0) return 'No ratings yet'.tr;
    final locale = Get.locale?.languageCode == 'en' ? 'en_US' : 'de_DE';
    final avg = NumberFormat('0.0', locale)
        .format(average(totalRating, totalRatingCount));
    final label = count == 1 ? 'review_singular'.tr : 'review_plural'.tr;
    return '$avg ($count $label)';
  }
}
