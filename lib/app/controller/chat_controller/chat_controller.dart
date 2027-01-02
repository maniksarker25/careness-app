import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:carenes/app/data/services/api_check.dart';
import 'package:carenes/app/data/services/api_client.dart';
import 'package:carenes/app/data/services/app_url.dart';
import 'package:carenes/app/data/services/socket_service.dart';
import 'package:carenes/app/global/helper/local_db/local_db.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/chat_list_model.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/fileupload_response_model.dart';
import 'package:carenes/app/screens/user_section/account_screen/charts_screen/model/massage_model.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../profile_controller.dart';

class SocketChatController extends GetxController {
  final RxString userId = "".obs;
  final RxString profileId = "".obs;

  final RxnString currentConversationId = RxnString();
  final RxnString currentReceiverProfileId = RxnString();
  final Rxn<UserData> receiverUser = Rxn<UserData>();
  final RxBool isMessagesLoaded = false.obs;
  final RxBool isFromShopBookingMode = false.obs;

  final RxInt totalUnseenConversation = 0.obs;
  final RxSet<String> onlineUserIds = <String>{}.obs;

  final RxMap<String, bool> typingUsers = <String, bool>{}.obs;
  final Map<String, Timer> _typingSafetyTimers = {};
  Timer? _typingThrottleTimer;
  Timer? _typingIdleTimer;

  final TextEditingController messageController = TextEditingController();
  final RxBool isMessageEmpty = true.obs;
  final RxBool isSendingMessage = false.obs;
  final RxBool imageIsLoading = false.obs;
  final RxList<File> multiImageFiles = <File>[].obs;
  final RxList<String> images = <String>[].obs;

  late PagingController<int, ChatListModel> chatListPageController;
  late PagingController<int, Message> massagePageController;

  static const int _chatListPageSize = 10;
  static const int _messagesPageSize = 20;

  // Avoids registering the connect listener twice
  bool _isChatConnectListenerAttached = false;

  // Kept so onClose can remove exactly this listener
  late final void Function(dynamic) _connectHandler =
      (_) => _onSocketConnected();

  @override
  void onInit() {
    super.onInit();
    _initPagingControllers();

    messageController.addListener(_handleMessageInputChanged);

    reconnectSocket();
  }

  void _initPagingControllers() {
    chatListPageController = PagingController(firstPageKey: 1);
    massagePageController = PagingController(firstPageKey: 1);

    chatListPageController.addPageRequestListener(fetchChatListPage);
    massagePageController.addPageRequestListener(fetchMessagesPage);
  }

  // Throttle typing events to respect the backend rate limit
  void _handleMessageInputChanged() {
    final String text = messageController.text;
    final bool isEmpty = text.trim().isEmpty;
    isMessageEmpty.value = isEmpty;

    final String? receiver = currentReceiverProfileId.value;
    if (receiver == null || receiver.isEmpty) return;

    if (!isEmpty) {
      // Throttled: at most one typing: true per 2.5s
      if (_typingThrottleTimer == null || !_typingThrottleTimer!.isActive) {
        SocketApi.sendTyping(receiverProfileId: receiver, isTyping: true);
        _typingThrottleTimer = Timer(const Duration(milliseconds: 2500), () {});
      }

      // Emit typing: false after 3s idle
      _typingIdleTimer?.cancel();
      _typingIdleTimer = Timer(const Duration(seconds: 3), () {
        SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);
      });
    } else {
      _typingIdleTimer?.cancel();
      SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);
    }
  }

  /// Clear all chat state on logout so nothing leaks into the next session
  void clearSession() {
    userId.value = "";
    profileId.value = "";
    currentConversationId.value = null;
    currentReceiverProfileId.value = null;
    receiverUser.value = null;
    isMessagesLoaded.value = false;
    isFromShopBookingMode.value = false;
    totalUnseenConversation.value = 0;
    onlineUserIds.clear();
    typingUsers.clear();
    _typingIdleTimer?.cancel();
    _typingThrottleTimer?.cancel();
    for (final timer in _typingSafetyTimers.values) {
      timer.cancel();
    }
    _typingSafetyTimers.clear();
    messageController.clear();
    images.clear();
    multiImageFiles.clear();
    _isChatConnectListenerAttached = false;
    try {
      chatListPageController.itemList = null;
      massagePageController.itemList = null;
    } catch (_) {}
    update();
  }

  Future<void> loadLocalUserIds() async {
    final String storedUser =
        await SharePrefsHelper.getString(AppConstants.userId);
    final String storedProfile =
        await SharePrefsHelper.getString(AppConstants.profileID);
    final String storedShop =
        await SharePrefsHelper.getString(AppConstants.shopId);

    if (storedUser.isNotEmpty && storedUser != "null") {
      userId.value = storedUser;
    } else {
      userId.value = "";
    }
    if (storedProfile.isNotEmpty && storedProfile != "null") {
      profileId.value = storedProfile;
    } else if (storedShop.isNotEmpty && storedShop != "null") {
      profileId.value = storedShop;
    } else {
      profileId.value = "";
    }

    // Fallback if storage is not synced yet
    if (Get.isRegistered<ProfileController>()) {
      final p = Get.find<ProfileController>().profileData.value;
      if (profileId.value.isEmpty && p.id != null && p.id!.isNotEmpty) {
        profileId.value = p.id!;
        await SharePrefsHelper.setString(AppConstants.profileID, p.id!);
      }
      if (userId.value.isEmpty && p.user != null && p.user!.isNotEmpty) {
        userId.value = p.user!;
        await SharePrefsHelper.setString(AppConstants.userId, p.user!);
      }
    }
  }

  // Connect once after login / token update and register listeners
  Future<void> reconnectSocket({String? token}) async {
    await loadLocalUserIds();

    final String activeToken =
        (token != null && token.isNotEmpty && token != "null")
            ? token
            : await SharePrefsHelper.getString(AppConstants.bearerToken);

    if (activeToken.isEmpty || activeToken == "null") {
      debugPrint(
        "ChatController: No access token found. Socket will not connect.",
      );
      return;
    }

    await SocketApi.init(token: activeToken);
    _registerSocketListeners();

    if (SocketApi.socket?.connected == true) {
      _onSocketConnected();
    }

    // No off('connect'): SocketApi's own lifecycle listeners must survive
    if (!_isChatConnectListenerAttached) {
      SocketApi.socket?.off('connect', _connectHandler);
      SocketApi.socket?.on('connect', _connectHandler);
      _isChatConnectListenerAttached = true;
    }
  }

  void _onSocketConnected() {
    debugPrint("🟢 [SOCKET] ChatController: Socket connected, refreshing chat list...");
    // Re-fetch after (re)connect to cover events missed while offline
    refreshChatList();
    if (currentConversationId.value != null &&
        currentConversationId.value!.isNotEmpty) {
      if (massagePageController.itemList == null) {
        massagePageController.refresh();
      } else {
        fetchMessagesPage(1, silent: true);
      }
      SocketApi.markSeen(currentConversationId.value!);
    }
  }

  void _registerSocketListeners() {
    final socket = SocketApi.socket;
    if (socket == null) return;

    socket.off('message:new');
    socket.off('conversation:update');
    socket.off('message:seen');
    socket.off('conversation:seen');
    socket.off('typing');
    socket.off('totalUnseenConversation');
    socket.off('onlineUser');
    socket.off('socket-error');

    socket.on('message:new', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleIncomingNewMessage(Map<String, dynamic>.from(data));
    });

    socket.on('conversation:update', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleConversationUpdate(Map<String, dynamic>.from(data));
    });

    // Counterpart read my messages
    socket.on('message:seen', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleMessagesSeenByCounterpart(Map<String, dynamic>.from(data));
    });

    // Seen by myself on another device
    socket.on('conversation:seen', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleConversationSeenByMe(Map<String, dynamic>.from(data));
    });

    socket.on('typing', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleIncomingTyping(Map<String, dynamic>.from(data));
    });

    socket.on('totalUnseenConversation', (dynamic data) {
      _handleTotalUnseenBadge(data);
    });

    socket.on('onlineUser', (dynamic data) {
      _handleOnlineUsers(data);
    });

    socket.on('socket-error', (dynamic data) {
      if (data != null && data is Map) {
        final String? msg = data['message']?.toString();
        if (msg != null && msg.isNotEmpty && kDebugMode) {
          debugPrint("🚨 Socket error received: $msg");
        }
      }
    });
  }

  void _handleIncomingNewMessage(Map<String, dynamic> data) {
    try {
      final Message newMessage = Message.fromJson(data);

      // The message arrived, so drop the typing indicator
      if (newMessage.msgByUserId != null) {
        _setTypingState(newMessage.msgByUserId!, false);
      }

      // Is this the conversation currently on screen?
      final String? activeConvId = currentConversationId.value;
      if (activeConvId != null &&
          activeConvId.isNotEmpty &&
          newMessage.conversationId == activeConvId) {
        final currentMessages =
            List<Message>.from(massagePageController.itemList ?? []);

        if (!currentMessages.any((m) => m.id == newMessage.id)) {
          // Reversed ListView: index 0 is the newest message
          currentMessages.insert(0, newMessage);
          massagePageController.itemList = currentMessages;
          update();

          if (!checkIsMe(newMessage.msgByUserId)) {
            SocketApi.markSeen(activeConvId);
          }
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error processing message:new: $e");
    }
  }

  /// Update the chat list row from conversation:update without refetching
  void _handleConversationUpdate(Map<String, dynamic> data) {
    try {
      final String? convId = data['conversationId']?.toString();
      if (convId == null || convId.isEmpty) return;

      final int unreadDelta = (data['unreadDelta'] as num?)?.toInt() ?? 0;
      Message? lastMsg;
      if (data['lastMessage'] != null && data['lastMessage'] is Map) {
        lastMsg = Message.fromJson(
          Map<String, dynamic>.from(data['lastMessage'] as Map),
        );
      }

      UserData? userData;
      if (data['userData'] != null && data['userData'] is Map) {
        userData = UserData.fromJson(
          Map<String, dynamic>.from(data['userData'] as Map),
        );
      }

      final currentList =
          List<ChatListModel>.from(chatListPageController.itemList ?? []);
      final int existingIndex = currentList.indexWhere((c) => c.id == convId);

      // Open conversation stays at 0 unread
      final bool isCurrentOpen = currentConversationId.value == convId;

      if (existingIndex != -1) {
        final existing = currentList[existingIndex];
        final int currentUnseen = existing.unseenMsg ?? 0;
        final int newUnseen = isCurrentOpen ? 0 : (currentUnseen + unreadDelta);

        final updatedItem = existing.copyWith(
          lastMessage: lastMsg ?? existing.lastMessage,
          lastMessageAt: lastMsg?.createdAt ?? DateTime.now(),
          unseenMsg: newUnseen,
          userData: userData ?? existing.userData,
        );

        currentList.removeWhere((c) => c.id == convId);
        currentList.insert(0, updatedItem);
      } else {
        final newItem = ChatListModel(
          id: convId,
          lastMessage: lastMsg,
          lastMessageAt: lastMsg?.createdAt ?? DateTime.now(),
          unseenMsg: isCurrentOpen ? 0 : unreadDelta,
          userData: userData,
        );
        currentList.removeWhere((c) => c.id == convId);
        currentList.insert(0, newItem);
      }

      chatListPageController.itemList = currentList;
      safeUpdate();
    } catch (e) {
      if (kDebugMode) debugPrint("Error in conversation:update: $e");
    }
  }

  /// Marks my sent messages as read
  void _handleMessagesSeenByCounterpart(Map<String, dynamic> data) {
    try {
      final String? convId = data['conversationId']?.toString();
      if (convId == null) return;

      if (currentConversationId.value == convId) {
        final currentMessages =
            List<Message>.from(massagePageController.itemList ?? []);
        bool hasChanges = false;

        for (int i = 0; i < currentMessages.length; i++) {
          final msg = currentMessages[i];
          if (checkIsMe(msg.msgByUserId) && msg.seen != true) {
            currentMessages[i] = msg.copyWith(seen: true);
            hasChanges = true;
          }
        }

        if (hasChanges) {
          massagePageController.itemList = currentMessages;
          update();
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error in message:seen: $e");
    }
  }

  /// Clears the conversation's unread badge
  void _handleConversationSeenByMe(Map<String, dynamic> data) {
    try {
      final String? convId = data['conversationId']?.toString();
      if (convId == null) return;

      final currentList =
          List<ChatListModel>.from(chatListPageController.itemList ?? []);
      final int idx = currentList.indexWhere((c) => c.id == convId);

      if (idx != -1) {
        currentList[idx] = currentList[idx].copyWith(unseenMsg: 0);
        chatListPageController.itemList = currentList;
        update();
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error in conversation:seen: $e");
    }
  }

  void _handleIncomingTyping(Map<String, dynamic> data) {
    try {
      final String? from = data['from']?.toString();
      final bool isTyping = data['isTyping'] == true;
      if (from == null || from.isEmpty) return;

      _setTypingState(from, isTyping);
    } catch (e) {
      if (kDebugMode) debugPrint("Error in typing handler: $e");
    }
  }

  /// Typing state with a 5s safety timer
  void _setTypingState(String profileIdKey, bool isTyping) {
    final String key = profileIdKey.toLowerCase();
    _typingSafetyTimers[key]?.cancel();

    if (isTyping) {
      typingUsers[key] = true;
      // Auto-clear in case the stop event never arrives
      _typingSafetyTimers[key] = Timer(const Duration(seconds: 5), () {
        typingUsers[key] = false;
        update();
      });
    } else {
      typingUsers[key] = false;
    }
    update();
  }

  bool isUserTyping(String? targetProfileId) {
    if (targetProfileId == null || targetProfileId.isEmpty) return false;
    return typingUsers[targetProfileId.toLowerCase()] == true;
  }

  bool isUserOnline(String? targetProfileId) {
    if (targetProfileId == null || targetProfileId.isEmpty) return false;
    return onlineUserIds.contains(targetProfileId.toLowerCase());
  }

  void _handleTotalUnseenBadge(dynamic data) {
    try {
      if (data is Map && data['totalUnseenConversation'] != null) {
        totalUnseenConversation.value =
            (data['totalUnseenConversation'] as num).toInt();
      } else if (data is num) {
        totalUnseenConversation.value = data.toInt();
      } else if (data is String) {
        totalUnseenConversation.value = int.tryParse(data) ?? 0;
      }
      update();
    } catch (e) {
      if (kDebugMode) debugPrint("Error in totalUnseenConversation: $e");
    }
  }

  void _handleOnlineUsers(dynamic data) {
    try {
      if (data is List) {
        final Set<String> updated = data
            .where((e) => e != null)
            .map((e) => e.toString().toLowerCase())
            .toSet();
        onlineUserIds.assignAll(updated);
        update();
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error in onlineUser handler: $e");
    }
  }

  bool _isFetchingChatList = false;

  /// Re-fetches page 1 and swaps it in, keeping the shown list meanwhile.
  Future<void> refreshChatList() async {
    if (chatListPageController.itemList == null) {
      chatListPageController.refresh();
      return;
    }
    await fetchChatListPage(1, silent: true);
  }

  Future<void> fetchChatListPage(int pageKey, {bool silent = false}) async {
    if (_isFetchingChatList) return;
    _isFetchingChatList = true;

    try {
      final String endpoint =
          "${ApiUrl.getChatList}?page=$pageKey&limit=$_chatListPageSize";
      final response = await ApiClient.getData(endpoint);

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body is Map
            ? response.body
            : jsonDecode(response.body.toString());

        final List<dynamic> dataList = (body['data'] as List<dynamic>?) ?? [];
        final Map<String, dynamic>? meta =
            body['meta'] as Map<String, dynamic>?;

        final List<ChatListModel> newItems = dataList
            .map((item) =>
                ChatListModel.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();

        final int totalPage = (meta?['totalPage'] as num?)?.toInt() ?? 1;
        final bool isLastPage =
            pageKey >= totalPage || newItems.length < _chatListPageSize;

        final currentItems = pageKey == 1
            ? <ChatListModel>[]
            : List<ChatListModel>.from(chatListPageController.itemList ?? []);

        final List<ChatListModel> deduplicatedNewItems = [];
        for (final item in newItems) {
          final String? id = item.id;
          final bool isDuplicate = (id != null && id.isNotEmpty) &&
              (currentItems.any((c) => c.id == id) ||
                  deduplicatedNewItems.any((c) => c.id == id));
          if (!isDuplicate) {
            deduplicatedNewItems.add(item);
          }
        }

        if (pageKey == 1) {
          // Reset so appendPage replaces instead of concatenating
          chatListPageController.itemList = null;
        }

        if (isLastPage) {
          chatListPageController.appendLastPage(deduplicatedNewItems);
        } else {
          final int nextPageKey = pageKey + 1;
          chatListPageController.appendPage(deduplicatedNewItems, nextPageKey);
        }
      } else {
        if (ApiChecker.isTokenExpired(response)) {
          ApiChecker.handleLogout();
        } else if (!silent) {
          chatListPageController.error =
              response.statusText ?? "Failed to load conversations";
        }
      }
    } catch (e) {
      if (!silent) chatListPageController.error = e;
    } finally {
      _isFetchingChatList = false;
    }
  }

  bool _isFetchingMessages = false;

  /// Message history: by profile id (from shop booking) or by conversation id
  Future<void> fetchMessagesPage(int pageKey, {bool silent = false}) async {
    if (_isFetchingMessages) return;
    _isFetchingMessages = true;

    final String? convId = currentConversationId.value;
    final String? otherProfileId = currentReceiverProfileId.value;

    final String endpoint;
    if (isFromShopBookingMode.value &&
        otherProfileId != null &&
        otherProfileId.isNotEmpty) {
      // From shop booking: fetch by the shop's profile id
      endpoint =
          "${ApiUrl.getMessagesWith(otherProfileId)}?page=$pageKey&limit=$_messagesPageSize";
    } else if (convId != null && convId.isNotEmpty) {
      // Standard: fetch by conversation id
      endpoint =
          "${ApiUrl.getMessages(convId)}?page=$pageKey&limit=$_messagesPageSize";
    } else if (otherProfileId != null && otherProfileId.isNotEmpty) {
      // No conversation id yet: fetch by recipient profile id
      endpoint =
          "${ApiUrl.getMessagesWith(otherProfileId)}?page=$pageKey&limit=$_messagesPageSize";
    } else {
      // Brand-new chat: nothing to fetch
      massagePageController.appendLastPage([]);
      isMessagesLoaded.value = true;
      _isFetchingMessages = false;
      return;
    }

    if (kDebugMode) {
      debugPrint("📡 [ChatController] fetchMessagesPage -> endpoint: $endpoint");
    }

    try {
      final response = await ApiClient.getData(endpoint);

      if (kDebugMode) {
        debugPrint(
          "📥 [ChatController] fetchMessagesPage [${response.statusCode}]: ${response.body}",
        );
      }

      // Silent reply for a chat that was left or switched meanwhile
      if (silent &&
          (currentConversationId.value != convId ||
              currentReceiverProfileId.value != otherProfileId)) {
        return;
      }

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body is Map
            ? response.body
            : jsonDecode(response.body.toString());

        final dynamic rawData = body['data'];
        List<dynamic> messageJsonList = [];
        String? responseConvId;
        Map<String, dynamic>? responseUserData;

        if (rawData is Map) {
          // get-messages-with: data is a Map
          responseConvId = rawData['conversationId']?.toString();

          if (rawData['userData'] != null && rawData['userData'] is Map) {
            responseUserData =
                Map<String, dynamic>.from(rawData['userData'] as Map);
          }

          if (rawData['messages'] != null && rawData['messages'] is List) {
            messageJsonList = rawData['messages'] as List<dynamic>;
          }
        } else if (rawData is List) {
          // get-messages: data is a List
          messageJsonList = rawData;
        }

        // Receiver info (returned by get-messages-with)
        if (responseUserData != null) {
          final UserData serverUserData = UserData.fromJson(responseUserData);
          receiverUser.value = serverUserData;
          if ((currentReceiverProfileId.value == null ||
                  currentReceiverProfileId.value!.isEmpty ||
                  checkIsMe(currentReceiverProfileId.value)) &&
              serverUserData.id != null &&
              !checkIsMe(serverUserData.id)) {
            currentReceiverProfileId.value = serverUserData.id;
          }
        }

        if (responseConvId != null &&
            responseConvId.isNotEmpty &&
            responseConvId != "null") {
          currentConversationId.value = responseConvId;
          SocketApi.markSeen(responseConvId);
        }

        final Map<String, dynamic>? meta =
            body['meta'] as Map<String, dynamic>?;

        final List<Message> newItems = messageJsonList
            .map((item) =>
                Message.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();

        // Fall back to the conversation id on the first message
        if ((currentConversationId.value == null ||
                currentConversationId.value!.isEmpty) &&
            newItems.isNotEmpty &&
            newItems.first.conversationId != null) {
          currentConversationId.value = newItems.first.conversationId;
          SocketApi.markSeen(newItems.first.conversationId!);
        }

        // Fix a missing receiver id or one pointing to ourselves
        if (currentReceiverProfileId.value == null ||
            currentReceiverProfileId.value!.isEmpty ||
            checkIsMe(currentReceiverProfileId.value)) {
          for (final msg in newItems) {
            if (msg.isMyMessage == false &&
                msg.msgByUserId != null &&
                msg.msgByUserId!.isNotEmpty) {
              currentReceiverProfileId.value = msg.msgByUserId;
              break;
            } else if (msg.isMyMessage == true &&
                msg.receiverId != null &&
                msg.receiverId!.isNotEmpty) {
              currentReceiverProfileId.value = msg.receiverId;
              break;
            } else if (msg.msgByUserId != null &&
                msg.msgByUserId!.isNotEmpty &&
                !checkIsMe(msg.msgByUserId)) {
              currentReceiverProfileId.value = msg.msgByUserId;
              break;
            } else if (msg.receiverId != null &&
                msg.receiverId!.isNotEmpty &&
                !checkIsMe(msg.receiverId)) {
              currentReceiverProfileId.value = msg.receiverId;
              break;
            }
          }
        }

        final int totalPage = (meta?['totalPage'] as num?)?.toInt() ??
            (meta?['total'] != null && (meta!['total'] as num) == 0 ? 0 : 1);
        final bool isLastPage = totalPage == 0 ||
            pageKey >= totalPage ||
            newItems.length < _messagesPageSize;

        final currentItems = pageKey == 1
            ? <Message>[]
            : (massagePageController.itemList ?? []);
        final filteredNewItems = newItems
            .where((newItem) => !currentItems.any((m) => m.id == newItem.id))
            .toList();

        // Reset so appendPage replaces the shown messages
        if (silent) massagePageController.itemList = null;

        if (isLastPage) {
          massagePageController.appendLastPage(filteredNewItems);
        } else {
          final int nextPageKey = pageKey + 1;
          massagePageController.appendPage(filteredNewItems, nextPageKey);
        }
        isMessagesLoaded.value = true;
      } else {
        if (ApiChecker.isTokenExpired(response)) {
          ApiChecker.handleLogout();
        } else if (!silent) {
          massagePageController.error =
              response.statusText ?? "Failed to load messages";
        }
      }
    } catch (e) {
      if (!silent) massagePageController.error = e;
    } finally {
      _isFetchingMessages = false;
      isMessagesLoaded.value = true;
      safeUpdate();
    }
  }

  /// Defer to next frame: avoids setState while the widget tree is locked
  void safeUpdate([List<Object>? ids]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      update(ids);
    });
  }

  void resetChatList() {
    if (_isFetchingChatList) return;
    try {
      chatListPageController.refresh();
    } catch (_) {
      _initPagingControllers();
    }
  }

  /// Open a chat session: set ids, load history, emit seen
  void openConversation({
    String? conversationId,
    required String receiverProfileId,
    String? receiverName,
    String? receiverImage,
    bool isFromShopBooking = false,
  }) {
    isFromShopBookingMode.value = isFromShopBooking;

    // Needed for checkIsMe
    if (profileId.value.isEmpty || userId.value.isEmpty) {
      loadLocalUserIds();
    }

    // Never message ourselves
    String effectiveReceiver = receiverProfileId;
    if (effectiveReceiver.isNotEmpty && checkIsMe(effectiveReceiver)) {
      if (kDebugMode) {
        debugPrint(
            "⚠️ [ChatController] Target receiver ($effectiveReceiver) matches logged-in user. Clearing self-target.");
      }
      effectiveReceiver = "";
    }

    // From shop booking: don't link a conversation id upfront, query by profile id
    String? resolvedConversationId = conversationId;
    if (!isFromShopBooking &&
        (resolvedConversationId == null || resolvedConversationId.isEmpty) &&
        effectiveReceiver.isNotEmpty) {
      final existingList = chatListPageController.itemList ?? [];
      final match = existingList.firstWhereOrNull((c) =>
          c.userData?.id?.toLowerCase() == effectiveReceiver.toLowerCase() ||
          c.userData?.user?.toLowerCase() == effectiveReceiver.toLowerCase());
      if (match != null) {
        resolvedConversationId = match.id;
      }
    }

    final bool isSameSession =
        currentReceiverProfileId.value == effectiveReceiver &&
            currentConversationId.value == resolvedConversationId &&
            isFromShopBookingMode.value == isFromShopBooking;

    if (isSameSession &&
        (massagePageController.itemList != null || _isFetchingMessages)) {
      // Already active and loading/loaded: skip
      return;
    }

    currentConversationId.value = resolvedConversationId;
    currentReceiverProfileId.value =
        effectiveReceiver.isNotEmpty ? effectiveReceiver : null;
    receiverUser.value = UserData(
      id: effectiveReceiver,
      name: receiverName,
      profileImage: receiverImage,
    );

    isMessagesLoaded.value = false;
    messageController.clear();
    images.clear();
    multiImageFiles.clear();

    try {
      massagePageController.refresh();
    } catch (_) {
      massagePageController = PagingController(firstPageKey: 1);
      massagePageController.addPageRequestListener(fetchMessagesPage);
    }

    // Request page 1 explicitly so it is sent immediately
    fetchMessagesPage(1);

    if (resolvedConversationId != null && resolvedConversationId.isNotEmpty) {
      SocketApi.markSeen(resolvedConversationId);
    }

    safeUpdate();
  }

  /// Leaving the chat: new messages count as unread again
  void leaveMessagingScreen() {
    final String? receiver = currentReceiverProfileId.value;
    if (receiver != null && receiver.isNotEmpty) {
      _typingIdleTimer?.cancel();
      SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);
    }

    _isFetchingMessages = false;
    isFromShopBookingMode.value = false;
    currentConversationId.value = null;
    currentReceiverProfileId.value = null;
    receiverUser.value = null;
    isMessagesLoaded.value = false;
    safeUpdate();
  }

  /// Upload media first, then emit send-message with ack
  Future<void> sendMessage() async {
    String? receiver = currentReceiverProfileId.value;

    // Receiver unset or self: deduce the other party
    if (receiver == null || receiver.isEmpty || checkIsMe(receiver)) {
      if (receiverUser.value?.id != null &&
          receiverUser.value!.id!.isNotEmpty &&
          !checkIsMe(receiverUser.value!.id)) {
        receiver = receiverUser.value!.id;
      } else if (receiverUser.value?.user != null &&
          receiverUser.value!.user!.isNotEmpty &&
          !checkIsMe(receiverUser.value!.user)) {
        receiver = receiverUser.value!.user;
      } else {
        final currentMessages = massagePageController.itemList ?? [];
        for (final m in currentMessages) {
          if (m.isMyMessage == false &&
              m.msgByUserId != null &&
              m.msgByUserId!.isNotEmpty) {
            receiver = m.msgByUserId;
            break;
          }
          if (m.isMyMessage == true &&
              m.receiverId != null &&
              m.receiverId!.isNotEmpty) {
            receiver = m.receiverId;
            break;
          }
          if (m.msgByUserId != null &&
              m.msgByUserId!.isNotEmpty &&
              !checkIsMe(m.msgByUserId)) {
            receiver = m.msgByUserId;
            break;
          }
          if (m.receiverId != null &&
              m.receiverId!.isNotEmpty &&
              !checkIsMe(m.receiverId)) {
            receiver = m.receiverId;
            break;
          }
        }
      }

      if (receiver != null && !checkIsMe(receiver)) {
        currentReceiverProfileId.value = receiver;
      }
    }

    if (receiver == null || receiver.isEmpty || checkIsMe(receiver)) {
      Fluttertoast.showToast(msg: "Receiver not found");
      return;
    }

    if (multiImageFiles.isNotEmpty && images.isEmpty) {
      await uploadFile();
    }

    if (imageIsLoading.value) {
      Fluttertoast.showToast(msg: "Please wait while image is uploading...".tr);
      return;
    }

    final String text = messageController.text.trim();
    if (text.isEmpty && images.isEmpty) {
      return;
    }

    if (isSendingMessage.value) return;
    isSendingMessage.value = true;
    update();

    try {
      final List<String> imageUrlsToSend = List<String>.from(images);

      _typingIdleTimer?.cancel();
      SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);

      // Ensure the socket is connected, retrying once
      Map<String, dynamic> savedData;
      try {
        await SocketApi.ensureConnected();
        savedData = await SocketApi.sendMessage(
          receiverProfileId: receiver,
          text: text,
          imageUrl: imageUrlsToSend,
        );
      } catch (e) {
        // A timed-out ack may still have been stored server-side: don't resend
        if (e is TimeoutException) rethrow;
        await SocketApi.ensureConnected();
        savedData = await SocketApi.sendMessage(
          receiverProfileId: receiver,
          text: text,
          imageUrl: imageUrlsToSend,
        );
      }

      // Clear inputs only after the server confirmed the message
      messageController.clear();
      images.clear();
      multiImageFiles.clear();

      final Message savedMessage = Message.fromJson(savedData);

      // If this send created a brand-new conversation, store the new conversationId
      if (currentConversationId.value == null ||
          currentConversationId.value!.isEmpty) {
        currentConversationId.value = savedMessage.conversationId;
      }

      final currentList =
          List<Message>.from(massagePageController.itemList ?? []);
      if (!currentList.any((m) => m.id == savedMessage.id)) {
        currentList.insert(0, savedMessage);
        massagePageController.itemList = currentList;
      }

      update();
    } catch (e) {
      // Input is kept so the user can retry
      Fluttertoast.showToast(
          msg: "Message could not be sent. Please try again.".tr);
    } finally {
      isSendingMessage.value = false;
      update();
    }
  }

  Future<void> uploadFile() async {
    if (multiImageFiles.isEmpty) {
      images.clear();
      imageIsLoading.value = false;
      update();
      return;
    }

    try {
      imageIsLoading.value = true;
      update();

      final List<MultipartBody> multipartBodies = multiImageFiles
          .map((file) => MultipartBody("chat_images", file))
          .toList();

      final response = await ApiClient.postMultipartData(
        ApiUrl.fileUpload,
        {},
        multipartBody: multipartBodies,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        Map<String, dynamic> jsonMap;
        if (response.body is Map<String, dynamic>) {
          jsonMap = response.body;
        } else if (response.body is Map) {
          jsonMap = Map<String, dynamic>.from(response.body);
        } else if (response.body is String) {
          jsonMap = jsonDecode(response.body);
        } else {
          jsonMap = {};
        }

        final FileUploadModel data = FileUploadModel.fromJson(jsonMap);
        images.assignAll(data.data ?? []);
      } else {
        Fluttertoast.showToast(msg: "Failed to upload images");
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error uploading file: $e");
    } finally {
      imageIsLoading.value = false;
      update();
    }
  }

  Future<void> chooseMultiImage() async {
    if (multiImageFiles.length >= 5) {
      Fluttertoast.showToast(msg: "You can select maximum 5 images".tr);
      return;
    }

    final List<XFile> selected = await ImagePicker().pickMultiImage();
    if (selected.isEmpty) return;

    if (multiImageFiles.length + selected.length > 5) {
      Fluttertoast.showToast(msg: "You can select maximum 5 images".tr);
      return;
    }

    multiImageFiles.addAll(selected.map((x) => File(x.path)));
    await uploadFile();
  }

  void deleteImage(int index) async {
    try {
      multiImageFiles.removeAt(index);
      if (multiImageFiles.isEmpty) {
        images.clear();
      } else {
        await uploadFile();
      }
      update();
    } catch (e) {
      if (kDebugMode) debugPrint("Error deleting image: $e");
    }
  }

  /// Own message? Compares profile and user ids
  bool checkIsMe(String? senderId) {
    if (senderId == null || senderId.trim().isEmpty) return false;
    final String cleanId = senderId.trim().toLowerCase();

    if (profileId.value.isNotEmpty &&
        cleanId == profileId.value.toLowerCase()) {
      return true;
    }

    if (userId.value.isNotEmpty && cleanId == userId.value.toLowerCase()) {
      return true;
    }

    if (Get.isRegistered<ProfileController>()) {
      final p = Get.find<ProfileController>().profileData.value;
      if (p.id != null && cleanId == p.id!.toLowerCase()) {
        return true;
      }
      if (p.user != null && cleanId == p.user!.toLowerCase()) {
        return true;
      }
    }

    return false;
  }

  @override
  void onClose() {
    _typingIdleTimer?.cancel();
    _typingThrottleTimer?.cancel();
    for (final timer in _typingSafetyTimers.values) {
      timer.cancel();
    }
    _typingSafetyTimers.clear();
    SocketApi.socket?.off('connect', _connectHandler);
    messageController.dispose();
    super.onClose();
  }
}
