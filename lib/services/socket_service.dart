// services/socket_service.dart
import 'dart:async';
import 'dart:developer';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:smac/services/token_service.dart';

class SocketService {
  static SocketService? _instance;
  late IO.Socket socket;

  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // Callbacks set by consumers (ChatViewModel)
  Function(Map<String, dynamic>)? onMessageReceived; // newMessage payload
  Function(Map<String, dynamic>)?
  onNotifyMessage; // notifyMessage payload (server confirm)
  Function(Map<String, dynamic>)? onRefundChat;
  Function(Map<String, dynamic>)? onRefundMessage;
  Function(Map<String, dynamic>)? onNotification; // newNotification payload
  Function(Map<String, dynamic>)? onUnreadMessages;
  Function(Map<String, dynamic>)? onUnreadNotifications;
  Function(Map<String, dynamic>)? onSocketError;
  Function(Map<String, dynamic>)? onUserTyping;
  Function(String)? onUserStoppedTyping;
  Function(bool)? onConnectionStateChange;

  static SocketService get instance {
    _instance ??= SocketService._();
    return _instance!;
  }

  SocketService._();

  Future<void> initializeSocket() async {
    try {
      final token = await TokenManager.getToken();
      if (token == null) {
        log('❌ Socket: No token found');
        return;
      }

      const String serverUrl = 'ws://34.205.160.246:5000';
      log('🔌 Connecting to: $serverUrl');
      log('🔑 Using token: ${token.substring(0, 15)}...');

      socket = IO.io(serverUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'reconnection': true,
        'reconnectionAttempts': 5,
        'reconnectionDelay': 3000,
        'forceNew': true,
        'timeout': 20000,
        'extraHeaders': {'Authorization': 'Bearer $token'},
        'auth': {'token': token},
      });

      // Connection lifecycle
      socket.onConnect((_) {
        _isConnected = true;
        log('✅ Socket connected');
        onConnectionStateChange?.call(true);
      });

      socket.onConnectError((error) {
        _isConnected = false;
        log('❌ Connect error: $error');
        onConnectionStateChange?.call(false);
        if (error is Map<String, dynamic>) onSocketError?.call(error);
      });

      socket.onDisconnect((reason) {
        _isConnected = false;
        log('❌ Disconnected: $reason');
        onConnectionStateChange?.call(false);
      });

      socket.onError((error) {
        log('❌ Socket error: $error');
        if (error is Map<String, dynamic>) onSocketError?.call(error);
      });

      // Primary events:
      socket.on('newMessage', (data) {
        try {
          log('💬 newMessage event: $data');
          if (data is Map<String, dynamic>) {
            onMessageReceived?.call(data);
          } else {
            // try to convert dynamic to map
            final map = Map<String, dynamic>.from(data as Map);
            onMessageReceived?.call(map);
          }
        } catch (e) {
          log('❌ newMessage parse error: $e');
        }
      });

      socket.on('notifyMessage', (data) {
        try {
          log('🔔 notifyMessage event: $data');
          if (data is Map<String, dynamic>) {
            onNotifyMessage?.call(data);
          } else {
            onNotifyMessage?.call(Map<String, dynamic>.from(data as Map));
          }
        } catch (e) {
          log('❌ notifyMessage parse error: $e');
        }
      });

      // Notifications — includes newNotification where type may be "message"
      socket.on('newNotification', (data) {
        try {
          log('📢 newNotification event: $data');
          if (data is Map<String, dynamic>) {
            onNotification?.call(data);
          } else {
            onNotification?.call(Map<String, dynamic>.from(data as Map));
          }
        } catch (e) {
          log('❌ newNotification parse error: $e');
        }
      });

      // Other useful events
      socket.on('newChat', (data) {
        log('🆕 newChat: $data');
      });

      socket.on('newRefundChat', (data) {
        if (data is Map<String, dynamic>) onRefundChat?.call(data);
      });

      socket.on('newRefundMessage', (data) {
        if (data is Map<String, dynamic>) onRefundMessage?.call(data);
      });

      socket.on('unReadMessages', (data) {
        if (data is Map<String, dynamic>) onUnreadMessages?.call(data);
      });

      socket.on('unReadNotifications', (data) {
        if (data is Map<String, dynamic>) onUnreadNotifications?.call(data);
      });

      socket.on('typing', (data) {
        if (data is Map<String, dynamic>) onUserTyping?.call(data);
      });

      socket.on('stopTyping', (data) {
        try {
          final email = (data is Map && data['email'] != null)
              ? data['email'] as String
              : '';
          onUserStoppedTyping?.call(email);
        } catch (_) {}
      });

      socket.onAny((event, data) {
        log('📡 Event=$event | data=$data');
      });

      socket.connect();
    } catch (e) {
      log('❌ Socket init error: $e');
    }
  }

  // Emit sendMessage & wait for notify/newMessage confirmation (returns chatId if created)
  Future<String?> sendMessage({
    required String receiverEmail,
    required String content,
    String? chatId,
  }) async {
    if (!_isConnected) {
      log('❌ Socket not connected');
      return null;
    }

    final messageData = {
      'content': content,
      if (chatId != null && chatId.isNotEmpty)
        'chatId': chatId
      else
        'receiverEmail': receiverEmail,
    };

    log('📤 Emitting sendMessage -> $messageData');
    final completer = Completer<String?>();

    // listen once for server confirmation
    socket.once('notifyMessage', (data) {
      try {
        log('🔔 Received notifyMessage (once): $data');
        if (data is Map<String, dynamic>) {
          final newChatId = data['data']?['chatId'] ?? data['chatId'];
          if (!completer.isCompleted) completer.complete(newChatId?.toString());
        } else {
          // fallback
          final map = Map<String, dynamic>.from(data as Map);
          final newChatId = map['data']?['chatId'] ?? map['chatId'];
          if (!completer.isCompleted) completer.complete(newChatId?.toString());
        }
      } catch (e) {
        log('⚠️ notifyMessage parse error: $e');
      }
    });

    // fallback: once newMessage
    socket.once('newMessage', (data) {
      try {
        log('💬 Received newMessage (once fallback): $data');
        if (data is Map<String, dynamic>) {
          final newChatId = data['chatId'] ?? data['chatRoomId'];
          if (!completer.isCompleted) completer.complete(newChatId?.toString());
        } else {
          final map = Map<String, dynamic>.from(data as Map);
          final newChatId = map['chatId'] ?? map['chatRoomId'];
          if (!completer.isCompleted) completer.complete(newChatId?.toString());
        }
      } catch (e) {
        log('⚠️ newMessage parse error: $e');
      }
    });

    socket.emit('sendMessage', messageData);

    // timeout
    Future.delayed(const Duration(seconds: 5), () {
      if (!completer.isCompleted) {
        log('⚠️ No notifyMessage/newMessage received (timeout)');
        completer.complete(null);
      }
    });

    return completer.future;
  }

  void sendTyping(String receiverEmail) {
    if (_isConnected) {
      socket.emit('typing', {'receiverEmail': receiverEmail});
    }
  }

  void stopTyping(String receiverEmail) {
    if (_isConnected) {
      socket.emit('stopTyping', {'receiverEmail': receiverEmail});
    }
  }

  void disconnect() {
    try {
      socket.disconnect();
    } catch (_) {}
    _isConnected = false;
    log('🔌 Socket disconnected manually');
  }

  Future<void> reconnect() async {
    try {
      if (_isConnected) disconnect();
      await Future.delayed(const Duration(seconds: 2));
      await initializeSocket();
    } catch (_) {}
  }

  void clearCallbacks() {
    onMessageReceived = null;
    onNotifyMessage = null;
    onRefundChat = null;
    onRefundMessage = null;
    onNotification = null;
    onUnreadMessages = null;
    onUnreadNotifications = null;
    onSocketError = null;
    onUserTyping = null;
    onUserStoppedTyping = null;
    onConnectionStateChange = null;
  }
}
