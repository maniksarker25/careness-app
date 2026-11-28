import 'package:carenes/app/controller/owner_controller/owner_payment_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_account_screen/pay_on_shop/payment_screen/widgets/payment_option_card.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// shop owner payment options selection screen
class PaymentScreen extends StatelessWidget {
  PaymentScreen({super.key});

  final OwnerPaymentController paymentController =
      Get.find<OwnerPaymentController>();

  // build widget tree for payment options
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: AppStrings.payment.tr,
        iconData: Icons.arrow_back,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: AppStrings.selectPaymentMethod.tr,
                  color: AppColors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                  bottom: 20.h,
                ),

                // stripe payment method option
                // Wrapped in Obx because isStripConnect state triggers a loader during API execution
                Obx(() {
                  return paymentController.isStripConnect.value
                      ? const CustomLoader()
                      : PaymentOptionCard(
                          onTap: paymentController.adminPayStripe,
                          icon: Assets.images.stripe.image(height: 40.h),
                          text: AppStrings.stripe.tr,
                        );
                }),
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
