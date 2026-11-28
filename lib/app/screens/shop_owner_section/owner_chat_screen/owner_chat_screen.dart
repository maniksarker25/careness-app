import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/owner_nav_bar/owner_nav_bar.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_chat_screen/widgets/owner_chat_list_item_card.dart';
import 'package:carenes/app/screens/shop_owner_section/owner_chat_screen/widgets/owner_empty_conversations_widget.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/chat_list_model.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class OwnerChatScreen extends StatefulWidget {
  const OwnerChatScreen({super.key});

  @override
  State<OwnerChatScreen> createState() => _OwnerChatScreenState();
}

class _OwnerChatScreenState extends State<OwnerChatScreen> {
  final ScrollController _scrollController = ScrollController();

  SocketChatController _getChatController() {
    return Get.isRegistered<SocketChatController>()
        ? Get.find<SocketChatController>()
        : Get.put(SocketChatController());
  }

  @override
  void initState() {
    super.initState();
    // Refresh conversations list only if already populated from a prior session
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final SocketChatController controller = _getChatController();
      if (controller.chatListPageController.itemList != null) {
        controller.resetChatList();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// screen build method
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SocketChatController>(
      init: _getChatController(),
      builder: (controller) {
        return Scaffold(
          extendBody: true,
          backgroundColor: AppColors.white,
          bottomNavigationBar: const OwnerNavBar(currentIndex: 1),
          appBar: CustomAppBar(
            // match bottom navigation tab label ('Chat') for consistent screen naming
            appBarContent: AppStrings.chat.tr,
          ),
          body: RefreshIndicator(
            color: AppColors.primaryColor,
            onRefresh: () async {
              // Pull-to-refresh re-fetches the latest page 1 from REST
              controller.chatListPageController.refresh();
            },
            child: PagedListView<int, ChatListModel>(
              padding: EdgeInsets.only(
                left: 8.w,
                right: 8.w,
                top: 8.h,
                bottom: 120.h,
              ),
              pagingController: controller.chatListPageController,
              scrollController: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              reverse: false,
              builderDelegate: PagedChildBuilderDelegate<ChatListModel>(
                firstPageProgressIndicatorBuilder: (_) => const CustomLoader(),
                newPageProgressIndicatorBuilder: (_) => const CustomLoader(),
                itemBuilder: (context, conversation, index) {
                  return OwnerChatListItemCard(
                    conversation: conversation,
                  );
                },
                noItemsFoundIndicatorBuilder: (_) =>
                    const OwnerEmptyConversationsWidget(),
                noMoreItemsIndicatorBuilder: (_) => const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
    );
  }
}
