// lib/password.dart
class PasswordEntry {
  int? id;
  String title;
  String username;
  String password;
  String note;

  PasswordEntry({
    this.id,
    required this.title,
    required this.username,
    required this.password,
    this.note = '',
  });

  factory PasswordEntry.fromMap(Map<String, dynamic> json) => PasswordEntry(
        id: json['id'] as int?,
        title: json['title'] as String,
        username: json['username'] as String,
        password: json['password'] as String,
        note: json['note'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'username': username,
        'password': password,
        'note': note,
      };
}
