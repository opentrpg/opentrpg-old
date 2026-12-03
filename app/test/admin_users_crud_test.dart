import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';

import 'helpers/admin_users_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('lista los usuarios', (tester) async {
    await pumpAdminPage(tester);

    expect(find.text('Admin Demo'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('el admin crea un usuario y aparece en la lista', (tester) async {
    final repository = await pumpAdminPage(tester);

    await openNewUserDialog(tester);
    await tester.enterText(find.byKey(const Key('new-user-email')), 'beto@example.com');
    await tester.enterText(find.byKey(const Key('new-user-name')), 'Beto');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Beto'), findsOneWidget);
    expect(find.textContaining('Pendiente de alta'), findsOneWidget);
    expect(find.text('Usuario creado. Se ha enviado el correo de alta.'), findsOneWidget);
    expect(repository.users, hasLength(3));
  });

  testWidgets('un 409 muestra que el correo ya existe', (tester) async {
    final repository = await pumpAdminPage(tester);
    repository.createError = dioError(409);

    await openNewUserDialog(tester);
    await tester.enterText(find.byKey(const Key('new-user-email')), 'ana@example.com');
    await tester.enterText(find.byKey(const Key('new-user-name')), 'Otra Ana');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Ya existe un usuario con ese correo.'), findsOneWidget);
    expect(find.text('Otra Ana'), findsNothing);
  });

  testWidgets('el diálogo valida los campos', (tester) async {
    await pumpAdminPage(tester);

    await openNewUserDialog(tester);
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter a name'), findsOneWidget);
  });

  testWidgets('desactiva un usuario desde el menú', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-u2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desactivar'));
    await tester.pumpAndSettle();

    expect(repository.users[1].isActive, isFalse);
    expect(find.text('Usuario desactivado.'), findsOneWidget);
  });

  testWidgets('cambia el rol de un usuario', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-u2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cambiar rol'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Administrator'));
    await tester.pumpAndSettle();

    expect(repository.users[1].role, UserRole.admin);
  });

  testWidgets('reenvía el correo de alta', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-u2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reenviar correo de alta'));
    await tester.pumpAndSettle();

    expect(repository.resent, ['u2']);
  });

  testWidgets('el propio admin no puede desactivarse desde el menú', (tester) async {
    final repository = await pumpAdminPage(tester);

    await tester.tap(find.byKey(const Key('user-menu-admin')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desactivar'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(repository.users[0].isActive, isTrue);
  });

  testWidgets('la búsqueda filtra la lista', (tester) async {
    await pumpAdminPage(tester);

    await tester.enterText(find.byKey(const Key('admin-search')), 'ana');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Admin Demo'), findsNothing);
  });
}
