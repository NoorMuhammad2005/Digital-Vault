import 'dart:convert';

class ChatThread {
  const ChatThread({
    required this.id,
    required this.participantIds,
    required this.lastMessagePreview,
    required this.lastMessageAt,
    required this.unreadByUserIds,
  });

  final String id;
  final List<String> participantIds;
  final String lastMessagePreview;
  final DateTime lastMessageAt;
  final List<String> unreadByUserIds;

  ChatThread copyWith({
    String? id,
    List<String>? participantIds,
    String? lastMessagePreview,
    DateTime? lastMessageAt,
    List<String>? unreadByUserIds,
  }) {
    return ChatThread(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadByUserIds: unreadByUserIds ?? this.unreadByUserIds,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'participantIds': participantIds,
      'lastMessagePreview': lastMessagePreview,
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'unreadByUserIds': unreadByUserIds,
    };
  }

  factory ChatThread.fromMap(Map<String, dynamic> map) {
    return ChatThread(
      id: map['id'] as String,
      participantIds:
          List<String>.from(map['participantIds'] as List<dynamic>? ?? <String>[]),
      lastMessagePreview: map['lastMessagePreview'] as String? ?? '',
      lastMessageAt: DateTime.parse(map['lastMessageAt'] as String),
      unreadByUserIds:
          List<String>.from(map['unreadByUserIds'] as List<dynamic>? ?? <String>[]),
    );
  }

  static String encodeList(List<ChatThread> threads) {
    return jsonEncode(threads.map((thread) => thread.toMap()).toList());
  }

  static List<ChatThread> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((item) => ChatThread.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
