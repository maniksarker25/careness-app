import 'package:get/get.dart';

/// Maps server error codes to translated messages; falls back to the
/// server-provided message when the code is unknown.
class ApiErrorMessage {
  static const Map<String, String> _codeToKey = {
    'BOOKING_NOT_FOUND': 'Booking not found.',
    'BOOKING_CANCEL_TOO_LATE': 'This appointment has already started.',
    'REFUND_INVALID_AMOUNT': 'Please enter a valid refund amount.',
    'REFUND_EXCEEDS_REMAINING':
        'The refund exceeds the amount that can still be refunded.',
    'REFUND_WINDOW_CLOSED':
        'Refunds are only possible within 48 hours after the appointment.',
    'REFUND_DISPUTE_OPEN':
        'The customer has disputed this payment. It cannot be refunded in the app.',
    'REFUND_NOT_AVAILABLE': 'This booking cannot be refunded in the app.',
    'REFUND_NOT_COMPLETED':
        'Refunds are possible once the appointment is marked as done.',
    'BOOKING_PAYMENT_BUSY':
        'The payment is being updated. Please try again in a moment.',
    'BOOKING_PAYMENT_MISSING':
        'The payment for this booking could not be found. Please contact support.',
    'ACCOUNT_HAS_UPCOMING_BOOKINGS':
        'Please cancel your upcoming appointments before deleting your account.',
    'ACCOUNT_HAS_PENDING_PAYOUTS':
        'Some booking payments have not been paid out to your bank account yet. Please try again after the payout.',
    'AUTH_INVALID_PASSWORD': 'The password is incorrect.',
    'DATA_EXPORT_TOO_SOON':
        'Your data export was just sent. Please check your inbox or try again in a few minutes.',
    'BOOKING_INVALID_EMAIL':
        'Please enter a valid e-mail address for the customer.',
    'BOOKING_MARK_CANCELED_NOT_ALLOWED':
        'Only booked pay-at-salon appointments can be marked as cancelled.',
    'BOOKING_ALREADY_STARTED': 'This appointment has already started.',
    'BOOKING_SLOT_IN_PAST': 'The selected time is in the past.',
    'BOOKING_INVALID_SLOT': 'Invalid booking date or time.',
    'BOOKING_ONLINE_TOO_SOON':
        'Online payment is only available for appointments at least 2 hours from now.',
    'BOOKING_RESCHEDULE_TOO_LATE':
        'Bookings can only be rescheduled up to 24 hours before the start.',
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
    'BOOKING_TERMS_NOT_ACCEPTED':
        'Please accept the terms and conditions and the privacy policy.',
    'BOOKING_SLOT_BLOCKED':
        'This time slot is no longer available. Please choose another time.',
    'BOOKING_REQUEST_PENDING':
        'A change request for this booking is already pending.',
    'BOOKING_NO_PENDING_REQUEST': 'There is no open request for this booking.',
    'BOOKING_REQUEST_FORBIDDEN':
        'You cannot perform this action on this request.',
    'BOOKING_REQUEST_EXPIRED': 'This request has expired.',
    'SHOP_NOT_FOUND': 'Salon not found.',
    'AUTH_INVALID_CREDENTIALS': 'E-mail or password is incorrect.',
    'AUTH_ACCOUNT_DELETED': 'This account has been deleted.',
    'AUTH_ACCOUNT_BLOCKED': 'This account has been blocked. Please contact support.',
    'AUTH_NOT_VERIFIED': 'Please verify your e-mail address first.',
    'AUTH_USE_SOCIAL_LOGIN':
        'This account uses Google or Apple sign-in. Please use that button, or set a password via "Forgot password".',
    'AUTH_ROLE_MISMATCH':
        'This e-mail address is already registered with another account type.',
    'AUTH_SOCIAL_TOKEN_INVALID': 'Sign-in failed. Please try again.',
    'AUTH_SOCIAL_PROVIDER_UNAVAILABLE':
        'The sign-in service is not reachable right now. Please try again later.',
    'AUTH_SOCIAL_NOT_CONFIGURED':
        'This sign-in method is not available right now.',
    'AUTH_SOCIAL_EMAIL_MISSING':
        'Your account did not share an e-mail address. Please allow e-mail access and try again.',
    'AUTH_SOCIAL_EMAIL_UNVERIFIED':
        'The e-mail address of this account is not verified.',
    'AUTH_SOCIAL_ALREADY_LINKED':
        'Another account of this provider is already linked to this e-mail address.',
    'AUTH_REAUTH_REQUIRED': 'Please confirm again with Google or Apple.',
    'AUTH_REAUTH_MISMATCH':
        'Please confirm with the Google or Apple account you use for Carenes.',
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
