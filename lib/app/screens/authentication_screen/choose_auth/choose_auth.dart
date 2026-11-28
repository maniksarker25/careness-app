import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';

import 'package:carenes/app/utils/app_constants.dart';

class ChooseAuth extends StatefulWidget {
  const ChooseAuth({super.key});

  @override
  _ChooseAuthState createState() => _ChooseAuthState();
}

class _ChooseAuthState extends State<ChooseAuth> {
  final UserRole role = UserRole.parse(Get.arguments);

  // @override
  // void initState() {
  //   super.initState();
  //   // Initialize the YouTube Player Controller
  //   _controller = YoutubePlayerController(
  //     initialVideoId: YoutubePlayer.convertUrlToId(
  //       'https://www.youtube.com/watch?v=-FnrCZJw6TE',
  //     )!, // Extract the video ID from the YouTube URL
  //     flags: const YoutubePlayerFlags(
  //       autoPlay: false, // Start playing automatically
  //       mute: false, // Don't mute by default
  //       loop: true, // Loop the video
  //     ),
  //   );
  // }
  //
  // @override
  // void dispose() {
  //   _controller.dispose(); // Dispose the controller to stop the video
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 100),
          child: Column(
            children: [
              SizedBox(
                height: 250.h,
              ),
              CustomButton(
                textColor: AppColors.primaryColor,
                fillColor: AppColors.white,
                onTap: () {
                  // _controller.pause(); // Stop the video
                  Get.toNamed(
                    AppRoute.signInScreen,
                    arguments: {'role': role},
                  );
                },
                title: AppStrings.login.tr,
              ),
              const SizedBox(height: 20), // Space between the buttons
              // ================= Sign Up Button =================
              CustomButton(
                onTap: () {
                  // _controller.pause(); // Stop the video
                  Get.toNamed(
                    AppRoute.signUpScreen,
                    arguments: {'role': role},
                  );
                },
                title: AppStrings.signUp.tr,
              ),
            ],
          ),
        )
        // Stack(
        //   children: [
        //     // ================= Background YouTube Video =================
        //     YoutubePlayerBuilder(
        //       player: YoutubePlayer(controller: _controller),
        //       builder: (context, player) {
        //         return Stack(
        //           children: [
        //             SizedBox.expand(child: player), // Display YouTube video as background
        //
        //             // ================= Overlay for Buttons =================
        //             Positioned(
        //               bottom: 80,
        //               right: 10,
        //               left: 10,
        //               child: Padding(
        //                 padding: const EdgeInsets.symmetric(horizontal: 16),
        //                 child: Column(
        //                   mainAxisAlignment: MainAxisAlignment.center,
        //                   children: [
        //                     // ================= Login Button =================
        //                     CustomButton(
        //                       textColor: AppColors.primaryColor,
        //                       fillColor: AppColors.white,
        //                       onTap: () {
        //                         _controller.pause(); // Stop the video
        //                         Get.toNamed(
        //                           AppRoute.signInScreen,
        //                           arguments: {'role': role},
        //                         );
        //                       },
        //                       title: AppStrings.login.tr,
        //                     ),
        //                     const SizedBox(height: 20), // Space between the buttons
        //                     // ================= Sign Up Button =================
        //                     CustomButton(
        //                       onTap: () {
        //                         _controller.pause(); // Stop the video
        //                         Get.toNamed(
        //                           AppRoute.signUpScreen,
        //                           arguments: {'role': role},
        //                         );
        //                       },
        //                       title: AppStrings.signUp.tr,
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ),
        //           ],
        //         );
        //       },
        //     ),
        //   ],
        // ),
        );
  }
}
