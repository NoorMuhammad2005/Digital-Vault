import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';
import '../widgets/chat_thread_card.dart';
import '../widgets/empty_state_card.dart';
import 'chat_screen.dart';
import 'new_chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  String _formatTimestamp(DateTime dateTime) {
    final now = DateTime.now();
    if (now.year == dateTime.year &&
        now.month == dateTime.month &&
        now.day == dateTime.day) {
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final suffix = dateTime.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $suffix';
    }
    return '${dateTime.day}/${dateTime.month}';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();
    final threads = state.threadsForCurrentUser();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: threads.isEmpty
            ? const Center(
                child: EmptyStateCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No chats yet',
                  subtitle:
                      'Start a new conversation and your chats will appear here.',
                ),
              )
            : ListView.separated(
                itemCount: threads.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final thread = threads[index];
                  final other = state.otherParticipant(thread);
                  if (other == null) {
                    return const SizedBox.shrink();
                  }
                  return ChatThreadCard(
                    thread: thread,
                    otherUser: other,
                    unreadCount: state.unreadCountForThread(thread.id),
                    timestampLabel: _formatTimestamp(thread.lastMessageAt),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ChatScreen(threadId: thread.id),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NewChatScreen()),
          );
        },
         icon: Icon(Icons.edit_square_rounded),
        label: const Text('New Chat'),
      ),
    );
  }
}
