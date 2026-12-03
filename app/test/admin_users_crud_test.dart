import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';

import 'helpers/admin_users_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('lists the users', (tester) async {
    await pumpAdminPage(tester);

    expect(find.text('Admin Demo'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('the admin creates a user and it appears in the list', (tester) async {
    final repository = await pumpAdminPage(tester);

    await openNewUserDialog(tester);
    await tester.enterText(find.byKey(const Key('new-user-email')), 'beto@example.com');
    await tester.enterText(find.byKey(const Key('new-user-name')), 'Beto');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Beto'), findsOneWidget);
    expect(find.textContaining('Pending setup'), findsOneWidget);
    expect(find.text('User created. The setup email has been sent.'), findsOneWidget);
    expect(repository.users, hasLength(3));
  });

  testWidgets('a 409 shows that the email already exists', (tester) async {
    final repository = await pumpAdminPage(tester);
    repository.createError = dioError(409);

    await openNewUserDialog(tester);
    await tester.enterText(find.byKey(const Key('new-user-email')), 'ana@example.com');
    await tester.enterText(find.byKey(const Key('new-user-name')), 'Otra Ana');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('A user with that email already exists.'), findsOneWidget);
    expect(find.text('Otra Ana'), findsNothing);
  });

  testWidgets('the dialog validates the fields', (tester) async {
    await pumpAdminPage(tester);

    await openNewUserDialog(tester);
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter a name'), findsOneWidget);
  });

  testWidgets('deactivates a user from the menu', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-u2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate'));
    await tester.pumpAndSettle();

    expect(repository.users[1].isActive, isFalse);
    expect(find.text('User deactivated.'), findsOneWidget);
  });

  testWidgets('changes the role of a user', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-u2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administrator'));
    await tester.pumpAndSettle();

    expect(repository.users[1].role, UserRole.admin);
  });

  testWidgets('resends the sign-up email', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-u2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resend setup email'));
    await tester.pumpAndSettle();

    expect(repository.resent, ['u2']);
  });

  testWidgets('the admin cannot deactivate themselves from the menu', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-admin')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deactivate'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(repository.users[0].isActive, isTrue);
  });

  testWidgets('the search filters the list', (tester) async {
    await pumpAdminPage(tester);

    await tester.enterText(find.byKey(const Key('admin-search')), 'ana');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Admin Demo'), findsNothing);
  });
}
