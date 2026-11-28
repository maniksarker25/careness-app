import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:flutter/material.dart';

class DiscountFieldError extends StatelessWidget {
  final String message;
  const DiscountFieldError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: CustomText(
        text: message,
        fontSize: 12,
        color: Colors.red,
      ),
    );
  }
}
