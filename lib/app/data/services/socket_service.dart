import 'dart:async';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../global/helper/local_db/local_db.dart';
import 'app_url.dart';

class SocketApi {
  // Singleton pattern is used so a single persistent socket connection lives throughout the user's active session
  factory SocketApi() {
    return _socketApi;
  }

  SocketApi._internal();

  static io.Socket? socket;
  static String? _initializedToken;

  // socket initialization with jwt access token
  /// Initializes and establishes socket connection using JWT access token.
  /// Passing [token] directly prevents race conditions with async storage reads.
  static Future<void> init({String? token}) async {
    // Read the stored JWT access token required for the backend socket handshake
    final String accessToken = (token != null && token.isNotEmpty && token != "null")
        ? token
        : await SharePrefsHelper.getString(AppConstants.bearerToken);

    if (accessToken.isEmpty || accessToken == "null") {
      debugPrint('❌ [SOCKET] Connection Aborted: No Access Token Available');
      return;
    }

    // Reuse existing socket instance if the token hasn't changed and connection is already active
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

    // Old socket must be disposed cleanly when refreshing credentials or switching accounts
    if (socket != null) {
      debugPrint('🔄 [SOCKET] Disconnecting previous socket instance before re-initializing');
      socket!.disconnect();
      socket!.dispose();
      socket = null;
    }

    _initializedToken = accessToken;

    debugPrint('🔌 [SOCKET] Initializing Socket.IO client on: ${ApiUrl.baseUrl}');

    // The backend now authenticates through the auth payload instead of query parameters
    socket = io.io(
      ApiUrl.baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket']) // Websockets are preferred for minimal latency and strict protocol compliance
          .setAuth({'token': accessToken}) // Auth payload with access token is mandated by new chat backend
          .setQuery({'token': accessToken})
          .setExtraHeaders({'Authorization': 'Bearer $accessToken'})
          .enableReconnection() // Automatically recover from intermittent network drops
          .disableAutoConnect() // Explicit connect call below guarantees all lifecycle listeners attach first
          .build(),
    );

    // Attach core connection lifecycle listeners
    socket?.onConnect((_) {
      debugPrint('========================================================');
      debugPrint('🟢 [SOCKET] ======>>>> Socket Connected Successfully! <<<<======');
      debugPrint('🟢 [SOCKET] Socket ID: ${socket?.id}');
      debugPrint('🟢 [SOCKET] Server URL: ${ApiUrl.baseUrl}');
      debugPrint('========================================================');
    });

    // Connection errors such as expired token or authorization rejection
    socket?.onConnectError((dynamic err) {
      debugPrint('🚨 [SOCKET] Connection Error: $err');
    });

    // General socket error handler
    socket?.onError((dynamic error) {
      debugPrint('🚨 [SOCKET] Generic Error: $error');
    });

    // Socket disconnection tracking
    socket?.onDisconnect((dynamic data) {
      debugPrint('🟡 [SOCKET] Disconnected: $data');
    });

    socket?.onReconnect((_) {
      debugPrint('========================================================');
      debugPrint('🟢 [SOCKET] ======>>>> Socket Reconnected Successfully! (ID: ${socket?.id}) <<<<======');
      debugPrint('========================================================');
    });

    // Explicitly connect to initiate the handshake
    debugPrint('⏳ [SOCKET] Initiating connection handshake...');
    socket?.connect();
  }

  /// send message via socket with server acknowledgement
  // Emits send-message and completes the future with the persisted message returned by the server ack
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
        // Evaluate server response envelope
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

    // Never wait forever for an ack that may not arrive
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

  /// mark conversation as seen
  // Tells the server all incoming messages in the conversation have been read by the current user
  static void markSeen(String conversationId) {
    if (socket?.connected == true) {
      socket?.emit('seen', {'conversationId': conversationId});
    }
  }

  /// send typing event
  // Relays real-time typing status to the other participant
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

  // disconnect socket
  /// Cleanly teardown socket on logout or when destroying sessions.
  /// Nulls out the active token and instance so stale connections are never reused.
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

  /// reconnect socket
  // Manually force reconnect if connection dropped and auto-reconnect hasn't triggered yet
  static void reconnect() {
    if (socket != null && socket?.connected == false) {
      if (kDebugMode) {
        debugPrint('Manual socket reconnection initiated...');
      }
      socket?.connect();
    }
  }

  /// emit custom event
  // Fallback utility for other subsystems needing to push arbitrary events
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
