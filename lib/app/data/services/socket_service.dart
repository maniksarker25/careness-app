import 'dart:async';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../global/helper/local_db/local_db.dart';
import 'app_url.dart';

class SocketApi {
  // Singleton: one persistent socket per session
  factory SocketApi() {
    return _socketApi;
  }

  SocketApi._internal();

  static io.Socket? socket;
  static String? _initializedToken;

  /// Pass [token] directly to avoid a race with async storage reads
  static Future<void> init({String? token}) async {
    // Token for the socket handshake
    final String accessToken = (token != null && token.isNotEmpty && token != "null")
        ? token
        : await SharePrefsHelper.getString(AppConstants.bearerToken);

    if (accessToken.isEmpty || accessToken == "null") {
      debugPrint('❌ [SOCKET] Connection Aborted: No Access Token Available');
      return;
    }

    // Reuse the socket if connected with the same token
    if (socket != null && _initializedToken == accessToken) {
      if (socket!.connected) {
        debugPrint('========================================================');
        debugPrint('🟢 [SOCKET] ======>>>> Socket Connected Successfully! <<<<======');
        debugPrint('🟢 [SOCKET] Socket ID: ${socket?.id}');
        debugPrint('🟢 [SOCKET] Server URL: ${ApiUrl.baseUrl}');
        debugPrint('========================================================');
        return;
      } else {
        debugPrint('⏳ [SOCKET] Socket instance exists but disconnected. Connecting now...');
        socket!.connect();
        return;
      }
    }

    // Dispose the old socket when the token or account changes
    if (socket != null) {
      debugPrint('🔄 [SOCKET] Disconnecting previous socket instance before re-initializing');
      socket!.disconnect();
      socket!.dispose();
      socket = null;
    }

    _initializedToken = accessToken;

    debugPrint('🔌 [SOCKET] Initializing Socket.IO client on: ${ApiUrl.baseUrl}');

    // Backend authenticates via the auth payload, not query params
    socket = io.io(
      ApiUrl.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': accessToken})
          .setQuery({'token': accessToken})
          .setExtraHeaders({'Authorization': 'Bearer $accessToken'})
          .enableReconnection()
          .disableAutoConnect() // Connect manually so listeners are attached first
          .build(),
    );

    socket?.onConnect((_) {
      debugPrint('========================================================');
      debugPrint('🟢 [SOCKET] ======>>>> Socket Connected Successfully! <<<<======');
      debugPrint('🟢 [SOCKET] Socket ID: ${socket?.id}');
      debugPrint('🟢 [SOCKET] Server URL: ${ApiUrl.baseUrl}');
      debugPrint('========================================================');
    });

    socket?.onConnectError((dynamic err) {
      debugPrint('🚨 [SOCKET] Connection Error: $err');
    });

    socket?.onError((dynamic error) {
      debugPrint('🚨 [SOCKET] Generic Error: $error');
    });

    socket?.onDisconnect((dynamic data) {
      debugPrint('🟡 [SOCKET] Disconnected: $data');
    });

    socket?.onReconnect((_) {
      debugPrint('========================================================');
      debugPrint('🟢 [SOCKET] ======>>>> Socket Reconnected Successfully! (ID: ${socket?.id}) <<<<======');
      debugPrint('========================================================');
    });

    debugPrint('⏳ [SOCKET] Initiating connection handshake...');
    socket?.connect();
  }

  /// Emit send-message; completes with the message from the server ack
  static Future<Map<String, dynamic>> sendMessage({
    required String receiverProfileId,
    String? text,
    List<String> imageUrl = const [],
    List<String> videoUrl = const [],
    List<String> pdfUrl = const [],
  }) {
    final Completer<Map<String, dynamic>> completer =
        Completer<Map<String, dynamic>>();

    if (socket == null || socket?.connected != true) {
      completer.completeError('Socket is not connected');
      return completer.future;
    }

    final Map<String, dynamic> payload = {
      'receiver': receiverProfileId,
      if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
      if (imageUrl.isNotEmpty) 'imageUrl': imageUrl,
      if (videoUrl.isNotEmpty) 'videoUrl': videoUrl,
      if (pdfUrl.isNotEmpty) 'pdfUrl': pdfUrl,
    };

    socket!.emitWithAck(
      'send-message',
      payload,
      ack: (dynamic res) {
        if (res is Map && res['success'] == true && res['data'] != null) {
          completer.complete(Map<String, dynamic>.from(res['data'] as Map));
        } else {
          final String errMsg = (res is Map && res['message'] != null)
              ? res['message'].toString()
              : 'Failed to send message';
          completer.completeError(errMsg);
        }
      },
    );

    // Never wait forever for an ack
    return completer.future.timeout(
      const Duration(seconds: 12),
      onTimeout: () => throw TimeoutException('Send timed out'),
    );
  }

  /// Makes sure the socket is connected, (re)connecting and waiting up to
  /// [timeout] when needed. Returns true when connected.
  static Future<bool> ensureConnected(
      {Duration timeout = const Duration(seconds: 6)}) async {
    if (socket?.connected == true) return true;

    if (socket == null) {
      await init();
    } else {
      socket!.connect();
    }
    if (socket == null) return false;
    if (socket!.connected) return true;

    final Completer<bool> done = Completer<bool>();
    void onConnected(dynamic _) {
      if (!done.isCompleted) done.complete(true);
    }

    socket!.on('connect', onConnected);
    try {
      return await done.future.timeout(timeout, onTimeout: () => false);
    } finally {
      socket?.off('connect', onConnected);
    }
  }

  /// Mark all incoming messages in the conversation as read
  static void markSeen(String conversationId) {
    if (socket?.connected == true) {
      socket?.emit('seen', {'conversationId': conversationId});
    }
  }

  /// Relay typing status to the other participant
  static void sendTyping({
    required String receiverProfileId,
    required bool isTyping,
  }) {
    if (socket?.connected == true) {
      socket?.emit('typing', {
        'receiver': receiverProfileId,
        'isTyping': isTyping,
      });
    }
  }

  /// Tear down on logout so a stale token is never reused
  static void disconnect() {
    if (socket != null) {
      debugPrint('🔴 [SOCKET] Disconnecting socket on logout...');
      socket?.disconnect();
      socket?.dispose();
      socket = null;
      _initializedToken = null;
      debugPrint('🔴 [SOCKET] Socket cleanly disconnected and disposed.');
    }
  }

  // Manual reconnect if auto-reconnect has not run
  static void reconnect() {
    if (socket != null && socket?.connected == false) {
      if (kDebugMode) {
        debugPrint('Manual socket reconnection initiated...');
      }
      socket?.connect();
    }
  }

  /// Generic emit for other subsystems
  static void emit(String event, dynamic data) {
    if (socket?.connected == true) {
      socket?.emit(event, data);
    } else {
      if (kDebugMode) {
        debugPrint('Socket not connected. Dropped event: $event');
      }
    }
  }

  static final SocketApi _socketApi = SocketApi._internal();
}
