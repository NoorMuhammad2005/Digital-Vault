import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_message.dart';
import '../providers/chat_app_state.dart';
import '../widgets/empty_state_card.dart';

class MediaSharedFilesScreen extends StatelessWidget {
  const MediaSharedFilesScreen({
    required this.threadId,
    super.key,
  });

  final String threadId;

  String _typeLabel(MessageType type) {
    switch (type) {
      case MessageType.image:
        return 'Image';
      case MessageType.file:
        return 'File';
      case MessageType.text:
        return 'Text';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();
    final messages = state.sharedMediaForThread(threadId);

    return Scaffold(
      appBar: AppBar(title: const Text('Media & Shared Files')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: messages.isEmpty
            ? const Center(
                child: EmptyStateCard(
                  icon: Icons.collections_rounded,
                  title: 'Nothing shared yet',
                  subtitle: 'Images and files shared in this chat will appear here.',
                ),
              )
            : ListView.separated(
                itemCount: messages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final sender = state.userById(message.senderId);
                  return Card(
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFDDF8F3),
                        child: Icon(
                          message.type == MessageType.image
                              ? Icons.image_rounded
                              : Icons.insert_drive_file_rounded,
                          color: const Color(0xFF0E8D7E),
                        ),
                      ),
                      title: Text(
                        message.fileName ?? message.body,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '${_typeLabel(message.type)} shared by ${sender?.name ?? 'Unknown'}',
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
