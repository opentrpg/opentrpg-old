import 'dart:convert';
import 'dart:typed_data';

import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/features/admin/data/admin_users_repository.dart';
import 'package:opentrpg_core/features/admin/domain/paged_users.dart';
import 'package:opentrpg_core/features/admin/domain/user_import_report.dart';

import 'fakes_auth.dart';

class FakeAdminUsersRepository implements AdminUsersRepository {
  FakeAdminUsersRepository(this.users);

  final List<UserDto> users;
  Object? createError;
  final List<String> resent = [];

  @override
  Future<PagedUsers> list({String search = '', int page = 1, int pageSize = 50}) async {
    final q = search.toLowerCase();
    final items = users
        .where((u) => u.displayName.toLowerCase().contains(q) || u.email.contains(q))
        .toList();
    return PagedUsers(items: items, total: items.length, page: 1, pageSize: pageSize);
  }

  @override
  Future<UserDto> create({
    required String email,
    required String displayName,
    required UserRole role,
  }) async {
    if (createError != null) throw createError!;
    final user = makeUser(
      id: 'u${users.length + 1}',
      email: email,
      displayName: displayName,
      role: role,
      hasPassword: false,
    );
    users.add(user);
    return user;
  }

  @override
  Future<UserDto> update(String id, {String? displayName, UserRole? role, bool? isActive}) async {
    final index = users.indexWhere((u) => u.id == id);
    users[index] = users[index].copyWith(displayName: displayName, role: role, isActive: isActive);
    return users[index];
  }

  @override
  Future<void> resendSetupEmail(String id) async => resent.add(id);

  final List<String?> exportedCampaignIds = [];
  final List<({bool dryRun, bool sendEmails})> imports = [];

  UserImportReport importReport = const UserImportReport(
    dryRun: true,
    create: [],
    skip: [],
    invalid: [],
  );

  @override
  Future<Uint8List> exportUsers({String? campaignId}) async {
    exportedCampaignIds.add(campaignId);
    return Uint8List.fromList(utf8.encode('{"format":"opentrpg-users","version":1,"users":[]}'));
  }

  @override
  Future<UserImportReport> importUsers(
    Uint8List content, {
    required bool dryRun,
    bool sendEmails = true,
  }) async {
    imports.add((dryRun: dryRun, sendEmails: sendEmails));
    final report = importReport;
    if (!dryRun) {
      for (final user in report.create) {
        users.add(
          makeUser(
            id: 'u${users.length + 1}',
            email: user.email,
            displayName: user.displayName,
            hasPassword: false,
          ),
        );
      }
    }
    return UserImportReport(
      dryRun: dryRun,
      create: report.create,
      skip: report.skip,
      invalid: report.invalid,
      emailsSent: dryRun || !sendEmails ? 0 : report.create.length,
    );
  }
}
