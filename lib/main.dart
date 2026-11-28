import 'dart:ui';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/core/dependency_injection/dependency.dart';
import 'package:carenes/app/global/helper/device_utils/device_utils.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/global/language/language_transalator.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:geolocator/geolocator.dart';
import 'app/data/services/socket_service.dart';
import 'app/data/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().init();
  await initializeDateFormatting(
      'de_DE', null); // Enable German locale for DateFormat
  timeago.setLocaleMessages('de', timeago.DeMessages());
  DeviceUtils.lockDevicePortrait();
  await SocketApi.init();
  DependencyInjection().dependencies();
  // Handle map/location permission at start (silent check only)
  try {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
  } catch (e) {
    debugPrint("Failed to handle map permission: $e");
  }

  // Stored language is read before the app is built; German is the default
  final bool isEnglish =
      await SharePrefsHelper.getBool(AppConstants.isEnglishLanguageSelected) ??
          false;
  runApp(MyApp(
    isEnglish: isEnglish,
  ));
}

class AppScrollBehavior extends MaterialScrollBehavior {
  // enable dragging across touch, mouse, trackpad, and stylus devices
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  // ensures always-scrollable bouncing physics across desktop and mobile platforms
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}

class MyApp extends StatelessWidget {
  final bool isEnglish;

  const MyApp({super.key, required this.isEnglish});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      child: GetMaterialApp(
        scrollBehavior: AppScrollBehavior(),
        initialBinding: DependencyInjection(),
        debugShowCheckedModeBanner: false,
        defaultTransition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 200),
        initialRoute: AppRoute.splashScreen,
        navigatorKey: Get.key,
        getPages: AppRoute.routes,
        locale: isEnglish ? const Locale("en", "US") : const Locale("de", "DE"),
        fallbackLocale: const Locale("en", "US"),
        supportedLocales: const [Locale("en", "US"), Locale("de", "DE")],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        translations: Language(),
      ),
    );
  }
}
