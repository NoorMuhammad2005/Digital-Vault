import 'package:flutter/material.dart';

import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    required this.message,
    required this.isMine,
    required this.timestampLabel,
    super.key,
  });

  final ChatMessage message;
  final bool isMine;
  final String timestampLabel;

  @override
  Widget build(BuildContext context) {
    final bubbleColor =
        isMine ? const Color(0xFF10B7A2) : const Color(0xFFFFFFFF);
    final textColor = isMine ? Colors.white : const Color(0xFF12212B);

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.type == MessageType.image)
                _AttachmentCard(
                  icon: Icons.image_rounded,
                  label: message.fileName ?? 'image.jpg',
                  caption: message.body,
                  foreground: textColor,
                  isMine: isMine,
                )
              else if (message.type == MessageType.file)
                _AttachmentCard(
                  icon: Icons.insert_drive_file_rounded,
                  label: message.fileName ?? 'document.pdf',
                  caption: message.body,
                  foreground: textColor,
                  isMine: isMine,
                )
              else
                Text(
                  message.body,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                timestampLabel,
                style: TextStyle(
                  color: isMine ? Colors.white70 : const Color(0xFF7D8B94),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({
    required this.icon,
    required this.label,
    required this.caption,
    required this.foreground,
    required this.isMine,
  });

  final IconData icon;
  final String label;
  final String caption;
  final Color foreground;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMine ? Colors.white.withOpacity(0.16) : const Color(0xFFF1F5F6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isMine
                ? Colors.white.withOpacity(0.16)
                : const Color(0xFFDDF8F3),
            child: Icon(icon, color: foreground),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  caption,
                  style: TextStyle(
                    color: isMine ? Colors.white70 : const Color(0xFF5C6B74),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
