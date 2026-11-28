import 'package:carenes/app/data/services/notification_router.dart';
import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

/// A singleton service to manage OneSignal push notifications.
class NotificationService {
  // Private constructor
  NotificationService._internal();

  // Single instance
  static final NotificationService _instance = NotificationService._internal();

  // Factory constructor to return the same instance
  factory NotificationService() => _instance;

  /// Retrieves the OneSignal App ID.
  String get _oneSignalAppId => '34753809-7890-429d-b279-f8f8dc3357ba';

  /// Initializes the OneSignal SDK and sets up the necessary listeners.
  /// This should be called right after [WidgetsFlutterBinding.ensureInitialized] in main.dart.
  Future<void> init() async {
    // 1. Enable verbose logging in debug mode to trace network and lifecycle events
    if (kDebugMode) {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    }

    // 2. Initialize the SDK with your App ID
    OneSignal.initialize(_oneSignalAppId);

    // 4. Setup listeners
    _setupListeners();

    // 5. Log the OneSignal Push Subscription ID (Player ID) to the console
    OneSignal.User.pushSubscription.addObserver((state) {
      if (kDebugMode &&
          state.current.id != null &&
          state.current.id!.isNotEmpty) {
        debugPrint('================================================');
        debugPrint('OneSignal Push Subscription ID: ${state.current.id}');
        debugPrint('================================================');
      }
    });

    // Also log it immediately in case it's already available
    if (kDebugMode && OneSignal.User.pushSubscription.id != null) {
      debugPrint('================================================');
      debugPrint(
          'Current OneSignal Push ID: ${OneSignal.User.pushSubscription.id}');
      debugPrint('================================================');
    }
  }

  /// Prompts the user for push notification permissions.
  /// Call this from the Splash Screen to ensure the UI context exists.
  Future<void> requestPermission() async {
    await OneSignal.Notifications.requestPermission(true);
  }

  /// Configures the click and foreground display listeners
  void _setupListeners() {
    // Listener for when a user taps on a push notification
    OneSignal.Notifications.addClickListener((event) {
      if (kDebugMode) {
        debugPrint('NOTIFICATION CLICKED!');

        // Extract basic notification payload
        final title = event.notification.title;
        final body = event.notification.body;

        // Extract custom additional data from the payload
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

    // Listener for when a notification arrives while the app is in the foreground
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      if (kDebugMode) {
        debugPrint('NOTIFICATION RECEIVED IN FOREGROUND!');
        debugPrint('Notification: ${event.notification.jsonRepresentation()}');
      }

      // You can call event.preventDefault() to stop the notification from popping up
      // and handle it silently, but for now we let it display normally.

      // Example: prevent display if user is currently on the chat screen
      // event.preventDefault();
    });
  }

  /// Binds the current user's database ID to OneSignal's identity system.
  /// Call this when the user successfully logs in.
  void loginUser(String userId) {
    if (kDebugMode) {
      debugPrint('Logging user into OneSignal: $userId');
    }
    OneSignal.login(userId);
  }

  /// Unbinds the user identity from OneSignal.
  /// Call this when the user logs out.
  void logoutUser() {
    if (kDebugMode) {
      debugPrint('Logging user out of OneSignal');
    }
    OneSignal.logout();
  }
}
