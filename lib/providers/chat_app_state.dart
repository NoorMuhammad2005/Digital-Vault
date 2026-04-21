import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/seed_data.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/auth_account.dart';
import '../models/chat_message.dart';
import '../models/chat_thread.dart';
import '../services/chat_storage_service.dart';

class ChatAppState extends ChangeNotifier {
  ChatAppState({required ChatStorageService storageService})
      : _storageService = storageService;

  final ChatStorageService _storageService;

  bool _initialized = false;
  bool _onboardingComplete = false;
  bool _notificationsEnabled = true;
  bool _readReceiptsEnabled = true;
  bool _mediaAutoDownload = true;
  String? _currentUserId;

  final List<AppUser> _users = <AppUser>[];
  final List<AuthAccount> _accounts = <AuthAccount>[];
  final List<ChatThread> _threads = <ChatThread>[];
  final List<ChatMessage> _messages = <ChatMessage>[];
  final List<AppNotification> _notifications = <AppNotification>[];
  final List<Timer> _pendingTimers = <Timer>[];

  bool get initialized => _initialized;
  bool get onboardingComplete => _onboardingComplete;
  bool get isLoggedIn => _currentUserId != null;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get readReceiptsEnabled => _readReceiptsEnabled;
  bool get mediaAutoDownload => _mediaAutoDownload;

  AppUser? get currentUser => _findUserById(_currentUserId);

  List<AppNotification> get notifications {
    final sorted = List<AppNotification>.from(_notifications)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  int get unreadNotificationCount {
    return _notifications.where((notification) => !notification.isRead).length;
  }

  List<AppUser> get allOtherUsers {
    return _users.where((user) => user.id != _currentUserId).toList();
  }

  List<AppUser> get contacts {
    final me = currentUser;
    if (me == null) {
      return <AppUser>[];
    }
    return me.contacts
        .map(_findUserById)
        .whereType<AppUser>()
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> initialize() async {
    final snapshot = await _storageService.load();
    _onboardingComplete = snapshot.onboardingComplete;
    _currentUserId = snapshot.currentUserId;
    _notificationsEnabled = snapshot.notificationsEnabled;
    _readReceiptsEnabled = snapshot.readReceiptsEnabled;
    _mediaAutoDownload = snapshot.mediaAutoDownload;
    _users
      ..clear()
      ..addAll(snapshot.users);
    _accounts
      ..clear()
      ..addAll(snapshot.accounts);
    _threads
      ..clear()
      ..addAll(snapshot.threads);
    _messages
      ..clear()
      ..addAll(snapshot.messages);
    _notifications
      ..clear()
      ..addAll(snapshot.notifications);
    _initialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final timer in _pendingTimers) {
      timer.cancel();
    }
    super.dispose();
  }

  Future<void> completeOnboarding() async {
    _onboardingComplete = true;
    await _save();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    AuthAccount? account;
    for (final item in _accounts) {
      if (item.email.toLowerCase() == email.trim().toLowerCase() &&
          item.password == password.trim()) {
        account = item;
        break;
      }
    }
    if (account == null) {
      return false;
    }
    _currentUserId = account.userId;
    await _save();
    notifyListeners();
    return true;
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final exists = _accounts.any(
      (account) => account.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      return false;
    }

    final now = DateTime.now();
    final userId = 'u${now.microsecondsSinceEpoch}';
    final user = AppUser(
      id: userId,
      name: name.trim(),
      email: normalizedEmail,
      status: 'Hey there! I am new on ChatApp.',
      photoUrl: '',
      contacts: const ['u1', 'u2'],
      createdAt: now,
    );

    _users.add(user);
    _accounts.add(
      AuthAccount(userId: userId, email: normalizedEmail, password: password),
    );
    _currentUserId = userId;

    _notifications.insert(
      0,
      AppNotification(
        id: 'n${now.microsecondsSinceEpoch}',
        title: 'Welcome to ChatApp',
        body: 'Your account is ready. Start chatting with your contacts.',
        timestamp: now,
      ),
    );

    await _save();
    notifyListeners();
    return true;
  }

  Future<bool> requestPasswordReset(String email) async {
    final exists = _accounts.any(
      (account) => account.email.toLowerCase() == email.trim().toLowerCase(),
    );
    if (!exists) {
      return false;
    }

    _notifications.insert(
      0,
      AppNotification(
        id: 'n${DateTime.now().microsecondsSinceEpoch}',
        title: 'Password reset requested',
        body: 'A password reset link has been simulated for ${email.trim()}.',
        timestamp: DateTime.now(),
      ),
    );
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    _currentUserId = null;
    await _save();
    notifyListeners();
  }

  List<ChatThread> threadsForCurrentUser() {
    final me = _currentUserId;
    if (me == null) {
      return <ChatThread>[];
    }
    final results =
        _threads.where((thread) => thread.participantIds.contains(me)).toList()
          ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return results;
  }

  AppUser? otherParticipant(ChatThread thread) {
    final me = _currentUserId;
    if (me == null) {
      return null;
    }
    final otherId = thread.participantIds.firstWhere(
      (id) => id != me,
      orElse: () => me,
    );
    return _findUserById(otherId);
  }

  List<ChatMessage> messagesForThread(String threadId) {
    final results =
        _messages.where((message) => message.threadId == threadId).toList()
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return results;
  }

  List<ChatMessage> sharedMediaForThread(String threadId) {
    return messagesForThread(threadId)
        .where((message) => message.type != MessageType.text)
        .toList();
  }

  ChatThread? threadById(String threadId) {
    for (final thread in _threads) {
      if (thread.id == threadId) {
        return thread;
      }
    }
    return null;
  }

  ChatThread openOrCreateThread(String otherUserId) {
    final me = _currentUserId!;
    ChatThread? existing;
    for (final thread in _threads) {
      if (thread.participantIds.length == 2 &&
          thread.participantIds.contains(me) &&
          thread.participantIds.contains(otherUserId)) {
        existing = thread;
        break;
      }
    }
    if (existing != null) {
      return existing;
    }

    final now = DateTime.now();
    final thread = ChatThread(
      id: 't${now.microsecondsSinceEpoch}',
      participantIds: <String>[me, otherUserId],
      lastMessagePreview: 'Start your conversation',
      lastMessageAt: now,
      unreadByUserIds: const [],
    );
    _threads.add(thread);
    _save();
    notifyListeners();
    return thread;
  }

  Future<void> addContact(String userId) async {
    final me = currentUser;
    if (me == null || me.contacts.contains(userId)) {
      return;
    }
    final updated = me.copyWith(contacts: <String>[...me.contacts, userId]);
    _replaceUser(updated);

    final other = _findUserById(userId);
    if (other != null && !other.contacts.contains(me.id)) {
      _replaceUser(
        other.copyWith(contacts: <String>[...other.contacts, me.id]),
      );
    }

    _notifications.insert(
      0,
      AppNotification(
        id: 'n${DateTime.now().microsecondsSinceEpoch}',
        title: 'Contact added',
        body: '${other?.name ?? 'User'} is now in your contacts.',
        timestamp: DateTime.now(),
      ),
    );

    await _save();
    notifyListeners();
  }

  List<AppUser> searchUsers(String query) {
    final normalized = query.trim().toLowerCase();
    final users = allOtherUsers;
    if (normalized.isEmpty) {
      return users;
    }
    return users.where((user) {
      return user.name.toLowerCase().contains(normalized) ||
          user.email.toLowerCase().contains(normalized) ||
          user.status.toLowerCase().contains(normalized);
    }).toList();
  }

  Future<void> sendTextMessage({
    required String threadId,
    required String text,
  }) async {
    await _sendMessage(
      threadId: threadId,
      body: text.trim(),
      type: MessageType.text,
    );
  }

  Future<void> sendAttachmentMessage({
    required String threadId,
    required MessageType type,
    required String label,
    required String fileName,
  }) async {
    await _sendMessage(
      threadId: threadId,
      body: label,
      type: type,
      fileName: fileName,
    );
  }

  Future<void> _sendMessage({
    required String threadId,
    required String body,
    required MessageType type,
    String? fileName,
  }) async {
    final me = _currentUserId;
    final thread = threadById(threadId);
    if (me == null || thread == null || body.isEmpty) {
      return;
    }

    final now = DateTime.now();
    final message = ChatMessage(
      id: 'm${now.microsecondsSinceEpoch}',
      threadId: threadId,
      senderId: me,
      body: body,
      type: type,
      fileName: fileName,
      timestamp: now,
    );
    _messages.add(message);

    final otherIds = thread.participantIds.where((id) => id != me).toList();
    _replaceThread(
      thread.copyWith(
        lastMessagePreview: _messagePreview(message),
        lastMessageAt: now,
        unreadByUserIds: otherIds,
      ),
    );

    await _save();
    notifyListeners();
    _scheduleSimulatedReply(threadId);
  }

  void markThreadRead(String threadId) {
    final me = _currentUserId;
    final thread = threadById(threadId);
    if (me == null || thread == null || !thread.unreadByUserIds.contains(me)) {
      return;
    }

    _replaceThread(
      thread.copyWith(
        unreadByUserIds: thread.unreadByUserIds.where((id) => id != me).toList(),
      ),
    );
    _save();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String status,
    required String photoUrl,
  }) async {
    final me = currentUser;
    if (me == null) {
      return;
    }
    _replaceUser(
      me.copyWith(
        name: name.trim(),
        status: status.trim(),
        photoUrl: photoUrl.trim(),
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    await _save();
    notifyListeners();
  }

  Future<void> toggleReadReceipts(bool value) async {
    _readReceiptsEnabled = value;
    await _save();
    notifyListeners();
  }

  Future<void> toggleMediaAutoDownload(bool value) async {
    _mediaAutoDownload = value;
    await _save();
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    await _save();
    notifyListeners();
  }

  int unreadCountForThread(String threadId) {
    final me = _currentUserId;
    final thread = threadById(threadId);
    if (me == null || thread == null || !thread.unreadByUserIds.contains(me)) {
      return 0;
    }
    return messagesForThread(threadId).where((message) => message.senderId != me).length;
  }

  AppUser? userById(String id) => _findUserById(id);

  String _messagePreview(ChatMessage message) {
    switch (message.type) {
      case MessageType.image:
        return 'Shared image';
      case MessageType.file:
        return 'Shared file';
      case MessageType.text:
        return message.body;
    }
  }

  void _scheduleSimulatedReply(String threadId) {
    final thread = threadById(threadId);
    final me = _currentUserId;
    if (thread == null || me == null || thread.participantIds.length != 2) {
      return;
    }
    final otherId = thread.participantIds.firstWhere((id) => id != me);
    final timer = Timer(const Duration(milliseconds: 1400), () async {
      final refreshedThread = threadById(threadId);
      if (refreshedThread == null) {
        return;
      }
      final replies = <String>[
        'Sounds good to me.',
        'Perfect, thanks for the update.',
        'I just saw this and I am on it.',
        'Let me send the next part shortly.',
      ];
      final now = DateTime.now();
      final reply = replies[now.millisecond % replies.length];
      final message = ChatMessage(
        id: 'm${now.microsecondsSinceEpoch}',
        threadId: threadId,
        senderId: otherId,
        body: reply,
        type: MessageType.text,
        timestamp: now,
      );
      _messages.add(message);
      _replaceThread(
        refreshedThread.copyWith(
          lastMessagePreview: reply,
          lastMessageAt: now,
          unreadByUserIds: _currentUserId == null ? const [] : <String>[_currentUserId!],
        ),
      );

      if (_notificationsEnabled) {
        final sender = _findUserById(otherId);
        _notifications.insert(
          0,
          AppNotification(
            id: 'n${now.microsecondsSinceEpoch}',
            title: 'New message from ${sender?.name ?? 'Contact'}',
            body: reply,
            timestamp: now,
          ),
        );
      }

      await _save();
      notifyListeners();
    });
    _pendingTimers.add(timer);
  }

  void _replaceUser(AppUser updatedUser) {
    final index = _users.indexWhere((user) => user.id == updatedUser.id);
    if (index >= 0) {
      _users[index] = updatedUser;
    }
  }

  void _replaceThread(ChatThread updatedThread) {
    final index = _threads.indexWhere((thread) => thread.id == updatedThread.id);
    if (index >= 0) {
      _threads[index] = updatedThread;
    }
  }

  AppUser? _findUserById(String? id) {
    if (id == null) {
      return null;
    }
    for (final user in _users) {
      if (user.id == id) {
        return user;
      }
    }
    return null;
  }

  Future<void> _save() {
    return _storageService.save(
      onboardingComplete: _onboardingComplete,
      currentUserId: _currentUserId,
      notificationsEnabled: _notificationsEnabled,
      readReceiptsEnabled: _readReceiptsEnabled,
      mediaAutoDownload: _mediaAutoDownload,
      users: _users,
      accounts: _accounts,
      threads: _threads,
      messages: _messages,
      notifications: _notifications,
    );
  }
}
