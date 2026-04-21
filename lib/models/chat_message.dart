import 'dart:convert';

enum MessageType {
  text,
  image,
  file,
}

extension MessageTypeX on MessageType {
  String get nameValue {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.file:
        return 'file';
    }
  }

  static MessageType fromName(String value) {
    switch (value) {
      case 'image':
        return MessageType.image;
      case 'file':
        return MessageType.file;
      case 'text':
      default:
        return MessageType.text;
    }
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.body,
    required this.type,
    required this.timestamp,
    this.fileName,
  });

  final String id;
  final String threadId;
  final String senderId;
  final String body;
  final MessageType type;
  final DateTime timestamp;
  final String? fileName;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'threadId': threadId,
      'senderId': senderId,
      'body': body,
      'type': type.nameValue,
      'timestamp': timestamp.toIso8601String(),
      'fileName': fileName,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      threadId: map['threadId'] as String,
      senderId: map['senderId'] as String,
      body: map['body'] as String,
      type: MessageTypeX.fromName(map['type'] as String? ?? 'text'),
      timestamp: DateTime.parse(map['timestamp'] as String),
      fileName: map['fileName'] as String?,
    );
  }

  static String encodeList(List<ChatMessage> messages) {
    return jsonEncode(messages.map((message) => message.toMap()).toList());
  }

  static List<ChatMessage> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((item) => ChatMessage.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
