import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/controller/owner_controller/owner_payment_controller.dart';
import 'package:carenes/app/controller/profile_controller.dart';
import 'package:carenes/app/controller/user_controller/notification_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/widgets/pending_request/pending_request_panel.dart';
import 'package:carenes/app/global/widgets/toast_message/toast_message.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_home_screen/widgets/owner_booking_details.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:carenes/app/controller/owner_controller/owner_home_controller.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/owner_nav_bar/owner_nav_bar.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/self_booking/staff_schedule/inner_widgets/date_card.dart';
import 'package:carenes/app/utils/app_constants.dart';

class OwnerHomeScreen extends StatefulWidget {
  const OwnerHomeScreen({super.key});

  @override
  State<OwnerHomeScreen> createState() => _OwnerHomeScreenState();
}

class _OwnerHomeScreenState extends State<OwnerHomeScreen> {
  final OwnerHomeController controller = Get.find<OwnerHomeController>();
  String? role;
  List<DateItem> dateList = [];
  int selectedDateIndex = 0;
  static bool _hasCheckedStripe = false;

  /// Generate Dates for the Horizontal Date Picker
  void _generateDates() {
    DateTime today = DateTime.now();
    dateList = List.generate(30, (index) {
      DateTime date = today.add(Duration(days: index));
      return DateItem(
        day: DateFormat('yyyy-MM-dd').format(date),
        weekday: DateFormat('EE', 'de_DE').format(date),
      );
    });
    setState(() {}); // Refresh the UI
  }

  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);
  final OwnerPaymentController paymentController =
      Get.find<OwnerPaymentController>();

  final NotificationController notificationController =
      Get.find<NotificationController>();

  /// Weekdays ("Monday" ...) on which the salon is closed.
  final RxSet<String> closedWeekdays = <String>{}.obs;

  Future<void> _loadClosedDays(String shopId) async {
    final response = await ApiClient.getData(ApiUrl.getBusinessHour(shopId));
    if (response.statusCode != 200 || response.body is! Map) return;
    final data = response.body['data'];
    if (data is! List) return;
    closedWeekdays.assignAll(data
        .whereType<Map>()
        .where((h) => h['isClosed'] == true)
        .map((h) => h['day'].toString()));
  }

  String _selectedDateString() =>
      dateList.isNotEmpty && selectedDateIndex < dateList.length
          ? dateList[selectedDateIndex].day
          : DateFormat('yyyy-MM-dd').format(DateTime.now());

  String _emptyDayText() {
    final date = DateTime.tryParse(_selectedDateString());
    if (date == null ||
        !closedWeekdays.contains(DateFormat('EEEE', 'en_US').format(date))) {
      return "No Data Found".tr;
    }
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _selectedDateString() == today
        ? "Closed today".tr
        : "Closed on this day".tr;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _generateDates();
      await profileController.getProfile();

      final profileData = profileController.profileData.value;

      if (profileData.isShopInfoProvided == false) {
        Get.offAllNamed(AppRoute.ownerCompleteShopProfile);
        return;
      }

      if (profileData.status != null &&
          profileData.status!.toString().toLowerCase().trim() == "inactive") {
        Get.offAllNamed(AppRoute.shopInactiveScreen);
        return;
      }

      if (profileData.totalStaff != null && profileData.totalStaff == 0) {
        Get.offAllNamed(AppRoute.staffScreen, arguments: {'hideBack': true});
        return;
      }

      if (profileData.id != null) _loadClosedDays(profileData.id!);

      // Hit booking and notification APIs only after all conditions pass
      await controller.getBookingSort(
          date: DateFormat('yyyy-MM-dd').format(DateTime.now()));
      await notificationController.getNotification();

      final isStripeConnected = profileData.isStripeConnected;
      final bool isDismissed =
          await SharePrefsHelper.getBool("stripe_dismissed") ?? false;

      // First check if Stripe is not connected, not dismissed, and not shown this session
      if ((isStripeConnected == false || isStripeConnected == null) &&
          !isDismissed &&
          !_hasCheckedStripe) {
        _hasCheckedStripe = true;
        if (mounted) {
          showStripeDialog(context);
        }
      }
    });
  }

  /// Show PayPal Email Add Dialog
  void showPaypalDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Obx(() {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            elevation: 8,
            backgroundColor: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.blue[700],
                      size: 32.r,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  CustomText(
                    text: "PayPal Email Required".tr,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                  SizedBox(height: 8.h),
                  CustomText(
                    text:
                        "To receive payments, please add your PayPal email.".tr,
                    fontSize: 14,
                    color: AppColors.bodyGrayMedium,
                    maxLines: 3,
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    controller: paymentController.paypalEmailController,
                    style: TextStyle(fontSize: 15.sp, color: AppColors.black),
                    decoration: InputDecoration(
                      hintText: "Enter PayPal Email".tr,
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 14.h),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(color: Colors.grey[200]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide:
                            const BorderSide(color: AppColors.primaryColor),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            "Later".tr,
                            style: TextStyle(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: paymentController.isPaypalAd.value
                            ? const Center(child: CustomLoader())
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  backgroundColor: AppColors.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  if (paymentController
                                      .paypalEmailController.text.isNotEmpty) {
                                    paymentController.ownerPaypalConnect();
                                    Navigator.pop(context);
                                  } else {
                                    toastMessage(
                                        message:
                                            "Please enter a valid PayPal email."
                                                .tr);
                                  }
                                },
                                child: Text(
                                  "Save".tr,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  void showStripeDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Obx(() {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            elevation: 8,
            backgroundColor: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.credit_card_outlined,
                      color: AppColors.primaryColor,
                      size: 32,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  CustomText(
                    text: "Stripe Connection Required".tr,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  CustomText(
                    text:
                        "To receive payments, you need to connect your Stripe account."
                            .tr,
                    fontSize: 14,
                    color: AppColors.bodyGrayMedium,
                    maxLines: 3,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            side: BorderSide(color: Colors.grey[300]!),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          onPressed: () async {
                            await SharePrefsHelper.setBool(
                                "stripe_dismissed", true);
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                          child: Text(
                            "Later".tr,
                            style: TextStyle(
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: paymentController.isStripe.value
                            ? const Center(child: CustomLoader())
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  backgroundColor: AppColors.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  paymentController.ownerStripeConnect();
                                },
                                child: Text(
                                  "Connect Now".tr,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Get.locale?.toString() ?? 'de_DE';

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF8F9FA),
      bottomNavigationBar: const OwnerNavBar(currentIndex: 0),
      // extendBody allows the body to stretch under the bottom bar; bottom: false ensures SafeArea does not truncate content above the bar
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header section
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: DateConverter.formatDate(
                                DateTime.now().toString()),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.bodyGrayMedium,
                          ),
                          SizedBox(height: 2.h),
                          CustomText(
                            text: "Dashboard".tr,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.black,
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () async {
                          await Get.toNamed(AppRoute.notificationScreen);
                          notificationController.fetchUnreadCount();
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: 44.h,
                              width: 44.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey[200]!,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 4.r,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.notifications_none_outlined,
                                  color: AppColors.black,
                                  size: 24,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Obx(
                                () => notificationController
                                            .notificationCount.value >
                                        0
                                    ? Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        constraints: const BoxConstraints(
                                          minWidth: 16,
                                          minHeight: 16,
                                        ),
                                        child: Center(
                                          child: Text(
                                            notificationController
                                                .notificationCount.value
                                                .toString(),
                                            style: const TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      )
                                    : const SizedBox(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  /// shop name & stats card
                  Obx(() {
                    // read official shop name from profile controller reactive state matching konto > shop-profil
                    // avoiding reading from booking items which defaults to 'Shop' when no bookings exist
                    final String? profileShopName =
                        profileController.profileData.value.shopName;
                    final String shopName = (profileShopName != null &&
                            profileShopName.trim().isNotEmpty)
                        ? profileShopName.trim()
                        : (profileController.shopNameController.text
                                .trim()
                                .isNotEmpty
                            ? profileController.shopNameController.text.trim()
                            : (controller.bookingDateList.isNotEmpty
                                ? (controller
                                        .bookingDateList[0].shopId?.shopName ??
                                    "Shop".tr)
                                : "Shop".tr));
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.primaryColor.withValues(alpha: 0.85),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.15),
                            blurRadius: 10.r,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "${'Hello'.tr}, $shopName 👋",
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          SizedBox(height: 8.h),
                          Builder(
                            builder: (context) {
                              final count = controller.bookingDateList.length;
                              final isDe = Get.locale?.languageCode == 'de';
                              final String summaryText;
                              if (isDe) {
                                if (count == 0) {
                                  summaryText =
                                      "Sie haben keine wartenden Termine!";
                                } else if (count == 1) {
                                  summaryText = "Sie haben 1 wartenden Termin!";
                                } else {
                                  summaryText =
                                      "Sie haben $count wartende Termine!";
                                }
                              } else {
                                if (count == 0) {
                                  summaryText =
                                      "You have no appointments waiting for you!";
                                } else if (count == 1) {
                                  summaryText =
                                      "You have 1 appointment waiting for you!";
                                } else {
                                  summaryText =
                                      "You have $count appointments waiting for you!";
                                }
                              }
                              return CustomText(
                                text: summaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.9),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            /// Date Carousel Selector
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: SizedBox(
                height: 80.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: dateList.length,
                  itemBuilder: (context, index) {
                    final dateItem = dateList[index];
                    final isSelected = selectedDateIndex == index;

                    DateTime parsedDate = DateTime.parse(dateItem.day);
                    String dayNumber = DateFormat('dd').format(parsedDate);
                    String weekdayName =
                        DateFormat('EEE', locale).format(parsedDate);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDateIndex = index;
                          controller.getBookingSort(date: dateItem.day);
                        });
                      },
                      child: Container(
                        width: 68.w,
                        margin: EdgeInsets.only(right: 12.w),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryColor
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryColor
                                : Colors.grey[200]!,
                            width: 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color:
                                        AppColors.primaryColor.withOpacity(0.2),
                                    blurRadius: 6.r,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomText(
                              text: dayNumber,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color:
                                  isSelected ? Colors.white : AppColors.black,
                            ),
                            SizedBox(height: 2.h),
                            CustomText(
                              text: weekdayName.toUpperCase(),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white.withOpacity(0.8)
                                  : AppColors.bodyGrayMedium,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 16.h),

            /// Booking List
            Expanded(
              // pull-to-refresh allows owners to instantly re-fetch bookings and notifications for the selected date
              child: RefreshIndicator(
                color: AppColors.primaryColor,
                onRefresh: () async {
                  final String selectedDate =
                      dateList.isNotEmpty && selectedDateIndex < dateList.length
                          ? dateList[selectedDateIndex].day
                          : DateFormat('yyyy-MM-dd').format(DateTime.now());
                  // Refreshing booking data, profile, and notification badge concurrently
                  await controller.getBookingSort(date: selectedDate);
                  await profileController.getProfile();
                  await notificationController.getNotification();
                },
                child: Obx(() {
                  switch (controller.rxRequestStatus.value) {
                    case Status.loading:
                      return const Center(child: CustomLoader());

                    case Status.internetError:
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: 350.h,
                          child: NoInternetScreen(
                            onTap: () => controller.getBookingSort(
                                date: dateList[selectedDateIndex].day),
                          ),
                        ),
                      );

                    case Status.error:
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: 350.h,
                          child: Center(
                            child: GestureDetector(
                              onTap: () {
                                controller.getBookingSort(
                                    date: dateList[selectedDateIndex].day);
                              },
                              child: Padding(
                                padding: EdgeInsets.all(24.w),
                                child: CustomText(
                                  text:
                                      "You have not proper access right now . Contact with admin"
                                          .tr,
                                  maxLines: 5,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  color: AppColors.bodyGrayMedium,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );

                    case Status.completed:
                      if (controller.bookingDateList.isEmpty) {
                        return SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: 350.h,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 48.r,
                                    color: Colors.grey[300],
                                  ),
                                  SizedBox(height: 12.h),
                                  CustomText(
                                    // a closing day is not a loading error
                                    text: _emptyDayText(),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.bodyGrayMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: controller.bookingDateList.length,
                        padding: EdgeInsets.only(
                            left: 16.w, right: 16.w, top: 8.h, bottom: 120.h),
                        itemBuilder: (context, index) {
                          final booking = controller.bookingDateList[index];

                          final servicesList = booking.services
                                  ?.map((service) =>
                                      service.serviceId?.serviceName ??
                                      "Unknown Service")
                                  .join(" • ") ??
                              "N/A";

                          Color appointmentColor;
                          try {
                            appointmentColor = Color(
                              int.parse(
                                booking.staffId?.appointmentColor
                                        ?.replaceAll("#", "0xFF") ??
                                    "0xFFCCCCCC",
                              ),
                            );
                          } catch (e) {
                            appointmentColor = const Color(0xFFCCCCCC);
                          }

                          final isSelfBooking = booking.customerId!.isEmpty;

                          return Container(
                            margin: EdgeInsets.only(bottom: 12.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(color: Colors.grey[100]!),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.015),
                                  blurRadius: 10.r,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16.r),
                              child: IntrinsicHeight(
                                child: Row(
                                  children: [
                                    // Left side color bar
                                    Container(
                                      width: 6.w,
                                      color: appointmentColor,
                                    ),
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          Get.bottomSheet(
                                            SafeArea(
                                              child: Container(
                                                height: MediaQuery.of(context)
                                                    .size
                                                    .height,
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                          top: Radius.circular(
                                                              16)),
                                                ),
                                                child: BookingBottomShet(
                                                  onTap: () {
                                                    Get.toNamed(
                                                        AppRoute
                                                            .rescheduleScreen,
                                                        arguments: [
                                                          booking.id,
                                                          booking.staffId?.id,
                                                          booking.startTime,
                                                          booking.startTime !=
                                                                      null &&
                                                                  booking.endTime !=
                                                                      null
                                                              ? booking.endTime!
                                                                  .difference(
                                                                      booking
                                                                          .startTime!)
                                                                  .inMinutes
                                                              : 0,
                                                        ]);
                                                  },
                                                  date: booking.startTime
                                                      .toString(),
                                                  time: booking.endTime
                                                      .toString(),
                                                  staffName:
                                                      booking.staffId?.name ??
                                                          "",
                                                  services:
                                                      booking.services ?? [],
                                                  id: booking.id ?? "",
                                                  customerId: booking.customerId
                                                      .toString(),
                                                  customerInfo:
                                                      booking.customerInfo,
                                                  walkInCustomerName: booking
                                                      .walkInCustomerName,
                                                  walkInCustomerPhone: booking
                                                      .walkInCustomerPhone,
                                                  walkInCustomerEmail: booking
                                                      .walkInCustomerEmail,
                                                  customerNoShows:
                                                      booking.noShows,
                                                  customerShortNoticeCancellations:
                                                      booking
                                                          .shortNoticeCancellations,
                                                  pendingRequest:
                                                      booking.pendingRequest,
                                                  status: booking.status,
                                                  paymentType: booking
                                                      .bookingPaymentType,
                                                  onChanged: () {
                                                    Get.back();
                                                    controller.getBookingSort(
                                                        date:
                                                            _selectedDateString());
                                                  },
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.all(16.w),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Top Row: Time Range
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.access_time,
                                                    size: 16.r,
                                                    color:
                                                        AppColors.primaryColor,
                                                  ),
                                                  SizedBox(width: 6.w),
                                                  CustomText(
                                                    text:
                                                        "${DateConverter.formatTimeGerman(booking.startTime!)} – ${DateConverter.formatTimeGerman(booking.endTime!)}",
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 15,
                                                    color: AppColors.black,
                                                  ),
                                                  const Spacer(),
                                                  // Price label
                                                  CustomText(
                                                    text: DateConverter
                                                        .formatPrice(booking
                                                                .totalPrice
                                                                ?.toDouble() ??
                                                            0.0),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.primaryColor,
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 12.h),

                                              // Staff Details & Booking Type
                                              Row(
                                                children: [
                                                  // Staff Name Badge
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 10.w,
                                                            vertical: 4.h),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[50],
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8.r),
                                                      border: Border.all(
                                                          color: Colors
                                                              .grey[200]!),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                            Icons
                                                                .person_outline,
                                                            size: 13.r,
                                                            color: AppColors
                                                                .bodyGrayMedium),
                                                        SizedBox(width: 4.w),
                                                        CustomText(
                                                          text: booking.staffId
                                                                  ?.name ??
                                                              "N/A",
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppColors.black,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(width: 8.w),

                                                  // Booking Type Chip (self-bookings show the walk-in name)
                                                  Flexible(
                                                    child: Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 10.w,
                                                            vertical: 4.h),
                                                    decoration: BoxDecoration(
                                                      color: isSelfBooking
                                                          ? Colors.teal
                                                              .withOpacity(0.08)
                                                          : Colors.blue
                                                              .withOpacity(
                                                                  0.08),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8.r),
                                                    ),
                                                    child: CustomText(
                                                      text: isSelfBooking
                                                          ? ((booking.walkInCustomerName
                                                                      ?.trim()
                                                                      .isNotEmpty ??
                                                                  false)
                                                              ? "${"Self Booking".tr} · ${booking.walkInCustomerName!.trim()}"
                                                              : "Self Booking"
                                                                  .tr)
                                                          : "Customer Booking"
                                                              .tr,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      color: isSelfBooking
                                                          ? Colors.teal[700]!
                                                          : Colors.blue[700]!,
                                                    ),
                                                  ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 10.h),

                                              // completed: refund possible for 48h (online)
                                              if (booking.status ==
                                                  'completed') ...[
                                                Container(
                                                  padding: EdgeInsets
                                                      .symmetric(
                                                          horizontal: 10.w,
                                                          vertical: 4.h),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green
                                                        .withValues(
                                                            alpha: 0.08),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8.r),
                                                  ),
                                                  child: CustomText(
                                                    text: booking.isNoShow
                                                        ? "No-show".tr
                                                        : "status_done".tr,
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w600,
                                                    color: Colors.green[700]!,
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                              ],
                                              // Pending change request (reschedule / cancel)
                                              if (booking.pendingRequest !=
                                                  null) ...[
                                                Row(
                                                  children: [
                                                    pendingStatusChip(
                                                        booking.pendingRequest!
                                                                .isCancel
                                                            ? 'cancellation_requested'
                                                            : 'reschedule_requested'),
                                                    SizedBox(width: 8.w),
                                                    if (booking.pendingRequest!
                                                            .requestedStartTime !=
                                                        null)
                                                      Flexible(
                                                        child: CustomText(
                                                          text: formatRequestedTime(
                                                              booking
                                                                  .pendingRequest!
                                                                  .requestedStartTime),
                                                          fontSize: 11,
                                                          maxLines: 2,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: Colors
                                                              .orange.shade800,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                SizedBox(height: 8.h),
                                              ],

                                              // Services list
                                              CustomText(
                                                textAlign: TextAlign.start,
                                                text: servicesList,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 13,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                color: AppColors.bodyGrayMedium,
                                              ),
                                              SizedBox(height: 6.h),

                                              // Payment Type Row
                                              Row(
                                                children: [
                                                  Icon(Icons.payment,
                                                      size: 14.r,
                                                      color: Colors.grey),
                                                  SizedBox(width: 4.w),
                                                  CustomText(
                                                    text:
                                                        "${'Payment'.tr}: ${booking.bookingPaymentType == 'pay-on-shop' ? 'Pay On Shop'.tr : booking.bookingPaymentType == 'online' ? 'Online'.tr : booking.bookingPaymentType ?? 'N/A'}",
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors
                                                        .bodyGrayMedium,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                  }
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
