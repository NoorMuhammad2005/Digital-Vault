import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';
import '../widgets/app_avatar.dart';
import '../widgets/empty_state_card.dart';
import 'chat_screen.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();
    final contacts = state.contacts;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Contacts',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: contacts.isEmpty
            ? const Center(
                child: EmptyStateCard(
                  icon: Icons.people_outline_rounded,
                  title: 'No contacts yet',
                  subtitle: 'Add people from the Search tab to build your contact list.',
                ),
              )
            : ListView.separated(
                itemCount: contacts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final user = contacts[index];
                  return Card(
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      leading: AppAvatar(user: user),
                      title: Text(
                        user.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(user.status),
                      ),
                      trailing: FilledButton.tonal(
                        onPressed: () {
                          final thread = context
                              .read<ChatAppState>()
                              .openOrCreateThread(user.id);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ChatScreen(threadId: thread.id),
                            ),
                          );
                        },
                        child: const Text('Message'),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
