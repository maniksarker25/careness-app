import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class CustomRichTextLink extends StatelessWidget {
  final String firstText;
  final String linkText;
  final Color firstTextColor;
  final Color linkTextColor;
  final double fontSize;
  final VoidCallback onTap;
  final TextAlign textAlign;

  const CustomRichTextLink({
    super.key,
    required this.firstText,
    required this.linkText,
    this.firstTextColor = AppColors.secondaryDark,
    this.linkTextColor = AppColors.primaryColor,
    this.fontSize = 14.0,
    this.textAlign = TextAlign.center,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Widget textWidget = RichText(
      textAlign: textAlign,
      maxLines: 2,
      text: TextSpan(
        children: <TextSpan>[
          TextSpan(
            text: firstText.isEmpty || firstText.endsWith(' ')
                ? firstText
                : '$firstText ',
            style: TextStyle(
              color: firstTextColor,
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
            ),
          ),
          TextSpan(
            text: linkText,
            style: TextStyle(
              color: linkTextColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTap,
          ),
        ],
      ),
    );

    // Center only when asked, to avoid spacing issues in flex parents
    if (textAlign == TextAlign.center) {
      return Center(
        child: textWidget,
      );
    }
    return textWidget;
  }
}
