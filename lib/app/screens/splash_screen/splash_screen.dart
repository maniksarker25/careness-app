import 'dart:async';

import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:carenes/app/data/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  navigateScreen() async {
    String token = await SharePrefsHelper.getString(AppConstants.bearerToken);
    bool? isEmployee = await SharePrefsHelper.getBool(AppConstants.isOwner);

    if (token.isEmpty) {
      Get.offAndToNamed(AppRoute.signInScreen);
    } else if (isEmployee == true) {
      Get.offAllNamed(AppRoute.homeScreen);
    } else {
      Get.offAllNamed(AppRoute.ownerHomeScreen);
    }
  }

  @override
  void initState() {
    super.initState();
    NotificationService().requestPermission();
    // short logo display only; the start-up work is already done in main()
    Timer(const Duration(milliseconds: 800), () {
      navigateScreen();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Center(
        child: Assets.images.carenesLogo.image(),
      ),
    );
  }
}
