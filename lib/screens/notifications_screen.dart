import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';
import '../widgets/empty_state_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _label(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes.clamp(1, 59)}m ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }
    return '${difference.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();
    final notifications = state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'Notifications',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 10),
            if (state.unreadNotificationCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B7A2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  state.unreadNotificationCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: notifications.isEmpty
                ? null
                : () => context.read<ChatAppState>().markAllNotificationsRead(),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: notifications.isEmpty
            ? const Center(
                child: EmptyStateCard(
                  icon: Icons.notifications_none_rounded,
                  title: 'No notifications',
                  subtitle: 'You are all caught up for now.',
                ),
              )
            : ListView.separated(
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return Card(
                    color: notification.isRead
                        ? Colors.white
                        : const Color(0xFFEFFFFB),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFDDF8F3),
                        child: Icon(
                          notification.isRead
                              ? Icons.notifications_none_rounded
                              : Icons.notifications_active_rounded,
                          color: const Color(0xFF0E8D7E),
                        ),
                      ),
                      title: Text(
                        notification.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(notification.body),
                      ),
                      trailing: Text(
                        _label(notification.timestamp),
                        style: const TextStyle(
                          color: Color(0xFF7D8B94),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
