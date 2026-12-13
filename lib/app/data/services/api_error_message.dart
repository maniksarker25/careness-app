import 'package:get/get.dart';

/// Maps server error codes to translated messages; falls back to the
/// server-provided message when the code is unknown.
class ApiErrorMessage {
  static const Map<String, String> _codeToKey = {
    'BOOKING_NOT_FOUND': 'Booking not found.',
    'BOOKING_CANCEL_TOO_LATE':
        'Online-paid bookings can only be cancelled up to 2 hours before the start.',
    'BOOKING_ALREADY_STARTED': 'This appointment has already started.',
    'BOOKING_SLOT_IN_PAST': 'The selected time is in the past.',
    'BOOKING_INVALID_SLOT': 'Invalid booking date or time.',
    'BOOKING_ONLINE_TOO_SOON':
        'Online payment is only available for appointments at least 2 hours from now.',
    'BOOKING_RESCHEDULE_TOO_LATE':
        'Bookings can only be rescheduled up to 2 hours before the start.',
    'BOOKING_NEW_SLOT_IN_PAST': 'The selected time is in the past.',
    'BOOKING_NEW_SLOT_TOO_SOON':
        'The new time must be at least 2 hours from now.',
    'BOOKING_SLOT_CONFLICT':
        'This time slot is no longer available. Please choose another time.',
    'RESCHEDULE_SAME_TIME':
        'Please choose a time that differs from your current appointment.',
    'RESCHEDULE_INVALID_SLOT': 'Please choose a valid date and time.',
    'BOOKING_OUTSIDE_BUSINESS_HOURS':
        'The salon is closed at the selected time.',
    'BOOKING_SLOT_BLOCKED':
        'This time slot is no longer available. Please choose another time.',
    'BOOKING_REQUEST_PENDING':
        'A change request for this booking is already pending.',
    'BOOKING_NO_PENDING_REQUEST': 'There is no open request for this booking.',
    'BOOKING_REQUEST_FORBIDDEN':
        'You cannot perform this action on this request.',
    'BOOKING_REQUEST_EXPIRED': 'This request has expired.',
    'SHOP_NOT_FOUND': 'Salon not found.',
  };

  /// Translated message for a response body (Map) or a full [Response].
  static String fromBody(dynamic body, {String? fallback}) {
    if (body is Map) {
      final code = body['code']?.toString();
      if (code != null && _codeToKey.containsKey(code)) {
        return _codeToKey[code]!.tr;
      }
      final message = body['message'];
      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }
    return fallback ?? '';
  }

  static String from(Response response) =>
      fromBody(response.body, fallback: response.statusText);
}
