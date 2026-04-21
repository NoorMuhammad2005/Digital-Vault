import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/chat_app_state.dart';
import 'services/chat_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState = ChatAppState(storageService: ChatStorageService());
  await appState.initialize();

  runApp(
    ChangeNotifierProvider<ChatAppState>.value(
      value: appState,
      child: const ChatApp(),
    ),
  );
}
