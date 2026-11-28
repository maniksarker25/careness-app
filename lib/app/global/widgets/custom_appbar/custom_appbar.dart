import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final double appBarHeight;
  final double? appBarWidth;
  final Color appBarBgColor;
  final String? appBarContent;
  final Widget? customTitle;
  final IconData? iconData;
  final bool isIcon;
  final VoidCallback? onTap;
  final VoidCallback? onBackTap;
  final VoidCallback? onTrailingTap;

  const CustomAppBar({
    this.appBarHeight = 64,
    this.appBarWidth,
    this.appBarBgColor = AppColors.white,
    this.appBarContent,
    this.customTitle,
    super.key,
    this.iconData,
    this.isIcon = false,
    this.onTap,
    this.onBackTap,
    this.onTrailingTap,
  });

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size(appBarWidth ?? double.infinity, appBarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      surfaceTintColor: Colors.transparent,
      backgroundColor: widget.appBarBgColor,
      automaticallyImplyLeading: false,
      title: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Optional back button if iconData is provided
            if (widget.iconData != null)
              IconButton(
                icon: Icon(widget.iconData),
                color: AppColors.black,
                onPressed: () {
                  if (widget.onBackTap != null) {
                    widget.onBackTap!();
                  } else if (!widget.isIcon && widget.onTap != null) {
                    widget.onTap!();
                  } else {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Get.back();
                    }
                  }
                },
              ),
            // Display custom title widget or text content
            if (widget.customTitle != null)
              Expanded(
                child: Center(child: widget.customTitle!),
              )
            else if (widget.appBarContent != null)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: CustomText(
                    text: widget.appBarContent!,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w500,
                    fontSize: 22,
                    color: AppColors.black,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ),

            if (!widget.isIcon) const Text('      '),

            // Conditionally display the icon based on isIcon
            if (widget.isIcon)
              GestureDetector(
                onTap: widget.onTrailingTap ?? widget.onTap,
                child: Assets.icons.editPencil.svg(),
              ),
          ],
        ),
      ),
    );
  }
}
