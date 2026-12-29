class ApiUrl {
  // base origin of the backend api
  // static const baseUrl = "https://jpb8m13w-6000.inc1.devtunnels.ms";
  static const baseUrl = "https://api.carenes.de";
  // trailing slash prevents relative image paths (e.g. 'uploads/...') from concatenating into the domain name (.msuploads)
  static const networkUrl = "$baseUrl/";
  // static const baseUrl = "https://rnj64vmh-5000.inc1.devtunnels.ms";
  // static const networkUrl = "https://rnj64vmh-5000.inc1.devtunnels.ms/";

  ///================================= User Authentication url==========================
  static const login = "/auth/login";
  static const changePassword = "/auth/change-password";
  // R-05 Google / Apple sign-in
  static const socialLogin = "/auth/social-login";
  static const loginMethods = "/auth/login-methods";
  static const forgetPassword = "/auth/forget-password";
  static const forgetOtp = "/auth/verify-reset-otp";
  static const verifyCode = "/user/verify-code";
  static const registerCustomer = "/user/register-customer";
  static const registerClient = "/user/register-client";
  static const resetPassword = "/auth/reset-password";
  static const resendResetCode = "/auth/resend-reset-code";

  //info
  static const getProfile = "/user/get-my-profile";
  static const profileEdit = "/client/update";
  static const customerProfileUpdate = "/customer/update";
  static const termsCondition = "/manage/get-terms-conditions";
  static const getReview = "/rating/shop-rating";
  static const privacyPolicy = "/manage/get-privacy-policy";
  static const imprint = "/manage/get-imprint";
  static const ratingShow = "/rating/shop-rating";
  static const createDiscount = "/discount/create-discount";
  static const discountDelete = "/discount/delete-discount";
  static const discountUpdate = "/discount/update-discount";
  static const getDiscount = "/discount/get-discount";
  static const ownerBankDetails = "/client/add-bank-details";
  static const customerCompleteProfile = "/customer/complete-profile";
  static const clientAddShopDetails = "/client/add-shop-details";

  //service
  static const getMyService = "/service/my-services";
  static const shopCategory = "/shop-category/get-all";
  static const createService = "/service/create-service";
  static String serviceUpdate(String serviceId) =>
      "/service/update-service/$serviceId";

  //Category
  static const categoryAdd = "/category/create-category";
  static const myServiceCategory = "/category/my-categories";

  static String categoryUpdate(String categoryId) =>
      "/category/update-category/$categoryId";

  static String categoryDelete(String categoryId) =>
      "/category/delete-category/$categoryId";

  //my staff
  static const staffCreate = "/staff/create";
  static staffUpdate(String staffId) => "/staff/update/$staffId";
  static String staffDelete(String staffId) => "/staff/delete/$staffId";
  static const myStaff = "/staff/my-staff";
  static const getShopTransaction = "/transaction/get-shop-transaction";
  static const shopSettings = "/client/settings";

  //booking
  static const getShopBookings = "/booking/get-shop-bookings";
  static const cancelBookingRequest = "/booking/create-cancel-booking-request";

  // static String getShopDateShort(String date) =>
  //     "/booking/get-shop-bookings?startTime=$date";

  // booked + completed bookings of the day (completed: refund window)
  static String getShopDateShort(String date) =>
      "/booking/get-shop-bookings?startTime=$date&limit=100";

  //get sales
  static const getSales = "/booking/get-sales-services-data";

  static String getSalesStaff(String staffId) =>
      "/booking/get-sales-services-data?staffId=$staffId";

  static String getSalesTime(String timeShort) =>
      "/booking/get-sales-services-data?timeRange=$timeShort";

  static String getSalesFiltered({String? timeRange, String? staffId}) {
    final params = <String>[
      if (timeRange != null) "timeRange=$timeRange",
      if (staffId != null) "staffId=$staffId",
    ];
    return params.isEmpty
        ? getSales
        : "$getSales?${params.join('&')}";
  }

  //BusinessHour

  static String getBusinessHour(String shopId) =>
      "/business-hour/get-business-hour?entityId=$shopId&entityType=Shop";

  static String getShopBusinessHour(String shopId) => getBusinessHour(shopId);

  static String getBusinessHourStaff(String staffId) =>
      "/business-hour/get-business-hour?entityId=$staffId&entityType=Staff";
  static const addBlockedHour = "/block-hour/add-block-hour";

  static String editBusinessHour(String hourId) =>
      "/business-hour/update-business-hour/$hourId";

  static String deleteHour(String blockedHourId) =>
      "/block-hour/delete-block-hour/$blockedHourId";

  static String editBlockedHour(String blockedHourId) =>
      "/api/block-hour/update-block-hour/$blockedHourId";

  ///user
  static const getShopCategory = "/shop-category/get-all";

  ///Booking Section
  static const getUpcomingBooking =
      "/booking/get-customer-bookings?status=booked";
  static const getPreviousBooking =
      "/booking/get-customer-bookings?status=completed";
  // Q7a: cancelled bookings of the last 12 months (server-side window)
  static const getCancelledBooking =
      "/booking/get-customer-bookings?status=canceled&sort=-startTime&limit=100";
  static const cancelBooking = "/booking/create-cancel-booking-request";
  static const ratingCreate = "/rating/create";

  ///Booking Section
  static String createBookmark(String shopId) =>
      "/shop-bookmark/add-delete-shop-bookmark/$shopId";

  static String singleShop(String shopId) => "/client/single-shop/$shopId";

  static String bookingComplete(String bookingId) =>
      "/booking/mark-as-complete/$bookingId";

  // public: withdrawal notice text for the checkout (empty until supplied)

  static String getAvailableDates(String staffId,
          {int? durationMinutes, String? excludeBookingId}) =>
      "/business-hour/get-available-dates?staffId=$staffId"
      "${_slotParams(durationMinutes, excludeBookingId)}";

  // duration: only starts where the whole service fits count as free;
  // excludeBookingId: a booking being rescheduled does not block itself
  static String _slotParams(int? durationMinutes, String? excludeBookingId) =>
      "${durationMinutes != null && durationMinutes > 0 ? "&duration=$durationMinutes" : ""}"
      "${excludeBookingId != null && excludeBookingId.isNotEmpty ? "&excludeBookingId=$excludeBookingId" : ""}";
  static String bookingAccept(String notificationId) =>
      "/booking/change-cancel-booking-request-status/$notificationId";
  static String rescheduleAccept(String notificationId) =>
      "/reschedule-request/change-reschedule-request-status/$notificationId";

  static String getAvailableTime(String staffId, String date,
          {int? durationMinutes, String? excludeBookingId}) =>
      "/business-hour/get-available-slots?staffId=$staffId&date=$date"
      "${_slotParams(durationMinutes, excludeBookingId)}";

  static String getSingleBooking(String bookingId) =>
      "/booking/get-single-booking/$bookingId";
  static String markNoSHow(String bookingId) =>
      "/booking/mark-no-show/$bookingId";
  // N-01: salon refund of an online booking within 48h after the appointment
  static String salonRefund(String bookingId) => "/booking/$bookingId/refunds";
  // N-02: salon marks a pay-at-salon booking as cancelled
  static String markBookingCanceled(String bookingId) =>
      "/booking/$bookingId/mark-canceled";
  static const getShopBookmark = "/shop-bookmark/my-bookmark-shops";
  static String pendingRequest(String bookingId) =>
      "/booking/$bookingId/pending-request";
  static String pendingRequestRespond(String bookingId) =>
      "/booking/$bookingId/pending-request/respond";
  static const notificationPreferences = "/notification/preferences";
  static const notificationUnreadCount = "/notification/unread-count";
  static const deviceLogout = "/device/logout";
  // L-06 (GDPR): account deletion with password, JSON export by e-mail
  static const deleteAccount = "/user/delete-account";
  static const exportMyData = "/user/export-data";
  static const seeNotification = "/notification/see-notifications";
  static const createBooking = "/booking/create-booking";
  static const getAvailableStaff = "/staff/get-available-staff";
  static const getNearbyShop = "/client/get-nearby-shop";
  static const String searchShopName = "/client/get-nearby-shop?shopName";
  static const String notificationApi = "/notification/get-all-notification";

  //owner payment
  static const String ownerPayment = "/client/pay-admin-fee";
  static const String stripeConnectAccount = "/stripe/connect-stripe";
  static const String addPaypal = "/client/add-paypal-email";
  static const String feeWithAdmin = "/client/execute-admin-fee-with-paypal";
  static const String userPaymentBooking =
      "/paypal/execute-paypal-payment-for-booking";
  static const String rescheduleApi = "/reschedule-request/create";

  /// bookmark
  static const shopBookmark = "/shop-bookmark/add-delete-shop-bookmark/";
  static String savedBookmark(String bookingId) =>
      "/shop-bookmark/add-delete-shop-bookmark/$bookingId";

  /// chat rest endpoints
  // Conversations list paginated retrieval
  static const String getChatList = "/conversation/get-chat-list";
  // Paginated message history retrieval for a specific conversation
  static String getMessages(String conversationId) =>
      "/message/get-messages/$conversationId";
  // Paginated message history retrieval with another user profile ID
  static String getMessagesWith(String otherProfileId) =>
      "/message/get-messages-with/$otherProfileId";
  static String fileUpload = "/file-upload/upload-images";
  static String socketUrl({required String userID}) => "$baseUrl?id=$userID";
}
