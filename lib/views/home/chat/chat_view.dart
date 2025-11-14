// views/home/chat/chat_view.dart (FINAL FIXED)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smac/utils/app_colors.dart';
import 'package:smac/utils/responsive_extension.dart';
import 'package:smac/utils/view_state.dart';
import 'package:smac/viewmodels/chat_viewmodel.dart';
import 'package:smac/views/home/chat/chat_detail_view.dart';
import 'package:smac/widgets/shimmer_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});
  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chatVM = context.read<ChatViewModel>();
      await chatVM.connectSocketIfNeeded();
      await chatVM.fetchChatRooms();
    });
  }

  final scrollController = ScrollController();

  void didUpdateWidget(ChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              'Chats',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary(context),
                fontSize: 20,
              ),
            ),
            8.wBox,
            Consumer<ChatViewModel>(
              builder: (context, chatViewModel, child) {
                return Container(
                  width: 8.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: chatViewModel.isSocketConnected
                        ? Colors.green
                        : Colors.red,
                    shape: BoxShape.circle,
                  ),
                );
              },
            ),
          ],
        ),
        backgroundColor: AppColors.surfaceColor(context),
        foregroundColor: AppColors.textPrimary(context),
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: AppColors.textPrimary(context)),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () {
              context.read<ChatViewModel>().fetchChatRooms();
            },
          ),
        ],
      ),
      backgroundColor: AppColors.backgroundColor(context),
      body: Consumer<ChatViewModel>(
        builder: (context, chatViewModel, child) {
          if (chatViewModel.chatsState == ViewState.loading) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              itemBuilder: (context, index) {
                return ShimmerWidgets.chatItemShimmer(context);
              },
            );
          }

          if (chatViewModel.chatsState == ViewState.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.grey,
                    ),
                    16.hBox,
                    Text(
                      chatViewModel.errorMessage ?? "Failed to load chats",
                      style: GoogleFonts.poppins(
                        color: AppColors.textPrimary(context),
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    16.hBox,
                    ElevatedButton(
                      onPressed: () => chatViewModel.fetchChatRooms(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        'Try Again',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (chatViewModel.chatsState == ViewState.empty ||
              chatViewModel.chatItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline,
                    size: 80,
                    color: Colors.grey,
                  ),
                  16.hBox,
                  Text(
                    'No conversations yet',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  8.hBox,
                  Text(
                    'Your chats will appear here',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: AppColors.textSecondary(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  24.hBox,
                  Consumer<ChatViewModel>(
                    builder: (context, chatViewModel, child) {
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: chatViewModel.isSocketConnected
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20.w),
                          border: Border.all(
                            color: chatViewModel.isSocketConnected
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
                                color: chatViewModel.isSocketConnected
                                    ? Colors.green
                                    : Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            8.wBox,
                            Text(
                              chatViewModel.isSocketConnected
                                  ? 'Connected to Chat Server'
                                  : 'Connecting to Chat Server...',
                              style: GoogleFonts.poppins(
                                fontSize: 12.sp,
                                color: chatViewModel.isSocketConnected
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
            );
          }

          final chatItems = chatViewModel.chatItems;
          return RefreshIndicator(
            onRefresh: () => chatViewModel.fetchChatRooms(),
            color: AppColors.primary,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chatItems.length,
              itemBuilder: (context, index) {
                final chat = chatItems[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceColor(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: CachedNetworkImage(
                        imageUrl: chat.user.profilePic ?? '',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Center(
                            child: Text(
                              chat.user.firstName.isNotEmpty
                                  ? chat.user.firstName[0].toUpperCase()
                                  : '?',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Center(
                            child: Text(
                              chat.user.firstName.isNotEmpty
                                  ? chat.user.firstName[0].toUpperCase()
                                  : '?',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      chat.user.fullName,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      chat.content,
                      style: GoogleFonts.poppins(
                        color: AppColors.textSecondary(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatTime(chat.createdAt),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                        if (!chat.isSent) ...[
                          4.hBox,
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatDetailView(
                            chatId: chat.chatId,
                            receiverEmail: chat.user.email,
                            receiverName: chat.user.fullName,
                            receiverProfilepic: chat.user.profilePic ?? "",
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
