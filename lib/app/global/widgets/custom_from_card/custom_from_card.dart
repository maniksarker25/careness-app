import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';

class CustomFromCard extends StatelessWidget {
  final String title;
  final String? hinText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final bool isPassword;
  final bool isRead;
  final bool? isBgColor;
  final int? maxLine;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final VoidCallback? onTap;

  const CustomFromCard({
    super.key,
    required this.title,
    required this.controller,
    required this.validator,
    this.isPassword = false,
    this.isRead = false,
    this.hinText,
    this.maxLine,
    this.isBgColor = false,
    this.suffixIcon,
    this.prefixIcon,
    this.textInputAction,
    this.keyboardType,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          color: AppColors.secondaryDark,
          text: title,
          fontWeight: FontWeight.w500,
          fontSize: 16,
          bottom: 8,
        ),
        CustomTextField(
          onTap: onTap,
          textInputAction: textInputAction ?? TextInputAction.next,
          suffixIcon: suffixIcon,
          prefixIcon: prefixIcon,
          maxLines: isPassword
              ? 1
              : (maxLine ?? 1), // Ensure single line for password
          hintStyle: const TextStyle(color: AppColors.secondaryDark),
          readOnly: isRead,
          validator: validator,
          isPassword: isPassword,
          textEditingController: controller,
          hintText: hinText,
          inputTextStyle: const TextStyle(color: AppColors.secondaryDark),
          fillColor: isBgColor == true ? AppColors.white : AppColors.white,
          fieldBorderColor: AppColors.bodyGrayLight,
          keyboardType: keyboardType ??
              (isPassword ? TextInputType.visiblePassword : TextInputType.text),
        ),
      ],
    );
  }
}
