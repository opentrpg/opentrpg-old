/// A user that the import creates (or would create in a dry run).
class UserImportCreate {
  const UserImportCreate({
    required this.email,
    required this.displayName,
    required this.role,
    required this.isActive,
  });

  factory UserImportCreate.fromJson(Map<String, dynamic> json) => UserImportCreate(
    email: json['email'] as String? ?? '',
    displayName: json['displayName'] as String? ?? '',
    role: json['role'] as String? ?? 'User',
    isActive: json['isActive'] as bool? ?? true,
  );

  final String email;
  final String displayName;
  final String role;
  final bool isActive;
}

/// A user the import leaves alone (its email exists or is repeated), or an
/// entry it rejects, with the reason in Spanish.
class UserImportIssue {
  const UserImportIssue({required this.email, required this.reason, this.index});

  factory UserImportIssue.fromJson(Map<String, dynamic> json) => UserImportIssue(
    email: json['email'] as String?,
    reason: json['reason'] as String? ?? '',
    index: (json['index'] as num?)?.toInt(),
  );

  final String? email;
  final String reason;

  /// Position of the entry in the file (rejected entries only).
  final int? index;

  /// What identifies the entry in the preview.
  String get label => email ?? (index == null ? 'Entrada' : 'Entrada ${index! + 1}');
}

/// Report of `POST /api/v1/admin/users/import`.
class UserImportReport {
  const UserImportReport({
    required this.dryRun,
    required this.create,
    required this.skip,
    required this.invalid,
    this.emailsSent = 0,
    this.emailsFailed = 0,
  });

  factory UserImportReport.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) => [
      for (final item in json[key] as List<dynamic>? ?? const [])
        if (item is Map) Map<String, dynamic>.from(item),
    ];
    return UserImportReport(
      dryRun: json['dryRun'] as bool? ?? false,
      create: list('create').map(UserImportCreate.fromJson).toList(),
      skip: list('skip').map(UserImportIssue.fromJson).toList(),
      invalid: list('invalid').map(UserImportIssue.fromJson).toList(),
      emailsSent: (json['emailsSent'] as num?)?.toInt() ?? 0,
      emailsFailed: (json['emailsFailed'] as num?)?.toInt() ?? 0,
    );
  }

  final bool dryRun;
  final List<UserImportCreate> create;
  final List<UserImportIssue> skip;
  final List<UserImportIssue> invalid;
  final int emailsSent;
  final int emailsFailed;
}
