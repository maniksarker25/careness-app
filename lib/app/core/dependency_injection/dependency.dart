import 'package:carenes/app/controller/info_controller.dart';
import 'package:carenes/app/controller/map_controller.dart';
import 'package:carenes/app/controller/message_controller.dart';
import 'package:carenes/app/controller/notification_preferences_controller.dart';
import 'package:carenes/app/controller/owner_complete_profile_controller.dart';
import 'package:carenes/app/controller/owner_controller/business_hour_controller.dart';
import 'package:carenes/app/controller/owner_controller/dicount_controller.dart';
import 'package:carenes/app/controller/owner_controller/owner_home_controller.dart';
import 'package:carenes/app/controller/owner_controller/owner_payment_controller.dart';
import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/controller/owner_controller/reschedule_controller.dart';
import 'package:carenes/app/controller/owner_controller/review_controller.dart';
import 'package:carenes/app/controller/owner_controller/sales_controller.dart';
import 'package:carenes/app/controller/owner_controller/self_booking_controller.dart';
import 'package:carenes/app/controller/owner_controller/staff_business_controller.dart';
import 'package:carenes/app/controller/owner_controller/staff_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/controller/address_controller.dart';
import 'package:carenes/app/controller/user_controller/booking_controller.dart';
import 'package:carenes/app/controller/user_controller/home_controller.dart';
import 'package:carenes/app/controller/user_controller/notification_controller.dart';
import 'package:carenes/app/controller/user_controller/saved_controller.dart';
import 'package:carenes/app/controller/user_controller/user_reschedule_controller.dart';
import 'package:carenes/app/controller/user_controller/user_shop_booking_controller.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:carenes/app/global/controllers/genarel_controller/genarel_controller.dart';
import 'package:carenes/app/global/controllers/language_controller/language_controller.dart';
import 'package:get/get.dart';
import '../../controller/chat_controller/chat_controller.dart';
import '../../controller/user_controller/category_controller.dart';

class DependencyInjection extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController(), fenix: true);
    Get.lazyPut(() => CategoryController(), fenix: true);
    Get.lazyPut(() => GenarlController(), fenix: true);
    Get.lazyPut(() => ProfileController(), fenix: true);
    Get.lazyPut(() => MessageController(), fenix: true);
    Get.lazyPut(() => LanguageController(), fenix: true);
    Get.lazyPut(() => MapController(), fenix: true);
    Get.lazyPut(() => InfoController(), fenix: true);
    Get.lazyPut(() => AddressController(), fenix: true);

    Get.lazyPut(() => OwnerServiceController(), fenix: true);
    Get.lazyPut(() => StaffController(), fenix: true);
    Get.lazyPut(() => DiscountController(), fenix: true);
    Get.lazyPut(() => SalesController(), fenix: true);
    // permanent: keeps reviews/transactions between visits (no onInit fetch, cheap to create)
    Get.put(ReviewController(), permanent: true);
    Get.lazyPut(() => BusinessController(), fenix: true);
    Get.lazyPut(() => OwnerCompleteProfileController(), fenix: true);
    Get.lazyPut(() => SelfBookingController(), fenix: true);
    Get.lazyPut(() => OwnerHomeController(), fenix: true);
    Get.lazyPut(() => StaffBusinessController(), fenix: true);
    Get.lazyPut(() => OwnerPaymentController(), fenix: true);
    Get.lazyPut(() => RescheduleController(), fenix: true);

    Get.lazyPut(() => HomeController(), fenix: true);
    Get.lazyPut(() => SavedController(), fenix: true);
    Get.lazyPut(() => BookingController(), fenix: true);
    Get.lazyPut(() => UserShopBookingController(), fenix: true);
    Get.lazyPut(() => UserRescheduleController(), fenix: true);
    Get.lazyPut(() => NotificationController(), fenix: true);
    Get.lazyPut(() => NotificationPreferencesController(), fenix: true);

    Get.lazyPut(() => SocketChatController(), fenix: true);
  }
}
