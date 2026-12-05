import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateConverter {
  /// Salon time zone is always Europe/Berlin, whatever the device time zone is.
  /// Returns a wall-clock DateTime (flagged non-UTC) holding Berlin time for
  /// the given instant. EU DST: last Sunday of March 01:00 UTC to last Sunday
  /// of October 01:00 UTC is UTC+2, otherwise UTC+1.
  static DateTime toSalonTime(DateTime dateTime) {
    final DateTime utc = dateTime.toUtc();
    DateTime lastSunday(int month) {
      final DateTime last = DateTime.utc(utc.year, month + 1, 0, 1);
      return last.subtract(Duration(days: last.weekday % 7));
    }

    final bool isDst = !utc.isBefore(lastSunday(3)) && utc.isBefore(lastSunday(10));
    final DateTime shifted = utc.add(Duration(hours: isDst ? 2 : 1));
    return DateTime(shifted.year, shifted.month, shifted.day, shifted.hour,
        shifted.minute, shifted.second);
  }

  /// Format a DateTime to German date format: 18.09.2026
  static String formatDateGerman(DateTime dateTime) {
    return DateFormat('dd.MM.yyyy').format(toSalonTime(dateTime));
  }

  /// Format a DateTime to German time format: 14:30 (24h clock)
  static String formatTimeGerman(DateTime dateTime) {
    return DateFormat('HH:mm').format(toSalonTime(dateTime));
  }

  /// Format a DateTime to German date + time: 18.09.2026, 14:30 Uhr
  static String formatDateTimeGerman(DateTime dateTime) {
    final local = toSalonTime(dateTime);
    return '${DateFormat('dd.MM.yyyy').format(local)}, ${DateFormat('HH:mm').format(local)} ${'hr'.tr}';
  }

  /// Format a DateTime to a long German date: Freitag, 18. September 2026
  static String formatDateLongGerman(DateTime dateTime) {
    final locale = Get.locale?.toString() ?? 'de_DE';
    return DateFormat('EEEE, dd. MMMM yyyy', locale).format(toSalonTime(dateTime));
  }

  /// Format a time range: 14:00 – 14:30
  static String formatTimeRange(DateTime start, DateTime end) {
    return '${formatTimeGerman(start)} – ${formatTimeGerman(end)}';
  }

  /// Format a price in German format: 25,00 €
  static String formatPrice(double price) {
    final formatted = price.toStringAsFixed(2).replaceAll('.', ',');
    return '$formatted €';
  }

  /// Format a price with euro sign prefix (for backward compat): €25,00
  static String formatPricePrefix(double price) {
    final formatted = price.toStringAsFixed(2).replaceAll('.', ',');
    return '€$formatted';
  }

  static String estimatedDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  String getRelativeTime(String dateString) {
    try {
      // Compare instants (not wall-clock times) so the device time zone is irrelevant.
      final DateTime date = DateTime.parse(dateString).toUtc();
      return timeago.format(date, clock: DateTime.now().toUtc(), locale: Get.locale?.languageCode ?? 'de');
    } catch (e) {
      return '';
    }
  }

  String formatHHMMADD(String dateString) {
    try {
      // Parse the UTC date string
      DateTime date = toSalonTime(DateTime.parse(dateString));

      // Format the date into a human-readable format
      String formattedDate = DateFormat("hh:mm a MMM d").format(date);

      return formattedDate;
    } catch (e) {
      return '';
    }
  }

  // Method to format the date from a string — now uses .toLocal()
  static String formatDate(dynamic dateStr, {String format = 'dd.MM.yyyy'}) {
    try {
      // Ensure the dateStr is converted to a String
      String dateString = dateStr.toString(); // Cast to String
      // Parse the string into a DateTime object
      DateTime dateTime = toSalonTime(DateTime.parse(dateString));
      // Use the intl package to format the DateTime into the desired string format
      return DateFormat(format).format(dateTime);
    } catch (e) {
      // Handle any parsing errors or invalid date strings
      return 'Invalid date';
    }
  }

  static String calender(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.year.toString()}";
  }

  /// Existing method to estimate the date string, if applicable
  static String estimateCalender(DateTime date) {
    // Your existing implementation here (if needed)
    return formatDate(date); // Call formatDate if you want the same format
  }

  // Method to estimate or modify dates (example purpose)
  static String estimatedDates(dynamic dateStr) {
    return formatDate(dateStr);
  }

  static DateTime convertStringToDatetime() {
    DateTime now = DateTime.now();
    return now.toUtc();
  }

  ///=============== Calculate Time of Day ===============

  static String getTimePeriod() {
    // Get the current hour of the day
    int currentHour = DateTime.now().hour;

    // Define the boundaries for morning, noon, and evening
    int morningBoundary = 6;
    int noonBoundary = 12;
    int eveningBoundary = 18;

    // Determine the time period based on the current hour
    if (currentHour >= morningBoundary && currentHour < noonBoundary) {
      return "Good Morning";
    } else if (currentHour >= noonBoundary && currentHour < eveningBoundary) {
      return "Good Noon";
    } else {
      return "Good Evening";
    }
  }

  /// converts 12-hour (e.g. "2:00 PM") or 24-hour time strings into standard 24-hour HH:mm format
  static String convertTo24Hour(String timeStr) {
    final String trimmed = timeStr.trim();
    if (trimmed.isEmpty) return "";

    // regex handles 12-hour AM/PM formats and already formatted 24-hour time strings
    final RegExp regExp =
        RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$', caseSensitive: false);
    final RegExpMatch? match = regExp.firstMatch(trimmed);
    if (match != null) {
      int hour = int.parse(match.group(1)!);
      final int minute = int.parse(match.group(2)!);
      final String? period = match.group(3)?.toUpperCase();

      if (period == 'PM' && hour < 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      final String formattedHour = hour.toString().padLeft(2, '0');
      final String formattedMinute = minute.toString().padLeft(2, '0');
      return '$formattedHour:$formattedMinute';
    }

    // fallback intl parsing if regex pattern didn't match
    final List<String> formats = [
      'h:mm a',
      'hh:mm a',
      'h:mma',
      'hh:mma',
      'HH:mm',
      'H:mm',
    ];

    for (final format in formats) {
      try {
        final DateTime parsed = DateFormat(format).parseLoose(trimmed);
        final String formattedHour = parsed.hour.toString().padLeft(2, '0');
        final String formattedMinute = parsed.minute.toString().padLeft(2, '0');
        return '$formattedHour:$formattedMinute';
      } catch (_) {
        // try next format pattern
      }
    }

    return trimmed;
  }

  // weekday chronological ordering helper
  /// returns numerical weekday order (1 for monday to 7 for sunday)
  /// provides deterministic calendar ordering for opening hours rather than relying on backend insertion order
  static int getWeekdayOrder(String? day) {
    if (day == null) return 999;
    final String normalized = day.trim().toLowerCase();

    // lookup table mapping both english and german day names / abbreviations to standard 1..7 order
    const Map<String, int> dayOrderMap = {
      'monday': 1,
      'montag': 1,
      'mon': 1,
      'mo': 1,
      'tuesday': 2,
      'dienstag': 2,
      'tue': 2,
      'di': 2,
      'wednesday': 3,
      'mittwoch': 3,
      'wed': 3,
      'mi': 3,
      'thursday': 4,
      'donnerstag': 4,
      'thu': 4,
      'do': 4,
      'friday': 5,
      'freitag': 5,
      'fri': 5,
      'fr': 5,
      'saturday': 6,
      'samstag': 6,
      'sat': 6,
      'sa': 6,
      'sunday': 7,
      'sonntag': 7,
      'sun': 7,
      'so': 7,
      'su': 7,
    };

    if (dayOrderMap.containsKey(normalized)) {
      return dayOrderMap[normalized]!;
    }

    // fallback prefix check in case day strings contain localized plurals or punctuation
    if (normalized.startsWith('mo')) return 1;
    if (normalized.startsWith('di') || normalized.startsWith('tu')) return 2;
    if (normalized.startsWith('mi') || normalized.startsWith('we')) return 3;
    if (normalized.startsWith('do') || normalized.startsWith('th')) return 4;
    if (normalized.startsWith('fr')) return 5;
    if (normalized.startsWith('sa')) return 6;
    if (normalized.startsWith('so') || normalized.startsWith('su')) return 7;

    return 999;
  }
}


