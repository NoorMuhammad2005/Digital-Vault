import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/chat_thread.dart';
import 'app_avatar.dart';

class ChatThreadCard extends StatelessWidget {
  const ChatThreadCard({
    required this.thread,
    required this.otherUser,
    required this.unreadCount,
    required this.timestampLabel,
    required this.onTap,
    super.key,
  });

  final ChatThread thread;
  final AppUser otherUser;
  final int unreadCount;
  final String timestampLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        onTap: onTap,
        leading: AppAvatar(user: otherUser),
        title: Text(
          otherUser.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            thread.lastMessagePreview,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF5C6B74)),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              timestampLabel,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF7D8B94),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B7A2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
