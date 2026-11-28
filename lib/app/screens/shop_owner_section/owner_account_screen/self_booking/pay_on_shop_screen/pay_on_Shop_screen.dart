import 'package:carenes/app/controller/owner_controller/self_booking_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class PayOnShopScreen extends StatelessWidget {
  PayOnShopScreen({super.key});

  final SelfBookingController bookingController =
      Get.find<SelfBookingController>();

  final String staffId = Get.arguments[0];
  final Set<String> serviceId = Get.arguments[1];
  final String shopId = Get.arguments[2];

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
            return Obx(() {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 32.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),
  
                    /// =================== Pay on shop Button ===================
  
                    bookingController.isSelfBooking.value
                        ? const CustomLoader()
                        : _buildPaymentOption(
                            onTap: () {
                              bookingController.createSelfBooking(
                                  staffId, serviceId, shopId, 'pay-on-shop');
                            },
                            icon: Assets.icons.payOnShop.svg(height: 20.h),
                            // comply with § 312j(3) BGB requiring clear formulation of payment obligation
                            text: AppStrings.bookWithObligationToPay.tr,
                          ),
                  ],
                ),
              );
            });
          },
        ),
      );
  }

  Widget _buildPaymentOption(
      {required VoidCallback onTap,
      required Widget icon,
      required String text}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.bodyGrayLight),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            icon,
            SizedBox(width: 10.w),
            CustomText(
              text: text,
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
            const Spacer(),
            Assets.icons.arrowRight.svg(height: 24.h)
          ],
        ),
      ),
    );
  }
}
