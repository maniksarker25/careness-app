import 'package:carenes/app/data/services/notification_router.dart';
import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

/// A singleton service to manage OneSignal push notifications.
class NotificationService {
  NotificationService._internal();

  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  String get _oneSignalAppId => '34753809-7890-429d-b279-f8f8dc3357ba';

  /// Call right after WidgetsFlutterBinding.ensureInitialized in main.dart
  Future<void> init() async {
    // Verbose logging in debug mode
    if (kDebugMode) {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    }

    OneSignal.initialize(_oneSignalAppId);

    _setupListeners();

    // Log the push subscription (player) id
    OneSignal.User.pushSubscription.addObserver((state) {
      if (kDebugMode &&
          state.current.id != null &&
          state.current.id!.isNotEmpty) {
        debugPrint('================================================');
        debugPrint('OneSignal Push Subscription ID: ${state.current.id}');
        debugPrint('================================================');
      }
    });

    if (kDebugMode && OneSignal.User.pushSubscription.id != null) {
      debugPrint('================================================');
      debugPrint(
          'Current OneSignal Push ID: ${OneSignal.User.pushSubscription.id}');
      debugPrint('================================================');
    }
  }

  /// Call from the splash screen so a UI context exists
  Future<void> requestPermission() async {
    await OneSignal.Notifications.requestPermission(true);
  }

  void _setupListeners() {
    OneSignal.Notifications.addClickListener((event) {
      if (kDebugMode) {
        debugPrint('NOTIFICATION CLICKED!');

        final title = event.notification.title;
        final body = event.notification.body;

        final additionalData = event.notification.additionalData;

        debugPrint('Title: $title');
        debugPrint('Body: $body');
        debugPrint('Additional Data: $additionalData');
      }

      // Deep-link into the booking / chat the push is about
      final data = event.notification.additionalData;
      if (data != null) {
        NotificationRouter.open(
          type: data['type']?.toString(),
          bookingId: data['bookingId']?.toString(),
          conversationId: data['conversationId']?.toString(),
        );
      }
    });

    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      if (kDebugMode) {
        debugPrint('NOTIFICATION RECEIVED IN FOREGROUND!');
        debugPrint('Notification: ${event.notification.jsonRepresentation()}');
      }

    });
  }

  /// Call after successful login
  void loginUser(String userId) {
    if (kDebugMode) {
      debugPrint('Logging user into OneSignal: $userId');
    }
    OneSignal.login(userId);
  }

  /// Call on logout
  void logoutUser() {
    if (kDebugMode) {
      debugPrint('Logging user out of OneSignal');
    }
    OneSignal.logout();
  }
}
