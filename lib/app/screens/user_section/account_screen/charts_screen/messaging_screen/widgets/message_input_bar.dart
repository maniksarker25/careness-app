import 'dart:io';

import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class MessageInputBar extends StatelessWidget {
  const MessageInputBar({super.key});

  @override
  Widget build(BuildContext context) {
    final SocketChatController controller = Get.find<SocketChatController>();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 10.h,
        bottom: MediaQuery.of(context).padding.bottom > 0
            ? MediaQuery.of(context).padding.bottom + 8.h
            : 12.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Selected media thumbnails strip
          Obx(
            () {
              if (controller.multiImageFiles.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: SizedBox(
                  height: 80.h,
                  child: ListView.builder(
                    itemCount: controller.multiImageFiles.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final File file = controller.multiImageFiles[index];
                      return Container(
                        margin: EdgeInsets.only(right: 12.w),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: Image.file(
                                file,
                                height: 80.h,
                                width: 80.h,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: -6.h,
                              right: -6.w,
                              child: GestureDetector(
                                onTap: () => controller.deleteImage(index),
                                child: Container(
                                  padding: EdgeInsets.all(4.r),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: 14.r,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),

          // Message input and action buttons
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  textInputAction: TextInputAction.send,
                  onFieldSubmitted: (_) => controller.sendMessage(),
                  hintText: "Write your message".tr,
                  fieldBorderColor: Colors.grey[200]!,
                  fillColor: Colors.grey[50],
                  isRadius: true,
                  textEditingController: controller.messageController,
                  suffixIcon: IconButton(
                    onPressed: () => controller.chooseMultiImage(),
                    icon: const Icon(
                      Icons.camera_alt_rounded,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),

              // Dispatch send button
              Obx(() {
                final bool hasText = !controller.isMessageEmpty.value;
                final bool hasImages = controller.multiImageFiles.isNotEmpty;
                final bool isBusy = controller.isSendingMessage.value ||
                    controller.imageIsLoading.value;
                final bool isEnabled = (hasText || hasImages) && !isBusy;

                return GestureDetector(
                  onTap: isEnabled ? () => controller.sendMessage() : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 44.r,
                    width: 44.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isEnabled
                          ? AppColors.primaryColor
                          : Colors.grey[300],
                      boxShadow: isEnabled
                          ? [
                              BoxShadow(
                                color: AppColors.primaryColor
                                    .withValues(alpha: 0.25),
                                blurRadius: 8.r,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : [],
                    ),
                    child: isBusy
                        ? Padding(
                            padding: EdgeInsets.all(12.r),
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            size: 20.r,
                            color: Colors.white,
                          ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}
