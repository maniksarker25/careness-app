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
import 'app/data/services/socket_service.dart';
import 'app/data/services/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  DeviceUtils.lockDevicePortrait();
  timeago.setLocaleMessages('de', timeago.DeMessages());

  // independent start-up work runs in parallel; location is asked on the home screen
  late final bool isEnglish;
  await Future.wait<void>([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    NotificationService().init(),
    initializeDateFormatting('de_DE', null),
    SocketApi.init(),
    SharePrefsHelper.getBool(AppConstants.isEnglishLanguageSelected)
        .then((value) => isEnglish = value ?? false), // German is default
  ]);
  DependencyInjection().dependencies();

  runApp(MyApp(
    isEnglish: isEnglish,
  ));
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  // Always-scrollable bouncing physics on all platforms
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
