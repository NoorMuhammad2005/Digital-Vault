import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_message.dart';
import '../providers/chat_app_state.dart';
import '../widgets/app_avatar.dart';
import '../widgets/message_bubble.dart';
import 'media_shared_files_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    required this.threadId,
    super.key,
  });

  final String threadId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ChatAppState>().markThreadRead(widget.threadId);
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  String _formatTimestamp(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final suffix = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  Future<void> _send(BuildContext context) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }
    _messageController.clear();
    await context.read<ChatAppState>().sendTextMessage(
          threadId: widget.threadId,
          text: text,
        );
  }

  Future<void> _shareAttachment(
    BuildContext context,
    MessageType type,
  ) async {
    final fileName = type == MessageType.image ? 'shared-photo.png' : 'notes.pdf';
    final label = type == MessageType.image
        ? 'Shared a new image'
        : 'Shared a document';
    await context.read<ChatAppState>().sendAttachmentMessage(
          threadId: widget.threadId,
          type: type,
          label: label,
          fileName: fileName,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();
    final thread = state.threadById(widget.threadId);
    final me = state.currentUser;
    final otherUser = thread == null ? null : state.otherParticipant(thread);
    final messages = state.messagesForThread(widget.threadId);

    if (thread == null || me == null || otherUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Center(child: Text('Chat not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            AppAvatar(user: otherUser, radius: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUser.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    otherUser.status,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF6A7881),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.collections_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MediaSharedFilesScreen(threadId: widget.threadId),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return MessageBubble(
                  message: message,
                  isMine: message.senderId == me.id,
                  timestampLabel: _formatTimestamp(message.timestamp),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFFF5FBFA),
            ),
            child: Row(
              children: [
                PopupMenuButton<MessageType>(
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  onSelected: (type) => _shareAttachment(context, type),
                  itemBuilder: (_) => const [
                    PopupMenuItem<MessageType>(
                      value: MessageType.image,
                      child: Text('Share image'),
                    ),
                    PopupMenuItem<MessageType>(
                      value: MessageType.file,
                      child: Text('Share file'),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                    ),
                    onSubmitted: (_) => _send(context),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _send(context),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF10B7A2),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
