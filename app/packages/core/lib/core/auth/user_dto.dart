import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';

enum UserRole {
  admin('Admin'),
  user('User');

  const UserRole(this.apiValue);

  final String apiValue;

  String get label {
    final s = lookupCoreLocalizations(deviceLocale());
    return this == UserRole.admin ? s.userRoleAdmin : s.userRoleUser;
  }

  static UserRole fromApi(String value) =>
      UserRole.values.firstWhere((r) => r.apiValue == value, orElse: () => UserRole.user);
}

class UserDto {
  const UserDto({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isActive,
    required this.hasPassword,
    required this.createdAt,
    this.lastLoginAt,
    this.notificationsEnabled = true,
    this.language,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['displayName'] as String,
    role: UserRole.fromApi(json['role'] as String),
    isActive: json['isActive'] as bool,
    hasPassword: json['hasPassword'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
    lastLoginAt: json['lastLoginAt'] == null ? null : DateTime.parse(json['lastLoginAt'] as String),
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    language: json['language'] as String?,
  );

  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final bool isActive;
  final bool hasPassword;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  final bool notificationsEnabled;

  final String? language;

  bool get isAdmin => role == UserRole.admin;

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'role': role.apiValue,
    'isActive': isActive,
    'hasPassword': hasPassword,
    'createdAt': createdAt.toIso8601String(),
    'lastLoginAt': lastLoginAt?.toIso8601String(),
    'notificationsEnabled': notificationsEnabled,
    'language': language,
  };

  UserDto copyWith({
    String? displayName,
    UserRole? role,
    bool? isActive,
    bool? notificationsEnabled,
  }) => UserDto(
    id: id,
    email: email,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    hasPassword: hasPassword,
    createdAt: createdAt,
    lastLoginAt: lastLoginAt,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    language: language,
  );
}
