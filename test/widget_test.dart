import 'package:chat_app/app.dart';
import 'package:chat_app/providers/chat_app_state.dart';
import 'package:chat_app/services/chat_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows ChatApp on splash', (tester) async {
    final state = ChatAppState(storageService: ChatStorageService());

    await tester.pumpWidget(
      ChangeNotifierProvider<ChatAppState>.value(
        value: state,
        child: const ChatApp(),
      ),
    );

    expect(find.text('ChatApp'), findsOneWidget);
  });
}
