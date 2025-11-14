// views/home/chat/chat_detail_view.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smac/utils/app_colors.dart';
import 'package:smac/utils/responsive_extension.dart';
import 'package:smac/utils/view_state.dart';
import 'package:smac/viewmodels/chat_viewmodel.dart';
import 'package:smac/models/chat_models.dart';
import 'package:smac/viewmodels/NotificationViewModel.dart';

class ChatDetailView extends StatefulWidget {
  final String? chatId;
  final String receiverEmail;
  final String receiverName;
  final String receiverProfilepic;

  ChatDetailView({
    super.key,
    this.chatId,
    required this.receiverEmail,
    required this.receiverName,
    required this.receiverProfilepic,
  });

  @override
  State<ChatDetailView> createState() => _ChatDetailViewState();
}

class _ChatDetailViewState extends State<ChatDetailView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chatVM = context.read<ChatViewModel>();

      await chatVM.connectSocketIfNeeded();
      await chatVM.startChatWithEmail(
        widget.receiverEmail,
        widget.receiverName,
      );

      if (chatVM.currentChatId != null) {
        await chatVM.fetchChatMessages(chatVM.currentChatId!);
      }

      // Listen for messages
      chatVM.setExternalMessageListener((newMsg) {
        _scrollToBottom();

        if (!chatVM.isMessageFromCurrentUser(newMsg)) {
          showInAppNotification(
            context,
            newMsg.user.firstName + ' ' + newMsg.user.lastName,
            newMsg.content,
          );
        }

        try {
          chatVM.fetchChatRooms();
        } catch (_) {}
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chatVM = context.read<ChatViewModel>();

      // Connect socket and start chat
      await chatVM.connectSocketIfNeeded();
      await chatVM.startChatWithEmail(
        widget.receiverEmail,
        widget.receiverName,
      );

      if (chatVM.currentChatId != null) {
        await chatVM.fetchChatMessages(chatVM.currentChatId!);
      }

      // Listen for incoming messages
      chatVM.setExternalMessageListener((newMsg) {
        _scrollToBottom();

        try {
          chatVM.fetchChatRooms();
        } catch (_) {}

        if (!chatVM.isMessageFromCurrentUser(newMsg)) {
          showInAppNotification(context, widget.receiverName, newMsg.content);
        }
      });

      // Optional: connect notifications if needed
      final notifVM = context.read<NotificationViewModel>();
      notifVM.connectSocketIfNeeded();
    });
  }

  @override
  void didUpdateWidget(covariant ChatDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isNotEmpty) {
      context.read<ChatViewModel>().sendMessage(message);
      _messageController.clear();
      _scrollToBottom();
    }
  }

  void showInAppNotification(
    BuildContext context,
    String title,
    String message,
  ) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey.shade300,
                  child: Text(title[0].toUpperCase()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: const TextStyle(color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // Auto dismiss after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dateTime) {
    try {
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      if (difference.inDays > 0) return '${difference.inDays}d ago';
      if (difference.inHours > 0) return '${difference.inHours}h ago';
      if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
      return 'Just now';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppColors.surfaceColor(context),
        elevation: 1,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.w,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage: widget.receiverProfilepic.isNotEmpty
                  ? NetworkImage(widget.receiverProfilepic)
                  : null,
              child: widget.receiverProfilepic.isEmpty
                  ? Text(
                      widget.receiverName.isNotEmpty
                          ? widget.receiverName[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        fontSize: 16.sp,
                      ),
                    )
                  : null,
            ),
            12.wBox,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.receiverName,
                    style: GoogleFonts.poppins(
                      color: AppColors.textPrimary(context),
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                    ),
                  ),
                  Text(
                    widget.receiverEmail,
                    style: GoogleFonts.poppins(
                      color: AppColors.textSecondary(context),
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Consumer<ChatViewModel>(
            builder: (context, viewModel, child) {
              return Container(
                margin: EdgeInsets.only(right: 16.w),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: viewModel.isSocketConnected
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.w),
                  border: Border.all(
                    color: viewModel.isSocketConnected
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: viewModel.isSocketConnected
                            ? Colors.green
                            : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    4.wBox,
                    Text(
                      viewModel.isSocketConnected ? 'Online' : 'Offline',
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        color: viewModel.isSocketConnected
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatViewModel>(
              builder: (context, vm, child) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _scrollToBottom(),
                );

                if (vm.messagesState == ViewState.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = vm.messages;

                if (messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 60.w,
                          color: Colors.grey,
                        ),
                        16.hBox,
                        Text(
                          'No messages yet',
                          style: GoogleFonts.poppins(
                            color: AppColors.textSecondary(context),
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        8.hBox,
                        Text(
                          'Start the conversation with ${widget.receiverName}!',
                          style: GoogleFonts.poppins(
                            color: AppColors.textSecondary(context),
                            fontSize: 14.sp,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16.w),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isFromMe = vm.isMessageFromCurrentUser(message);

                    return MessageBubble(
                      message: message,
                      isMe: isFromMe,
                      timeText: _formatTime(message.createdAt),
                    );
                  },
                );
              },
            ),
          ),

          // Message input
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.surfaceColor(context),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: GoogleFonts.poppins(
                          color: AppColors.textHint(context),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24.w),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: AppColors.cardColor(context),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                      maxLines: null,
                    ),
                  ),
                  8.wBox,
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    radius: 22.w,
                    child: IconButton(
                      icon: Icon(Icons.send, color: Colors.white, size: 18.w),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// MessageBubble widget
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final String timeText;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.timeText,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isMe ? AppColors.primary : AppColors.cardColor(context);
    final textColor = isMe ? Colors.white : AppColors.textPrimary(context);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4.h),
        padding: EdgeInsets.all(12.w),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: GoogleFonts.poppins(color: textColor, fontSize: 14.sp),
            ),
            4.hBox,
            Text(
              timeText,
              style: GoogleFonts.poppins(
                color: isMe
                    ? Colors.white.withOpacity(0.7)
                    : AppColors.textSecondary(context),
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
