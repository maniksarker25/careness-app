import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/messaging_screen/widgets/chat_app_bar_title.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/messaging_screen/widgets/empty_messages_widget.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/messaging_screen/widgets/message_bubble_item.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/messaging_screen/widgets/message_input_bar.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/massage_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';

class MessagingScreen extends StatefulWidget {
  const MessagingScreen({super.key});

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  final ScrollController _scrollController = ScrollController();

  SocketChatController _getChatController() {
    return Get.isRegistered<SocketChatController>()
        ? Get.find<SocketChatController>()
        : Get.put(SocketChatController());
  }

  @override
  void initState() {
    super.initState();
    // Resolve conversation parameters passed via Get.arguments and prepare chat session immediately
    final args = Get.arguments;
    if (args != null && args is Map) {
      final String? convId = args['conversationId']?.toString();
      final String receiverId =
          (args['receiverProfileId'] ?? args['clientId'] ?? "").toString();
      final String? receiverName = args['receiverName']?.toString();
      final String? receiverImage = args['receiverImage']?.toString();
      final bool isFromShopBooking = args['isFromShopBooking'] == true;

      _getChatController().openConversation(
        conversationId: convId,
        receiverProfileId: receiverId,
        receiverName: receiverName,
        receiverImage: receiverImage,
        isFromShopBooking: isFromShopBooking,
      );
    }
  }

  @override
  void dispose() {
    // Notify chat controller that user has navigated away from this conversation
    if (Get.isRegistered<SocketChatController>()) {
      _getChatController().leaveMessagingScreen();
    }
    _scrollController.dispose();
    super.dispose();
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (_sameDay(day, now)) return "Today".tr;
    if (_sameDay(day, now.subtract(const Duration(days: 1)))) {
      return "Yesterday".tr;
    }
    return DateFormat('dd.MM.yyyy').format(day);
  }

  Widget _dateSeparator(DateTime day) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            _dayLabel(day),
            style: TextStyle(
              fontSize: 12.w,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }

  /// screen build method
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SocketChatController>(
      init: _getChatController(),
      builder: (controller) {
        final String title = controller.receiverUser.value?.name ?? "";

        return Scaffold(
          backgroundColor: const Color(0xFFF9FAFB),
          appBar: CustomAppBar(
            customTitle: ChatAppBarTitle(title: title),
            iconData: Icons.arrow_back,
          ),
          body: Column(
            children: [
              // Mount PagedListView directly so infinite_scroll_pagination triggers its request listener
              Expanded(
                child: PagedListView<int, Message>(
                  pagingController: controller.massagePageController,
                  scrollController: _scrollController,
                  reverse: true,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  builderDelegate: PagedChildBuilderDelegate<Message>(
                    firstPageProgressIndicatorBuilder: (_) =>
                        const CustomLoader(),
                    newPageProgressIndicatorBuilder: (_) =>
                        const CustomLoader(),
                    itemBuilder: (context, message, index) {
                      final bool isMe =
                          message.isMyMessage ?? controller.checkIsMe(message.msgByUserId);
                      final String? receiverPic =
                          controller.receiverUser.value?.profileImage;

                      final bubble = MessageBubbleItem(
                        message: message,
                        isMe: isMe,
                        receiverProfilePic: receiverPic,
                      );

                      // the list is reversed: the next index is the older message
                      final items =
                          controller.massagePageController.itemList ?? [];
                      final DateTime? day = message.createdAt?.toLocal();
                      final DateTime? olderDay = index + 1 < items.length
                          ? items[index + 1].createdAt?.toLocal()
                          : null;
                      final bool isOldest = index + 1 >= items.length &&
                          controller.massagePageController.nextPageKey == null;
                      final bool showSeparator = day != null &&
                          (isOldest ||
                              (olderDay != null && !_sameDay(day, olderDay)));
                      if (!showSeparator) return bubble;

                      // the first day message of each day gets a chip above it
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _dateSeparator(day),
                          bubble,
                        ],
                      );
                    },
                    noItemsFoundIndicatorBuilder: (_) =>
                        const EmptyMessagesWidget(),
                    noMoreItemsIndicatorBuilder: (_) =>
                        const SizedBox.shrink(),
                  ),
                ),
              ),

              // Text and attachments composer bar
              const MessageInputBar(),
            ],
          ),
        );
      },
    );
  }
}
