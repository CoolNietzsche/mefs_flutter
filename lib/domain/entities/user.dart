import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? login;
  final int? companyId;
  final String? companyName;
  final String? lang;
  final String? tz;
  final bool isAdmin;
  final String? sessionId;
  final String? serverUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.login,
    this.companyId,
    this.companyName,
    this.lang,
    this.tz,
    this.isAdmin = false,
    this.sessionId,
    this.serverUrl,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        login,
        companyId,
        companyName,
        lang,
        tz,
        isAdmin,
        sessionId,
        serverUrl,
      ];

  bool get isAuthenticated => id > 0;

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}
