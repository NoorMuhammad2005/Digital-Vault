import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';
import '../widgets/app_avatar.dart';
import 'chat_screen.dart';

class NewChatScreen extends StatelessWidget {
  const NewChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();
    final users = state.contacts.isEmpty ? state.allOtherUsers : state.contacts;

    return Scaffold(
      appBar: AppBar(title: const Text('New Chat')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              leading: AppAvatar(user: user),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(user.status),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                final thread = context.read<ChatAppState>().openOrCreateThread(user.id);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => ChatScreen(threadId: thread.id),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
