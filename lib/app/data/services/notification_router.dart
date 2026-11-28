import 'package:carenes/app/controller/owner_controller/owner_home_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/owner_booking_model.dart' as owner;
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_home_screen/widgets/owner_booking_details.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

/// Routes a tapped notification (in-app list or push) to the matching screen.
/// Unknown types without ids do nothing, keeping the previous behaviour.
class NotificationRouter {
  static Future<bool> _isOwner() async {
    try {
      String token = await SharePrefsHelper.getString(AppConstants.bearerToken);
      if (token.startsWith('Bearer ')) token = token.substring(7);
      if (token.isEmpty) return false;
      return UserRole.parse(JwtDecoder.decode(token)['role']) ==
          UserRole.shopOwner;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _isLoggedIn() async {
    final token = await SharePrefsHelper.getString(AppConstants.bearerToken);
    return token.isNotEmpty;
  }

  /// Waits until the navigator exists (push tapped on a cold start).
  static Future<bool> _waitForNavigator() async {
    for (int i = 0; i < 15; i++) {
      if (Get.key.currentState != null) return true;
      await Future.delayed(const Duration(milliseconds: 300));
    }
    return false;
  }

  static Future<void> open({
    String? type,
    String? bookingId,
    String? conversationId,
  }) async {
    if (!await _isLoggedIn()) return;
    final hasBooking = bookingId != null && bookingId.isNotEmpty;
    final hasConversation = conversationId != null && conversationId.isNotEmpty;
    if (!hasBooking && !hasConversation) return;
    if (!await _waitForNavigator()) return;

    if (type == 'NEW_MESSAGE' && hasConversation) {
      Get.toNamed(AppRoute.messagingScreen, arguments: {
        'conversationId': conversationId,
        'receiverProfileId': '',
        'receiverName': '',
        'receiverImage': '',
        'isFromShopBooking': false,
      });
      return;
    }
    if (!hasBooking) return;

    if (await _isOwner()) {
      await _openOwnerBooking(bookingId);
    } else {
      Get.toNamed(AppRoute.bookingDetails, arguments: bookingId);
    }
  }

  static Future<void> _openOwnerBooking(String bookingId) async {
    final response =
        await ApiClient.getData(ApiUrl.getSingleBooking(bookingId));
    if (response.statusCode != 200 || response.body is! Map) return;
    final data = response.body['data'];
    if (data is! Map<String, dynamic>) return;
    final booking = owner.Result.fromJson(data);
    final ctx = Get.context;
    if (ctx == null) return;
    Get.bottomSheet(
      SafeArea(
        child: Container(
          height: MediaQuery.of(ctx).size.height,
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: BookingBottomShet(
            onTap: () {
              Get.toNamed(AppRoute.rescheduleScreen,
                  arguments: [booking.id, booking.staffId?.id]);
            },
            date: booking.startTime.toString(),
            time: booking.endTime.toString(),
            staffName: booking.staffId?.name ?? '',
            services: booking.services ?? [],
            id: booking.id ?? bookingId,
            customerId: booking.customerId.toString(),
            customerInfo: booking.customerInfo,
            walkInCustomerName: booking.walkInCustomerName,
            walkInCustomerPhone: booking.walkInCustomerPhone,
            pendingRequest: booking.pendingRequest,
            onChanged: () {
              Get.back();
              if (Get.isRegistered<OwnerHomeController>()) {
                Get.find<OwnerHomeController>().getBookingSort(
                    date: DateFormat('yyyy-MM-dd').format(DateTime.now()));
              }
            },
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
