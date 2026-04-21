import 'dart:convert';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.status,
    required this.photoUrl,
    required this.contacts,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String status;
  final String photoUrl;
  final List<String> contacts;
  final DateTime createdAt;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? status,
    String? photoUrl,
    List<String>? contacts,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      contacts: contacts ?? this.contacts,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'status': status,
      'photoUrl': photoUrl,
      'contacts': contacts,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      status: map['status'] as String? ?? '',
      photoUrl: map['photoUrl'] as String? ?? '',
      contacts: List<String>.from(map['contacts'] as List<dynamic>? ?? <String>[]),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  static String encodeList(List<AppUser> users) {
    return jsonEncode(users.map((user) => user.toMap()).toList());
  }

  static List<AppUser> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((item) => AppUser.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
