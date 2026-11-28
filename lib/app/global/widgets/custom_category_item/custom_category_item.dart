import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomCategoryItemCard extends StatelessWidget {
  final String imageUrl;
  final String categoryName;
  final double height;
  final double width;
  final Color textColor;
  final VoidCallback? onTap;

  const CustomCategoryItemCard({
    super.key,
    required this.imageUrl,
    required this.categoryName,
    this.height = 80,
    this.width = 80,
    this.textColor = AppColors.bodyGrayLight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Tap action
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            /// ✅ Category Image (Network)
            CustomNetworkImage(
              boxShape: BoxShape.circle,
              imageUrl: imageUrl,
              height: height,
              width: width,
            ),

            /// ✅ Category Name
            SizedBox(
              width: 100.w,
              child: CustomText(
                text: categoryName,
                top: 8,
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: textColor,
                textAlign: TextAlign.center,
                overflow: TextOverflow.visible,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
