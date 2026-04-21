import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/auth_account.dart';
import '../models/chat_message.dart';
import '../models/chat_thread.dart';

final List<AppUser> seedUsers = <AppUser>[
  AppUser(
    id: 'u1',
    name: 'Aisha Khan',
    email: 'aisha@chatapp.dev',
    status: 'Designing product flows and always online.',
    photoUrl: '',
    contacts: const ['u2', 'u3', 'u4'],
    createdAt: DateTime(2026, 1, 3),
  ),
  AppUser(
    id: 'u2',
    name: 'Omar Ali',
    email: 'omar@chatapp.dev',
    status: 'Coffee first, then code.',
    photoUrl: '',
    contacts: const ['u1', 'u3'],
    createdAt: DateTime(2026, 1, 6),
  ),
  AppUser(
    id: 'u3',
    name: 'Sara Noor',
    email: 'sara@chatapp.dev',
    status: 'Sharing updates from everywhere.',
    photoUrl: '',
    contacts: const ['u1', 'u2', 'u4'],
    createdAt: DateTime(2026, 1, 8),
  ),
  AppUser(
    id: 'u4',
    name: 'Noah Rahman',
    email: 'noah@chatapp.dev',
    status: 'Available for quick calls.',
    photoUrl: '',
    contacts: const ['u1', 'u3'],
    createdAt: DateTime(2026, 1, 12),
  ),
];

final List<AuthAccount> seedAccounts = <AuthAccount>[
  const AuthAccount(userId: 'u1', email: 'aisha@chatapp.dev', password: '123456'),
  const AuthAccount(userId: 'u2', email: 'omar@chatapp.dev', password: '123456'),
  const AuthAccount(userId: 'u3', email: 'sara@chatapp.dev', password: '123456'),
  const AuthAccount(userId: 'u4', email: 'noah@chatapp.dev', password: '123456'),
];

final List<ChatThread> seedThreads = <ChatThread>[
  ChatThread(
    id: 't1',
    participantIds: const ['u1', 'u2'],
    lastMessagePreview: 'I will send the latest mockups in 10 minutes.',
    lastMessageAt: DateTime(2026, 4, 20, 10, 10),
    unreadByUserIds: const ['u1'],
  ),
  ChatThread(
    id: 't2',
    participantIds: const ['u1', 'u3'],
    lastMessagePreview: 'Shared 3 files',
    lastMessageAt: DateTime(2026, 4, 20, 9, 40),
    unreadByUserIds: const [],
  ),
  ChatThread(
    id: 't3',
    participantIds: const ['u1', 'u4'],
    lastMessagePreview: 'Can we move the sync to 4 PM?',
    lastMessageAt: DateTime(2026, 4, 19, 18, 5),
    unreadByUserIds: const [],
  ),
];

final List<ChatMessage> seedMessages = <ChatMessage>[
  ChatMessage(
    id: 'm1',
    threadId: 't1',
    senderId: 'u2',
    body: 'Morning. Did you review the onboarding copy?',
    type: MessageType.text,
    timestamp: DateTime(2026, 4, 20, 9, 55),
  ),
  ChatMessage(
    id: 'm2',
    threadId: 't1',
    senderId: 'u1',
    body: 'Yes, I made a couple of edits and it reads much better now.',
    type: MessageType.text,
    timestamp: DateTime(2026, 4, 20, 10, 2),
  ),
  ChatMessage(
    id: 'm3',
    threadId: 't1',
    senderId: 'u2',
    body: 'I will send the latest mockups in 10 minutes.',
    type: MessageType.text,
    timestamp: DateTime(2026, 4, 20, 10, 10),
  ),
  ChatMessage(
    id: 'm4',
    threadId: 't2',
    senderId: 'u3',
    body: 'Campaign asset preview',
    type: MessageType.image,
    timestamp: DateTime(2026, 4, 20, 9, 10),
    fileName: 'launch-preview.png',
  ),
  ChatMessage(
    id: 'm5',
    threadId: 't2',
    senderId: 'u1',
    body: 'Looks clean. Can you also send the caption options?',
    type: MessageType.text,
    timestamp: DateTime(2026, 4, 20, 9, 18),
  ),
  ChatMessage(
    id: 'm6',
    threadId: 't2',
    senderId: 'u3',
    body: 'Draft content sheet',
    type: MessageType.file,
    timestamp: DateTime(2026, 4, 20, 9, 40),
    fileName: 'content-draft.pdf',
  ),
  ChatMessage(
    id: 'm7',
    threadId: 't3',
    senderId: 'u4',
    body: 'Can we move the sync to 4 PM?',
    type: MessageType.text,
    timestamp: DateTime(2026, 4, 19, 18, 5),
  ),
];

final List<AppNotification> seedNotifications = <AppNotification>[
  AppNotification(
    id: 'n1',
    title: 'New message from Omar',
    body: 'I will send the latest mockups in 10 minutes.',
    timestamp: DateTime(2026, 4, 20, 10, 10),
  ),
  AppNotification(
    id: 'n2',
    title: 'Sara shared a file',
    body: 'content-draft.pdf',
    timestamp: DateTime(2026, 4, 20, 9, 40),
    isRead: true,
  ),
];
