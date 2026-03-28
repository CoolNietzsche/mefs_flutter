import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.login,
    super.companyId,
    super.companyName,
    super.lang,
    super.tz,
    super.isAdmin,
    super.sessionId,
    super.serverUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['uid'] ?? json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      login: json['login']?.toString() ?? '',
      companyId: json['company_id'] is List && json['company_id'].isNotEmpty
          ? json['company_id'][0] as int
          : json['company_id'] as int?,
      companyName: json['company_id'] is List && json['company_id'].length > 1
          ? json['company_id'][1].toString()
          : json['company_name']?.toString(),
      lang: json['lang']?.toString(),
      tz: json['tz']?.toString(),
      isAdmin: json['is_admin'] == true || json['is_system'] == true,
      sessionId: json['session_id']?.toString(),
      serverUrl: json['server_url']?.toString(),
    );
  }

  factory UserModel.fromOdooResponse(Map<String, dynamic> result) {
    // Handle Odoo authentication response
    final userContext = result['user_context'] ?? {};
    
    return UserModel(
      id: result['uid'] ?? 0,
      name: result['name']?.toString() ?? '',
      email: result['username']?.toString() ?? 
             result['login']?.toString() ?? '',
      login: result['login']?.toString() ?? '',
      companyId: result['company_id'] is int ? result['company_id'] : null,
      companyName: null,
      lang: userContext['lang']?.toString(),
      tz: userContext['tz']?.toString(),
      isAdmin: result['is_system'] == true || result['is_admin'] == true,
      sessionId: result['session_id']?.toString(),
      serverUrl: null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': id,
      'name': name,
      'email': email,
      'login': login,
      'company_id': companyId,
      'company_name': companyName,
      'lang': lang,
      'tz': tz,
      'is_admin': isAdmin,
      'session_id': sessionId,
      'server_url': serverUrl,
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      login: user.login,
      companyId: user.companyId,
      companyName: user.companyName,
      lang: user.lang,
      tz: user.tz,
      isAdmin: user.isAdmin,
      sessionId: user.sessionId,
      serverUrl: user.serverUrl,
    );
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? login,
    int? companyId,
    String? companyName,
    String? lang,
    String? tz,
    bool? isAdmin,
    String? sessionId,
    String? serverUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      login: login ?? this.login,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      lang: lang ?? this.lang,
      tz: tz ?? this.tz,
      isAdmin: isAdmin ?? this.isAdmin,
      sessionId: sessionId ?? this.sessionId,
      serverUrl: serverUrl ?? this.serverUrl,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, login: $login)';
  }
}
