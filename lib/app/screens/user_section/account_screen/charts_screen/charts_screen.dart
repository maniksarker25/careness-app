import 'package:carenes/app/controller/chat_controller/chat_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/chat_list_model.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/widgets/chat_list_item_card.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/widgets/empty_conversations_widget.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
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
          backgroundColor: AppColors.white,
          appBar: CustomAppBar(
            // match account menu label ('Chat') for consistent screen naming
            appBarContent: AppStrings.chat.tr,
            iconData: Icons.arrow_back,
          ),
          body: RefreshIndicator(
            color: AppColors.primaryColor,
            onRefresh: () async {
              // Pull-to-refresh re-fetches the latest page 1 from REST
              controller.chatListPageController.refresh();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: PagedListView<int, ChatListModel>(
                pagingController: controller.chatListPageController,
                scrollController: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                reverse: false,
                builderDelegate: PagedChildBuilderDelegate<ChatListModel>(
                  firstPageProgressIndicatorBuilder: (_) =>
                      const CustomLoader(),
                  newPageProgressIndicatorBuilder: (_) => const CustomLoader(),
                  itemBuilder: (context, conversation, index) {
                    return ChatListItemCard(
                      conversation: conversation,
                    );
                  },
                  noItemsFoundIndicatorBuilder: (_) =>
                      const EmptyConversationsWidget(),
                  noMoreItemsIndicatorBuilder: (_) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
