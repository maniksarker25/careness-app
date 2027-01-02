import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';

class CustomAccountRow extends StatelessWidget {
  final String text;
  final Widget? icon;
  final VoidCallback? onTap;
  final bool isColor;
  final bool isArrow;

  const CustomAccountRow({
    super.key,
    required this.text,
    this.icon,
    this.onTap,
    this.isColor = true,
    this.isArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(
            color: AppColors.bodyGrayLight,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Row(
          children: [
            icon ?? Assets.icons.profile.svg(),
            const SizedBox(width: 17),
            Expanded(
              child: Text(
                maxLines: 2,
                text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  overflow: TextOverflow.ellipsis,
                  color: isColor ? AppColors.black : AppColors.warning,
                ),
              ),
            ),
            if (isArrow) ...[
              const SizedBox(width: 12),
              Assets.icons.arrowRight.svg(),
            ],
          ],
        ),
      ),
    );
  }
}
