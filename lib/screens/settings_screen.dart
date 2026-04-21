import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChatAppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('Notifications'),
                  subtitle: const Text('Receive new message alerts inside the app'),
                  value: state.notificationsEnabled,
                  onChanged: (value) =>
                      context.read<ChatAppState>().toggleNotifications(value),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('Read receipts'),
                  subtitle: const Text('Show when you have seen messages'),
                  value: state.readReceiptsEnabled,
                  onChanged: (value) =>
                      context.read<ChatAppState>().toggleReadReceipts(value),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('Auto-download media'),
                  subtitle: const Text('Automatically keep shared files ready'),
                  value: state.mediaAutoDownload,
                  onChanged: (value) =>
                      context.read<ChatAppState>().toggleMediaAutoDownload(value),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
