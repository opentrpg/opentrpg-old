import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/features/admin/data/admin_users_repository.dart';
import 'package:opentrpg_core/features/admin/ui/admin_users_page.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'fakes.dart';

final adminUser = makeUser(
  id: 'admin',
  email: 'admin@example.com',
  displayName: 'Admin Demo',
  role: UserRole.admin,
);

Future<FakeAdminUsersRepository> pumpAdminPage(
  WidgetTester tester, {
  FakeFileTransfer? files,
  bool offline = false,
}) async {
  final repository = FakeAdminUsersRepository([
    adminUser,
    makeUser(id: 'u2', email: 'ana@example.com', displayName: 'Ana'),
  ]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(adminUser))),
        adminUsersRepositoryProvider.overrideWithValue(repository),
        fakeCampaignsOverride,
        ...?files?.overrides,
        if (offline) connectivityProvider.overrideWith(OfflineConnectivity.new),
      ],
      child: const MaterialApp(
        localizationsDelegates: CoreLocalizations.localizationsDelegates,
        home: AdminUsersPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Future<void> openNewUserDialog(WidgetTester tester) async {
  await tester.tap(find.text('New user'));
  await tester.pumpAndSettle();
}
