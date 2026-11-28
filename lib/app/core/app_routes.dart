import 'package:carenes/app/screens/authentication_screen/choose_auth/choose_auth.dart';
import 'package:carenes/app/screens/authentication_screen/forget_password/forget_password.dart';
import 'package:carenes/app/screens/authentication_screen/otp_screen/otp_screen.dart';
import 'package:carenes/app/screens/authentication_screen/owner_complete_shop_profile/owner_complete_shop_profile.dart';
import 'package:carenes/app/screens/authentication_screen/reset_password_screen/reset_password_screen.dart';
import 'package:carenes/app/screens/authentication_screen/sign_in_screen/sign_in_screen.dart';
import 'package:carenes/app/screens/authentication_screen/sign_up_screen/sign_up_screen.dart';
import 'package:carenes/app/screens/authentication_screen/user_complete_profile/user_complete_profile.dart';
import 'package:carenes/app/screens/role_screen/role_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/Owner_profile/edit_profile/edit_profile.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/Owner_profile/owner_profile.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/account_settings.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/edit_shop_profile/blocked_hours/blocked_edit/blocked_edit.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/edit_shop_profile/blocked_hours/blocked_hours.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/edit_shop_profile/business_hours/business_hours.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/edit_shop_profile/edit_shop_profile.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/review_screen/review_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/account_settings/shop_profile/shop_profile.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/discount_screen/add_discount_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/discount_screen/discount_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/discount_screen/edit_discount_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/owner_account_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/pay_on_shop/pay_on_shop.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/pay_on_shop/payment_screen/payment_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/barber_shop_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/live_location_screen/live_location_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/notes_screen/notes_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/pay_on_shop_screen/pay_on_Shop_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/staff_schedule/staff_schedule.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/summary_screen/summary_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/service_screen/add_category/add_category.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/service_screen/add_service/add_service.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/service_screen/service_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/staff_screen/add_staf_screen/add_staf_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/staff_screen/staff_blocked_hour/staff_blocked_hour.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/staff_screen/staff_blocked_hour/staff_edit_blocked_hour.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/staff_screen/staff_bussiness_hour/staff_bussiness_hour.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/staff_screen/staff_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/transaction_screen/transaction_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_home_screen/owner_home_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_home_screen/reschedule_screen/reschedule_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/shop_inactive_screen/shop_inactive_screen.dart';
import 'package:carenes/app/screens/splash_screen/splash_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/change_password_screen/change_password_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/charts_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/messaging_screen/messaging_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/delete_account/delete_account.dart';
import 'package:carenes/app/screens/user_section/account_screen/language_screen/language_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/notification_screen/notification_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/notification_settings_screen/notification_settings_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/privacy_screen/privacy_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/imprint_screen/imprint_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/profile_screen/edit_profile/edit_profile.dart';
import 'package:carenes/app/screens/user_section/account_screen/profile_screen/profile_screen.dart';
import 'package:carenes/app/screens/user_section/account_screen/terms_screen/terms_screen.dart';
import 'package:carenes/app/screens/user_section/booking_screen/booking_screen.dart';
import 'package:carenes/app/screens/user_section/booking_screen/booking_details/booking_details.dart';
import 'package:carenes/app/screens/user_section/booking_screen/booking_details/user_reschedule_screen.dart';
import 'package:carenes/app/screens/user_section/booking_screen/rating_screen/rating_screen.dart';
import 'package:carenes/app/screens/user_section/home_screen/category_screen/category_screen.dart';
import 'package:carenes/app/screens/user_section/home_screen/home_screen.dart';
import 'package:carenes/app/screens/user_section/home_screen/near_you_screen/near_you_screen.dart';
import 'package:carenes/app/screens/user_section/home_screen/search_screen/search_screen.dart';
import 'package:carenes/app/screens/user_section/saved_screen/user_shop_booking/user_shop_booking.dart';
import 'package:carenes/app/screens/user_section/saved_screen/user_staff_schedule/user_staff_schedule.dart';
import 'package:carenes/app/screens/user_section/saved_screen/user_summery_screen/user_summery_screen.dart';
import 'package:get/get.dart';

class AppRoute {
  AppRoute._();

  ///==================== Initial Routes ====================
  static const String splashScreen = "/SplashScreen";
  static const String roleScreen = "/RoleScreen";

  ///=============================Authentication===============
  static const String chooseAuth = "/ChooseAuth";
  static const String signInScreen = "/SignInScreen";
  static const String signUpScreen = "/SignUpScreen";
  static const String homeScreen = "/HomeScreen";
  static const String bookingScreen = "/BookingScreen";

  ///===================================Account===================
  static const String profileScreen = "/ProfileScreen";
  static const String changePasswordScreen = "/ChangePasswordScreen";
  static const String notificationScreen = "/NotificationScreen";
  static const String notificationSettingsScreen =
      "/NotificationSettingsScreen";
  static const String chartsScreen = "/ChartsScreen";
  static const String termsScreen = "/TermsScreen";
  static const String privacyScreen = "/PrivacyScreen";
  static const String imprintScreen = "/ImprintScreen";
  static const String languageScreen = "/LanguageScreen";
  static const String deleteAccount = "/deleteAccount";
  static const String messagingScreen = "/MessagingScreen";
  static const String searchScreen = "/SearchScreen";
  static const String forgetPassword = "/ForgetPassword";
  static const String resetPasswordScreen = "/ResetPasswordScreen";
  static const String otpScreen = "/OtpScreen";
  static const String nearYouScreen = "/NearYouScreen";
  static const String ownerHomeScreen = "/OwnerHomeScreen";
  static const String accountSettings = "/AccountSettings";
  static const String editProfile = "/editProfile";
  static const String editShopProfile = "/EditShopProfile";
  static const String reviewScreen = "/ReviewScreen";
  static const String payOnShop = "/PayOnShop";
  static const String serviceScreen = "/ServiceScreen";
  static const String staffScreen = "/StaffScreen";
  static const String discountScreen = "/DiscountScreen";
  static const String transactionScreen = "/TransactionScreen";
  static const String addStaffScreen = "/AddStaffScreen";
  static const String businessHours = "/BusinessHours";
  static const String blockedHours = "/BlockedHours";
  static const String blockedEdit = "/BlockedEdit";
  static const String barberShopScreen = "/BarberShopScreen";
  static const String staffSchedule = "/StaffSchedule";
  static const String summaryScreen = "/SummaryScreen";
  static const String paymentScreen = "/PaymentScreen";
  static const String addCategory = "/AddCategory";
  static const String addService = "/AddService";
  static const String rescheduleScreen = "/RescheduleScreen";
  static const String categoryScreen = "/CategoryScreen";
  static const String bookingDetails = "/BookingDetails";
  static const String liveLocationScreen = "/LiveLocationScreen";
  static const String notesScreen = "/NotesScreen";
  static const String ratingScreen = "/RatingScreen";
  static const String ownerProfile = "/OwnerProfile";
  static const String shopProfile = "/ShopProfile";
  static const String ownerCompleteShopProfile = "/OwnerCompleteShopProfile";
  static const String userCompleteProfile = "/UserCompleteProfile";
  static const String editDiscountScreen = "/EditDiscountScreen";
  static const String userEditProfile = "/UserEditProfile";
  static const String userShopBooking = "/UserShopBooking";
  static const String userStaffSchedule = "/UserStaffSchedule";
  static const String userSummeryScreen = "/UserSummeryScreen";
  static const String staffBusinessHour = "/StaffBusinessHour";
  static const String staffBlockedHour = "/StaffBlockedHour";
  static const String staffEditBlockedHour = "/StaffEditBlockedHour";
  static const String addDiscountScreen = "/AddDiscountScreen";
  static const String ownerAccountScreen = "/OwnerAccountScreen";
  static const String payOnShopScreen = "/PayOnShopScreen";
  static const String userRescheduleScreen = "/UserRescheduleScreen";
  static const String shopInactiveScreen = "/ShopInactiveScreen";

  static List<GetPage> routes = [
    ///==================== Initial Routes ====================
    GetPage(
      name: splashScreen,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: roleScreen,
      page: () => RoleScreen(),
    ),

    ///=============================Authentication===============

    GetPage(
      name: chooseAuth,
      page: () => const ChooseAuth(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: signInScreen,
      page: () => SignInScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: signUpScreen,
      page: () => const SignUpScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: forgetPassword,
      page: () => ForgetPassword(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: resetPasswordScreen,
      page: () => ResetPasswordScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: otpScreen,
      page: () => OtpScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: homeScreen,
      page: () => const HomeScreen(),
    ),

    ///===================================User Account===================
    GetPage(
      name: profileScreen,
      page: () => ProfileScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: changePasswordScreen,
      page: () => ChangePasswordScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: notificationSettingsScreen,
      page: () => NotificationSettingsScreen(),
    ),
    GetPage(
      name: notificationScreen,
      page: () => NotificationScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: chartsScreen,
      page: () => const ChartsScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: termsScreen,
      page: () => const TermsScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: privacyScreen,
      page: () => const PrivacyScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: imprintScreen,
      page: () => const ImprintScreen(),
    ),
    GetPage(
      name: languageScreen,
      page: () => LanguageScreen(),
      // customTransition: SlideBlurTransition()
    ),
    GetPage(
      name: messagingScreen,
      page: () => const MessagingScreen(),
    ),
    GetPage(
      name: deleteAccount,
      page: () => DeleteAccount(),
    ),

    ///===================================Account===================
    GetPage(
      name: searchScreen,
      page: () => const SearchScreen(),
    ),

    GetPage(
      name: nearYouScreen,
      page: () => const NearYouScreen(),
    ),
    GetPage(
      name: ownerHomeScreen,
      page: () => const OwnerHomeScreen(),
    ),
    GetPage(
      name: accountSettings,
      page: () => const AccountSettings(),
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfile(),
    ),
    GetPage(
      name: editShopProfile,
      page: () => const EditShopProfile(),
    ),
    GetPage(
      name: shopInactiveScreen,
      page: () => const ShopInactiveScreen(),
    ),
    GetPage(
      name: reviewScreen,
      page: () => ReviewScreen(),
    ),
    GetPage(
      name: payOnShop,
      page: () => const PayOnShop(),
    ),
    GetPage(
      name: serviceScreen,
      page: () => const ServiceScreen(),
    ),
    GetPage(
      name: staffScreen,
      page: () => StaffScreen(),
    ),
    GetPage(
      name: discountScreen,
      page: () => DiscountScreen(),
    ),
    GetPage(
      name: transactionScreen,
      page: () => TransactionScreen(),
    ),
    GetPage(
      name: addStaffScreen,
      page: () => const AddStaffScreen(),
    ),
    GetPage(
      name: businessHours,
      page: () => BusinessHours(),
    ),
    GetPage(
      name: blockedHours,
      page: () => BlockedHours(),
    ),
    GetPage(
      name: blockedEdit,
      page: () => const BlockedEdit(),
    ),
    GetPage(
      name: barberShopScreen,
      page: () => const BarberShopScreen(),
    ),
    GetPage(
      name: staffSchedule,
      page: () => const StaffSchedule(),
    ),
    GetPage(
      name: summaryScreen,
      page: () => SummaryScreen(),
    ),
    GetPage(
      name: paymentScreen,
      page: () => PaymentScreen(),
    ),
    GetPage(
      name: addCategory,
      page: () => const AddCategory(),
    ),
    GetPage(
      name: addService,
      page: () => const AddService(),
    ),
    GetPage(
      name: rescheduleScreen,
      page: () => const RescheduleScreen(),
    ),
    GetPage(
      name: categoryScreen,
      page: () => const CategoryScreen(),
    ),
    GetPage(
      name: bookingScreen,
      page: () => const BookingScreen(),
    ),
    GetPage(
      name: bookingDetails,
      page: () => const BookingDetails(),
    ),
    GetPage(
      name: liveLocationScreen,
      page: () => LiveLocationScreen(),
    ),
    GetPage(
      name: notesScreen,
      page: () => const NotesScreen(),
    ),
    GetPage(
      name: ratingScreen,
      page: () => const RatingScreen(),
    ),
    GetPage(
      name: ownerProfile,
      page: () => OwnerProfile(),
    ),
    GetPage(
      name: shopProfile,
      page: () => const ShopProfile(),
    ),
    GetPage(
      name: ownerCompleteShopProfile,
      page: () => const OwnerCompleteShopProfile(),
    ),
    GetPage(
      name: userCompleteProfile,
      page: () => const UserCompleteProfile(),
    ),
    GetPage(
      name: editDiscountScreen,
      page: () => const EditDiscountScreen(),
    ),
    GetPage(
      name: userEditProfile,
      page: () => const UserEditProfile(),
    ),
    GetPage(
      name: userShopBooking,
      page: () => const UserShopBooking(),
    ),
    GetPage(
      name: userStaffSchedule,
      page: () => const UserStaffSchedule(),
    ),
    GetPage(
      name: userSummeryScreen,
      page: () => UserSummeryScreen(),
    ),
    GetPage(
      name: staffBusinessHour,
      page: () => StaffBusinessHour(),
    ),
    GetPage(
      name: staffBlockedHour,
      page: () => StaffBlockedHour(),
    ),
    GetPage(
      name: staffEditBlockedHour,
      page: () => const StaffEditBlockedHour(),
    ),
    GetPage(
      name: addDiscountScreen,
      page: () => const AddDiscountScreen(),
    ),
    GetPage(
      name: ownerAccountScreen,
      page: () => const OwnerAccountScreen(),
    ),
    GetPage(
      name: payOnShopScreen,
      page: () => PayOnShopScreen(),
    ),
    GetPage(
      name: userRescheduleScreen,
      page: () => const UserRescheduleScreen(),
    ),
  ];
}
