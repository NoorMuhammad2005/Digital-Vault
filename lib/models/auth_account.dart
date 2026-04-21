import 'dart:convert';

class AuthAccount {
  const AuthAccount({
    required this.userId,
    required this.email,
    required this.password,
  });

  final String userId;
  final String email;
  final String password;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'email': email,
      'password': password,
    };
  }

  factory AuthAccount.fromMap(Map<String, dynamic> map) {
    return AuthAccount(
      userId: map['userId'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
    );
  }

  static String encodeList(List<AuthAccount> accounts) {
    return jsonEncode(accounts.map((account) => account.toMap()).toList());
  }

  static List<AuthAccount> decodeList(String rawJson) {
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map((item) => AuthAccount.fromMap(item as Map<String, dynamic>))
        .toList();
  }
}
