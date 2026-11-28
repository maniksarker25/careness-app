import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OwnerEmptyConversationsWidget extends StatelessWidget {
  const OwnerEmptyConversationsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 64,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          CustomText(
            text: 'No conversations yet'.tr,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[500]!,
          ),
        ],
      ),
    );
  }
}
