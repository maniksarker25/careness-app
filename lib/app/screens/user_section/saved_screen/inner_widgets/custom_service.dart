import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';


class CustomService extends StatelessWidget {
  final String id;
  final String serviceName;
  final double price;
  final double? discountPrice;
  final double duretionMinite;
  final bool isSelected;
  final VoidCallback onTap;

  const CustomService({
    super.key,
    required this.id,
    required this.serviceName,
    required this.price,
    this.discountPrice,
    required this.duretionMinite,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = AppColors.primaryColor;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: EdgeInsets.fromLTRB(4.w, 6.h, 16.w, 6.h),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withValues(alpha: 0.04) : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected ? activeColor : Colors.grey[200]!,
              width: isSelected ? 1.8.w : 1.0.w,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? activeColor.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.02),
                blurRadius: isSelected ? 8.r : 4.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: Row(
            children: [
              // Custom checkbox/circle selection indicator
              SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22.r,
                height: 22.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? activeColor : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? activeColor : Colors.grey[400]!,
                    width: 1.5.w,
                  ),
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        size: 14.r,
                        color: Colors.white,
                      )
                    : null,
              ),
                ),
              ),
              SizedBox(width: 8.w),
              // Service Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: serviceName,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AppColors.black,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 14.r,
                          color: AppColors.bodyGrayMedium,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          text: "${duretionMinite.toInt()} ${'Min'.tr}",
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: AppColors.bodyGrayMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.w),
              // price formatted following German convention (e.g., '25,00 €')
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (discountPrice != null && discountPrice! < price)
                    Text(
                      DateConverter.formatPrice(price),
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        fontSize: 12,
                        color: AppColors.bodyGrayMedium,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  CustomText(
                    text: DateConverter.formatPrice(discountPrice ?? price),
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: isSelected ? activeColor : AppColors.black,
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
