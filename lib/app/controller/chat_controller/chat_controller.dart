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
  // User identity observables
  final RxString userId = "".obs;
  final RxString profileId = "".obs;

  // Active chat session state
  final RxnString currentConversationId = RxnString();
  final RxnString currentReceiverProfileId = RxnString();
  final Rxn<UserData> receiverUser = Rxn<UserData>();
  final RxBool isMessagesLoaded = false.obs;
  final RxBool isFromShopBookingMode = false.obs;

  // Unread badge count and presence
  final RxInt totalUnseenConversation = 0.obs;
  final RxSet<String> onlineUserIds = <String>{}.obs;

  // Real-time typing indicators
  final RxMap<String, bool> typingUsers = <String, bool>{}.obs;
  final Map<String, Timer> _typingSafetyTimers = {};
  Timer? _typingThrottleTimer;
  Timer? _typingIdleTimer;

  // Text and media input observables
  final TextEditingController messageController = TextEditingController();
  final RxBool isMessageEmpty = true.obs;
  final RxBool isSendingMessage = false.obs;
  final RxBool imageIsLoading = false.obs;
  final RxList<File> multiImageFiles = <File>[].obs;
  final RxList<String> images = <String>[].obs;

  // Pagination controllers for conversations list and messages history
  late PagingController<int, ChatListModel> chatListPageController;
  late PagingController<int, Message> massagePageController;

  static const int _chatListPageSize = 10;
  static const int _messagesPageSize = 20;

  // Track if chat-level connect listener is registered to avoid duplicate triggers
  bool _isChatConnectListenerAttached = false;

  @override
  void onInit() {
    super.onInit();
    // Initialize paging controllers with page 1 as initial request key
    _initPagingControllers();

    // Listen to local input text changes to update button states and manage typing throttle
    messageController.addListener(_handleMessageInputChanged);

    // Initial credentials load and socket setup
    reconnectSocket();
  }

  /// initialize pagination controllers
  // Separate method to easily recreate or reset paging state cleanly
  void _initPagingControllers() {
    chatListPageController = PagingController(firstPageKey: 1);
    massagePageController = PagingController(firstPageKey: 1);

    chatListPageController.addPageRequestListener(fetchChatListPage);
    massagePageController.addPageRequestListener(fetchMessagesPage);
  }

  /// handle text editing controller changes
  // Throttles outgoing typing events to avoid flooding the socket connection per backend rate limits
  void _handleMessageInputChanged() {
    final String text = messageController.text;
    final bool isEmpty = text.trim().isEmpty;
    isMessageEmpty.value = isEmpty;

    final String? receiver = currentReceiverProfileId.value;
    if (receiver == null || receiver.isEmpty) return;

    if (!isEmpty) {
      // Re-emit typing: true at most once every 2.5 seconds (throttled)
      if (_typingThrottleTimer == null || !_typingThrottleTimer!.isActive) {
        SocketApi.sendTyping(receiverProfileId: receiver, isTyping: true);
        _typingThrottleTimer = Timer(const Duration(milliseconds: 2500), () {});
      }

      // Reset the idle timer: if user stops typing for 3 seconds, emit typing: false
      _typingIdleTimer?.cancel();
      _typingIdleTimer = Timer(const Duration(seconds: 3), () {
        SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);
      });
    } else {
      // Input cleared: immediately notify receiver that typing stopped
      _typingIdleTimer?.cancel();
      SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);
    }
  }

  /// clear active chat session and paging state on logout
  // Purges all observables, timers, and list data to prevent state bleed into subsequent user sessions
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

  /// load user IDs and profile IDs from local storage and ProfileController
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

    // Fallback: check active ProfileController instance if storage was not yet synced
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

  // reconnect socket and register all real-time listeners
  // Connects once after login or token update and sets up event subscribers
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

    // If socket is already connected, trigger initial data fetches immediately
    if (SocketApi.socket?.connected == true) {
      _onSocketConnected();
    }

    // Attach chat-level connection listener safely without off('connect')
    // to preserve global socket lifecycle logging in SocketApi
    if (!_isChatConnectListenerAttached) {
      SocketApi.socket?.on('connect', (_) => _onSocketConnected());
      _isChatConnectListenerAttached = true;
    }
  }

  // handle socket connection establishment
  void _onSocketConnected() {
    debugPrint("🟢 [SOCKET] ChatController: Socket connected, refreshing chat list...");
    // Re-fetch chat list and open conversation history after (re)connect to cover events missed while offline
    chatListPageController.refresh();
    if (currentConversationId.value != null &&
        currentConversationId.value!.isNotEmpty) {
      massagePageController.refresh();
      SocketApi.markSeen(currentConversationId.value!);
    }
  }

  /// register real-time socket event listeners
  // Attaches listeners for message:new, conversation:update, message:seen, typing, etc.
  void _registerSocketListeners() {
    final socket = SocketApi.socket;
    if (socket == null) return;

    // Remove legacy listeners to avoid multiple duplicate handlers
    socket.off('message:new');
    socket.off('conversation:update');
    socket.off('message:seen');
    socket.off('conversation:seen');
    socket.off('typing');
    socket.off('totalUnseenConversation');
    socket.off('onlineUser');
    socket.off('socket-error');

    // 1. New message arriving in a conversation
    socket.on('message:new', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleIncomingNewMessage(Map<String, dynamic>.from(data));
    });

    // 2. Real-time conversation list update
    socket.on('conversation:update', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleConversationUpdate(Map<String, dynamic>.from(data));
    });

    // 3. Counterpart read my messages in a conversation
    socket.on('message:seen', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleMessagesSeenByCounterpart(Map<String, dynamic>.from(data));
    });

    // 4. Conversation marked seen by myself (e.g., on another device)
    socket.on('conversation:seen', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleConversationSeenByMe(Map<String, dynamic>.from(data));
    });

    // 5. Ephemeral typing indicator event
    socket.on('typing', (dynamic data) {
      if (data == null || data is! Map) return;
      _handleIncomingTyping(Map<String, dynamic>.from(data));
    });

    // 6. Global unread badge count push
    socket.on('totalUnseenConversation', (dynamic data) {
      _handleTotalUnseenBadge(data);
    });

    // 7. Presence updates of online users
    socket.on('onlineUser', (dynamic data) {
      _handleOnlineUsers(data);
    });

    // 8. Socket error notifications
    socket.on('socket-error', (dynamic data) {
      if (data != null && data is Map) {
        final String? msg = data['message']?.toString();
        if (msg != null && msg.isNotEmpty && kDebugMode) {
          debugPrint("🚨 Socket error received: $msg");
        }
      }
    });
  }

  /// handle incoming message:new event
  void _handleIncomingNewMessage(Map<String, dynamic> data) {
    try {
      final Message newMessage = Message.fromJson(data);

      // Dismiss typing indicator for the sender since their message has arrived
      if (newMessage.msgByUserId != null) {
        _setTypingState(newMessage.msgByUserId!, false);
      }

      // Check if message belongs to the conversation currently on-screen
      final String? activeConvId = currentConversationId.value;
      if (activeConvId != null &&
          activeConvId.isNotEmpty &&
          newMessage.conversationId == activeConvId) {
        final currentMessages =
            List<Message>.from(massagePageController.itemList ?? []);

        // Deduplicate by message ID
        if (!currentMessages.any((m) => m.id == newMessage.id)) {
          // In reverse ListView, index 0 is the newest message at the bottom
          currentMessages.insert(0, newMessage);
          massagePageController.itemList = currentMessages;
          update();

          // Mark message seen immediately if sent by the other party while chat is open
          if (!checkIsMe(newMessage.msgByUserId)) {
            SocketApi.markSeen(activeConvId);
          }
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error processing message:new: $e");
    }
  }

  /// handle incoming conversation:update event
  // Updates or prepends a conversation row in the chat list without refetching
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

      // If this conversation is currently open on-screen, unread count stays 0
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

        // Remove any existing instance with this ID to eliminate duplicates
        currentList.removeWhere((c) => c.id == convId);
        currentList.insert(0, updatedItem);
      } else {
        // Brand new conversation appears in the list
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

  /// handle incoming message:seen event
  // Marks my sent messages as read when the other party reads them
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

  /// handle incoming conversation:seen event
  // Clears unread badge count for the conversation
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

  /// handle incoming typing event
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

  /// update typing state with 5-second safety timer
  void _setTypingState(String profileIdKey, bool isTyping) {
    final String key = profileIdKey.toLowerCase();
    _typingSafetyTimers[key]?.cancel();

    if (isTyping) {
      typingUsers[key] = true;
      // Safety timer: automatically clear typing indicator if connection dropped or app closed
      _typingSafetyTimers[key] = Timer(const Duration(seconds: 5), () {
        typingUsers[key] = false;
        update();
      });
    } else {
      typingUsers[key] = false;
    }
    update();
  }

  /// check if a user is currently typing
  bool isUserTyping(String? targetProfileId) {
    if (targetProfileId == null || targetProfileId.isEmpty) return false;
    return typingUsers[targetProfileId.toLowerCase()] == true;
  }

  /// check if a user is currently online
  bool isUserOnline(String? targetProfileId) {
    if (targetProfileId == null || targetProfileId.isEmpty) return false;
    return onlineUserIds.contains(targetProfileId.toLowerCase());
  }

  /// handle totalUnseenConversation badge count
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

  /// handle onlineUser presence array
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

  /// fetch paginated chat list via REST API
  bool _isFetchingChatList = false;

  /// fetch paginated conversations list via REST API
  // Calls GET /conversation/get-chat-list?page=$pageKey&limit=10
  Future<void> fetchChatListPage(int pageKey) async {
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

        // When loading the first page, start fresh without concatenating to existing items
        final currentItems = pageKey == 1
            ? <ChatListModel>[]
            : List<ChatListModel>.from(chatListPageController.itemList ?? []);

        // Strictly deduplicate by conversation ID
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
          // Reset itemList so appendPage/appendLastPage replaces rather than concatenates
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
        } else {
          chatListPageController.error =
              response.statusText ?? "Failed to load conversations";
        }
      }
    } catch (e) {
      chatListPageController.error = e;
    } finally {
      _isFetchingChatList = false;
    }
  }

  bool _isFetchingMessages = false;

  /// fetch paginated messages history via REST API
  // Calls GET /message/get-messages-with/:otherProfileId when entering from UserShopBooking,
  // or GET /message/get-messages/:conversationId when entering from a conversation row
  Future<void> fetchMessagesPage(int pageKey) async {
    if (_isFetchingMessages) return;
    _isFetchingMessages = true;

    final String? convId = currentConversationId.value;
    final String? otherProfileId = currentReceiverProfileId.value;

    final String endpoint;
    if (isFromShopBookingMode.value &&
        otherProfileId != null &&
        otherProfileId.isNotEmpty) {
      // Direct shop booking flow explicitly fetches messages using the counterpart shop's profile ID
      endpoint =
          "${ApiUrl.getMessagesWith(otherProfileId)}?page=$pageKey&limit=$_messagesPageSize";
    } else if (convId != null && convId.isNotEmpty) {
      // Standard flow retrieves message history via the known conversation ID
      endpoint =
          "${ApiUrl.getMessages(convId)}?page=$pageKey&limit=$_messagesPageSize";
    } else if (otherProfileId != null && otherProfileId.isNotEmpty) {
      // Fallback: if conversation ID is not yet available, query by recipient profile ID
      endpoint =
          "${ApiUrl.getMessagesWith(otherProfileId)}?page=$pageKey&limit=$_messagesPageSize";
    } else {
      // Brand-new conversation that has no counterpart or messages yet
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

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body is Map
            ? response.body
            : jsonDecode(response.body.toString());

        final dynamic rawData = body['data'];
        List<dynamic> messageJsonList = [];
        String? responseConvId;
        Map<String, dynamic>? responseUserData;

        if (rawData is Map) {
          // Handles GET /message/get-messages-with/:otherProfileId where data is a nested Map
          responseConvId = rawData['conversationId']?.toString();

          if (rawData['userData'] != null && rawData['userData'] is Map) {
            responseUserData =
                Map<String, dynamic>.from(rawData['userData'] as Map);
          }

          if (rawData['messages'] != null && rawData['messages'] is List) {
            messageJsonList = rawData['messages'] as List<dynamic>;
          }
        } else if (rawData is List) {
          // Handles standard GET /message/get-messages/:conversationId where data is directly a List
          messageJsonList = rawData;
        }

        // Update receiverUser info if returned by backend (e.g., from get-messages-with)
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

        // Update conversation ID if provided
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

        // If conversation ID was not in response envelope but messages exist, extract from first message
        if ((currentConversationId.value == null ||
                currentConversationId.value!.isEmpty) &&
            newItems.isNotEmpty &&
            newItems.first.conversationId != null) {
          currentConversationId.value = newItems.first.conversationId;
          SocketApi.markSeen(newItems.first.conversationId!);
        }

        // Deduce counterpart receiver profile ID if missing or mistakenly pointing to own user ID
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

        // Deduplicate incoming messages against existing messages
        final currentItems = pageKey == 1
            ? <Message>[]
            : (massagePageController.itemList ?? []);
        final filteredNewItems = newItems
            .where((newItem) => !currentItems.any((m) => m.id == newItem.id))
            .toList();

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
        } else {
          massagePageController.error =
              response.statusText ?? "Failed to load messages";
        }
      }
    } catch (e) {
      massagePageController.error = e;
    } finally {
      _isFetchingMessages = false;
      isMessagesLoaded.value = true;
      safeUpdate();
    }
  }

  /// safely notify GetBuilder listeners outside locked widget tree phases
  // Defers UI notification to next frame to prevent calling setState while widget tree is locked or unmounting
  void safeUpdate([List<Object>? ids]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      update(ids);
    });
  }

  /// reset chat list controller
  void resetChatList() {
    if (_isFetchingChatList) return;
    try {
      chatListPageController.refresh();
    } catch (_) {
      _initPagingControllers();
    }
  }

  /// prepare and open a messaging screen session
  // Sets conversation IDs, loads history, emits seen, and stores active conversation pointer
  void openConversation({
    String? conversationId,
    required String receiverProfileId,
    String? receiverName,
    String? receiverImage,
    bool isFromShopBooking = false,
  }) {
    isFromShopBookingMode.value = isFromShopBooking;

    // Refresh user IDs if currently unpopulated to ensure checkIsMe is accurate
    if (profileId.value.isEmpty || userId.value.isEmpty) {
      loadLocalUserIds();
    }

    // Defensively verify receiver ID is not our own identity to avoid self-messaging
    String effectiveReceiver = receiverProfileId;
    if (effectiveReceiver.isNotEmpty && checkIsMe(effectiveReceiver)) {
      if (kDebugMode) {
        debugPrint(
            "⚠️ [ChatController] Target receiver ($effectiveReceiver) matches logged-in user. Clearing self-target.");
      }
      effectiveReceiver = "";
    }

    // When navigating from UserShopBooking, do not link to an existing conversation ID upfront;
    // query GET /message/get-messages-with/:otherProfileId instead.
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
      // Session already active and currently fetching or loaded; avoid duplicate refresh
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

    // Reset messages paging controller and fetch first page
    try {
      massagePageController.refresh();
    } catch (_) {
      massagePageController = PagingController(firstPageKey: 1);
      massagePageController.addPageRequestListener(fetchMessagesPage);
    }

    // Explicitly trigger page 1 fetch to guarantee immediate network dispatch
    fetchMessagesPage(1);

    // Mark conversation seen if conversationId exists
    if (resolvedConversationId != null && resolvedConversationId.isNotEmpty) {
      SocketApi.markSeen(resolvedConversationId);
    }

    safeUpdate();
  }

  /// leave messaging screen session
  // Resets active conversation tracking so incoming messages increment badges instead of auto-seen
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

  /// send message via socket with ack callback
  // Handles media upload beforehand if selected, then emits send-message
  Future<void> sendMessage() async {
    String? receiver = currentReceiverProfileId.value;

    // Fallback: If receiver is unset or mistakenly equals self, deduce the real opponent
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

    // Upload attached images first if selected
    if (multiImageFiles.isNotEmpty && images.isEmpty) {
      await uploadFile();
    }

    if (imageIsLoading.value) {
      Fluttertoast.showToast(msg: "Please wait while image is uploading...".tr);
      return;
    }

    final String text = messageController.text.trim();
    if (text.isEmpty && images.isEmpty) {
      return; // Cannot send an empty message per backend validation rules
    }

    isSendingMessage.value = true;
    update();

    try {
      final List<String> imageUrlsToSend = List<String>.from(images);

      // Clear input fields immediately for snappy user experience
      messageController.clear();
      images.clear();
      multiImageFiles.clear();

      // Emit typing false since message is being dispatched
      _typingIdleTimer?.cancel();
      SocketApi.sendTyping(receiverProfileId: receiver, isTyping: false);

      final Map<String, dynamic> savedData = await SocketApi.sendMessage(
        receiverProfileId: receiver,
        text: text,
        imageUrl: imageUrlsToSend,
      );

      final Message savedMessage = Message.fromJson(savedData);

      // If this send created a brand-new conversation, store the new conversationId
      if (currentConversationId.value == null ||
          currentConversationId.value!.isEmpty) {
        currentConversationId.value = savedMessage.conversationId;
      }

      // Add to messages list if not already inserted by message:new event
      final currentList =
          List<Message>.from(massagePageController.itemList ?? []);
      if (!currentList.any((m) => m.id == savedMessage.id)) {
        currentList.insert(0, savedMessage);
        massagePageController.itemList = currentList;
      }

      update();
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isSendingMessage.value = false;
      update();
    }
  }

  /// upload selected images to REST file upload endpoint
  // Calls POST /file-upload/upload-images with multipart chat_images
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

  /// select multiple images from device gallery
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

  /// delete selected image preview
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

  /// check if a message was sent by the current logged-in user
  // Compares against profileId, userId, and ProfileController IDs
  bool checkIsMe(String? senderId) {
    if (senderId == null || senderId.trim().isEmpty) return false;
    final String cleanId = senderId.trim().toLowerCase();

    // 1. Compare against local profile ID
    if (profileId.value.isNotEmpty &&
        cleanId == profileId.value.toLowerCase()) {
      return true;
    }

    // 2. Compare against local user ID
    if (userId.value.isNotEmpty && cleanId == userId.value.toLowerCase()) {
      return true;
    }

    // 3. Compare against active ProfileController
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
    messageController.dispose();
    super.onClose();
  }
}
