import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// payment option selection card
class PaymentOptionCard extends StatelessWidget {
  final VoidCallback onTap;
  final Widget icon;
  final String text;

  const PaymentOptionCard({
    super.key,
    required this.onTap,
    required this.icon,
    required this.text,
  });

  // build payment option widget
  @override
  Widget build(BuildContext context) {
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
            Assets.icons.arrowRight.svg(height: 24.h),
          ],
        ),
      ),
    );
  }
}

