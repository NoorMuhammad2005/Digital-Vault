import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/auth_account.dart';
import '../models/chat_message.dart';
import '../models/chat_thread.dart';

class ChatStorageSnapshot {
  const ChatStorageSnapshot({
    required this.onboardingComplete,
    required this.currentUserId,
    required this.notificationsEnabled,
    required this.readReceiptsEnabled,
    required this.mediaAutoDownload,
    required this.users,
    required this.accounts,
    required this.threads,
    required this.messages,
    required this.notifications,
  });

  final bool onboardingComplete;
  final String? currentUserId;
  final bool notificationsEnabled;
  final bool readReceiptsEnabled;
  final bool mediaAutoDownload;
  final List<AppUser> users;
  final List<AuthAccount> accounts;
  final List<ChatThread> threads;
  final List<ChatMessage> messages;
  final List<AppNotification> notifications;
}

class ChatStorageService {
  static const _onboardingKey = 'chat_onboarding_complete';
  static const _currentUserKey = 'chat_current_user';
  static const _notificationsEnabledKey = 'chat_notifications_enabled';
  static const _readReceiptsKey = 'chat_read_receipts';
  static const _mediaAutoDownloadKey = 'chat_media_auto_download';
  static const _usersKey = 'chat_users';
  static const _accountsKey = 'chat_accounts';
  static const _threadsKey = 'chat_threads';
  static const _messagesKey = 'chat_messages';
  static const _notificationsKey = 'chat_notifications';

  Future<ChatStorageSnapshot> load() async {
    final preferences = await SharedPreferences.getInstance();
    final rawUsers = preferences.getString(_usersKey);
    final rawAccounts = preferences.getString(_accountsKey);
    final rawThreads = preferences.getString(_threadsKey);
    final rawMessages = preferences.getString(_messagesKey);
    final rawNotifications = preferences.getString(_notificationsKey);

    return ChatStorageSnapshot(
      onboardingComplete: preferences.getBool(_onboardingKey) ?? false,
      currentUserId: preferences.getString(_currentUserKey),
      notificationsEnabled: preferences.getBool(_notificationsEnabledKey) ?? true,
      readReceiptsEnabled: preferences.getBool(_readReceiptsKey) ?? true,
      mediaAutoDownload: preferences.getBool(_mediaAutoDownloadKey) ?? true,
      users: rawUsers == null ? seedUsers : AppUser.decodeList(rawUsers),
      accounts:
          rawAccounts == null ? seedAccounts : AuthAccount.decodeList(rawAccounts),
      threads:
          rawThreads == null ? seedThreads : ChatThread.decodeList(rawThreads),
      messages:
          rawMessages == null ? seedMessages : ChatMessage.decodeList(rawMessages),
      notifications: rawNotifications == null
          ? seedNotifications
          : AppNotification.decodeList(rawNotifications),
    );
  }

  Future<void> save({
    required bool onboardingComplete,
    required String? currentUserId,
    required bool notificationsEnabled,
    required bool readReceiptsEnabled,
    required bool mediaAutoDownload,
    required List<AppUser> users,
    required List<AuthAccount> accounts,
    required List<ChatThread> threads,
    required List<ChatMessage> messages,
    required List<AppNotification> notifications,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingKey, onboardingComplete);
    if (currentUserId == null) {
      await preferences.remove(_currentUserKey);
    } else {
      await preferences.setString(_currentUserKey, currentUserId);
    }
    await preferences.setBool(_notificationsEnabledKey, notificationsEnabled);
    await preferences.setBool(_readReceiptsKey, readReceiptsEnabled);
    await preferences.setBool(_mediaAutoDownloadKey, mediaAutoDownload);
    await preferences.setString(_usersKey, AppUser.encodeList(users));
    await preferences.setString(_accountsKey, AuthAccount.encodeList(accounts));
    await preferences.setString(_threadsKey, ChatThread.encodeList(threads));
    await preferences.setString(_messagesKey, ChatMessage.encodeList(messages));
    await preferences.setString(
      _notificationsKey,
      AppNotification.encodeList(notifications),
    );
  }
}
