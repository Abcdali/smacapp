import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:smac/models/chat_models.dart';
import 'package:smac/repositories/chat_repository.dart';
import 'package:smac/services/socket_service.dart';
import 'package:smac/services/token_service.dart';
import 'package:smac/utils/view_state.dart';
import 'package:smac/utils/notification_helper.dart'; // contains showInAppNotification

class ChatViewModel extends ChangeNotifier {
  // -------------------------
  // Chat & Message State
  // -------------------------
  ViewState _chatsState = ViewState.initial;
  ViewState get chatsState => _chatsState;

  List<ChatItem> _chatItems = [];
  List<ChatItem> get chatItems => _chatItems;

  ViewState _messagesState = ViewState.initial;
  ViewState get messagesState => _messagesState;

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  // Current chat info
  String? _currentChatId;
  String? get currentChatId => _currentChatId;

  String? _currentChatEmail;
  String? get currentChatEmail => _currentChatEmail;

  // Socket state
  bool _isSocketConnected = false;
  bool get isSocketConnected => _isSocketConnected;

  // Error
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // User
  String? _currentUserEmail;

  // External listeners
  Function(ChatMessage message)? _externalMsgListener;
  BuildContext? _externalMsgListenerContext;

  ChatViewModel() {
    _loadCurrentUserEmail();
  }

  // -------------------------
  // External Setters
  // -------------------------
  void setExternalMessageListener(Function(ChatMessage) callback) {
    _externalMsgListener = callback;
  }

  void setExternalContext(BuildContext context) {
    _externalMsgListenerContext = context;
  }

  // -------------------------
  // Socket Connection & Listeners
  // -------------------------
  Future<void> connectSocketIfNeeded() async {
    final socketService = SocketService.instance;

    if (!socketService.isConnected) {
      await socketService.initializeSocket();
    }

    socketService.onConnectionStateChange = (isConnected) {
      _isSocketConnected = isConnected;
      notifyListeners();
    };

    socketService.onNotifyMessage = (data) {
      try {
        log('Socket notifyMessage: $data');
        fetchChatRooms();
      } catch (e) {
        log('notifyMessage parse error: $e');
      }
    };

    socketService.onNotification = (data) {
      final type = data['type']?.toString() ?? '';
      if (type == 'message') {
        final referenceId =
            data['referenceId']?.toString() ?? data['chatId']?.toString();
        // Show in-app notification if context exists
        if (_externalMsgListenerContext != null) {
          showInAppNotification(
            _externalMsgListenerContext!,
            '${data['sender']['firstName']} ${data['sender']['lastName']}',
            data['message']?.toString() ?? '',
          );
        }
      }
    };

    socketService.onMessageReceived = (data) {
      try {
        final Map<String, dynamic> map = Map<String, dynamic>.from(data);
        final chatId =
            map['chatId']?.toString() ?? map['chatRoomId']?.toString() ?? '';

        if (_currentChatId != null && chatId == _currentChatId) {
          fetchChatMessages(chatId).then((_) {
            final latest = _messages.isNotEmpty ? _messages.last : null;
            if (latest != null) _externalMsgListener?.call(latest);
          });
        } else {
          fetchChatRooms();
          try {
            final incoming = ChatMessage.fromJson(map);
            _externalMsgListener?.call(incoming);
          } catch (_) {}
        }
      } catch (e) {
        log('onMessageReceived handler error: $e');
      }
    };
  }

  // -------------------------
  // Current User Email
  // -------------------------
  Future<void> _loadCurrentUserEmail() async {
    try {
      final user = await TokenManager.getCurrentUser();
      _currentUserEmail = user?.email;
      log('👤 Current user email: $_currentUserEmail');
    } catch (e) {
      log('❌ Error loading current user email: $e');
    }
  }

  // -------------------------
  // Chat Rooms & Messages
  // -------------------------
  Future<void> fetchChatRooms() async {
    _chatsState = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ChatRepository.getAllChats();
      if (response['success'] == true) {
        _chatItems = response['chats'] as List<ChatItem>;
        _chatsState = _chatItems.isEmpty ? ViewState.empty : ViewState.loaded;
      } else {
        _errorMessage = response['message'];
        _chatsState = ViewState.error;
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch chats: ${e.toString()}';
      _chatsState = ViewState.error;
    }

    notifyListeners();
  }

  Future<void> fetchChatMessages(String chatId) async {
    _messagesState = ViewState.loading;
    _currentChatId = chatId;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ChatRepository.getChatMessages(chatId: chatId);
      if (response['success'] == true) {
        _messages = response['messages'] as List<ChatMessage>;
        _messagesState = _messages.isEmpty ? ViewState.empty : ViewState.loaded;
      } else {
        _errorMessage = response['message'];
        _messagesState = ViewState.error;
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch messages: ${e.toString()}';
      _messagesState = ViewState.error;
    }

    notifyListeners();
  }

  ChatItem? _findChatByEmail(String email) {
    final target = email.toLowerCase();
    for (final chat in _chatItems) {
      try {
        if (chat.user.email.toLowerCase() == target ||
            chat.senderEmail.toLowerCase() == target)
          return chat;
      } catch (_) {}
    }
    return null;
  }

  Future<void> startChatWithEmail(String email, String userName) async {
    _currentChatEmail = email;
    _errorMessage = null;

    await connectSocketIfNeeded();
    if (_chatItems.isEmpty) await fetchChatRooms();

    final existingChat = _findChatByEmail(email);

    if (existingChat != null) {
      _currentChatId = existingChat.chatId;
      await fetchChatMessages(_currentChatId!);
    } else {
      _currentChatId = null;
      _messages.clear();
      _messagesState = ViewState.loaded;
      notifyListeners();
    }
  }

  // -------------------------
  // Send Message
  // -------------------------
  Future<void> sendMessage(String content) async {
    final trimmedContent = content.trim();
    if (trimmedContent.isEmpty || _currentChatEmail == null) return;

    if (!_isSocketConnected) await connectSocketIfNeeded();
    if (!_isSocketConnected) {
      _errorMessage = "Unable to connect to chat server.";
      notifyListeners();
      return;
    }

    try {
      final user = await TokenManager.getCurrentUser();
      _currentUserEmail ??= user?.email;

      final localMessage = ChatMessage(
        messageId: 'local_${DateTime.now().millisecondsSinceEpoch}',
        senderEmail: user?.email ?? 'me',
        chatId: _currentChatId ?? 'pending',
        content: trimmedContent,
        isSent: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        user: ChatUser(
          email: user?.email ?? 'me',
          firstName: user?.firstName ?? 'Me',
          lastName: user?.lastName ?? '',
          profilePic: user?.profilePic,
        ),
      );

      _messages.add(localMessage);
      notifyListeners();

      final chatIdToSend = _currentChatId;

      final newChatId = await SocketService.instance.sendMessage(
        receiverEmail: _currentChatEmail!,
        content: trimmedContent,
        chatId: chatIdToSend,
      );

      if (_currentChatId == null && newChatId != null) {
        _currentChatId = newChatId;
        for (int i = 0; i < _messages.length; i++) {
          if (_messages[i].chatId == 'pending') {
            _messages[i] = _messages[i].copyWith(chatId: newChatId);
          }
        }
        notifyListeners();
        await fetchChatMessages(newChatId);
      }

      try {
        await fetchChatRooms();
      } catch (_) {}
    } catch (e) {
      _errorMessage = 'Failed to send message';
      notifyListeners();
    }
  }

  bool isMessageFromCurrentUser(ChatMessage message) =>
      message.senderEmail == _currentUserEmail;

  void leaveCurrentChat() {
    _currentChatEmail = null;
    _currentChatId = null;
    _messages.clear();
    _messagesState = ViewState.initial;
    notifyListeners();
  }

  @override
  void dispose() {
    _externalMsgListener = null;
    SocketService.instance.clearCallbacks();
    super.dispose();
  }
}
