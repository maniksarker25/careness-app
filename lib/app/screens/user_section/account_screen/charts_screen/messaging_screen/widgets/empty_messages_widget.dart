import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class EmptyMessagesWidget extends StatelessWidget {
  const EmptyMessagesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 64.r,
            color: Colors.grey[300],
          ),
          SizedBox(height: 16.h),
          CustomText(
            text: 'No messages yet'.tr,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[500]!,
          ),
        ],
      ),
    );
  }
}
