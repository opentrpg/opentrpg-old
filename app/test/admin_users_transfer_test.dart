import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/admin/domain/user_import_report.dart';

import 'helpers/admin_users_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('exportar e importar usuarios', () {
    testWidgets('exporta los usuarios y guarda el JSON', (tester) async {
      final files = FakeFileTransfer();
      final repository = await pumpAdminPage(tester, files: files);

      await tester.tap(find.byKey(const Key('admin-export-users')));
      await tester.pumpAndSettle();
      expect(find.text('All users'), findsOneWidget);
      await tester.tap(find.byKey(const Key('export-users-submit')));
      await tester.pumpAndSettle();

      expect(repository.exportedCampaignIds, [null]);
      expect(files.saved.single.fileName, startsWith('opentrpg-users-'));
      expect(find.text('Users exported.'), findsOneWidget);
    });

    testWidgets(
      'la vista previa muestra a quién crea, a quién omite y qué rechaza, y luego importa',
      (tester) async {
        final files = FakeFileTransfer(picked: (path: '/tmp/usuarios.json', name: 'usuarios.json'));
        final repository = await pumpAdminPage(tester, files: files);
        repository.importReport = const UserImportReport(
          dryRun: true,
          create: [
            UserImportCreate(
              email: 'nueva@example.com',
              displayName: 'Nueva',
              role: 'User',
              isActive: true,
            ),
          ],
          skip: [
            UserImportIssue(
              email: 'ana@example.com',
              reason: 'Ya existe un usuario con ese correo; no se modifica.',
            ),
          ],
          invalid: [
            UserImportIssue(email: 'mal', reason: 'El correo electrónico no es válido.', index: 2),
          ],
        );

        await tester.tap(find.byKey(const Key('admin-import-users')));
        await tester.pumpAndSettle();

        expect(files.pickedExtensions.single, ['json']);
        expect(find.text('To be created (1)'), findsOneWidget);
        expect(find.text('Skipped (1)'), findsOneWidget);
        expect(find.text('Invalid (1)'), findsOneWidget);
        expect(find.text('Ya existe un usuario con ese correo; no se modifica.'), findsOneWidget);
        expect(find.text('El correo electrónico no es válido.'), findsOneWidget);
        expect(repository.imports.single.dryRun, isTrue);

        await tester.tap(find.byKey(const Key('import-users-send-emails')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('import-users-confirm')));
        await tester.pumpAndSettle();

        expect(repository.imports.last, (dryRun: false, sendEmails: false));
        expect(find.text('Nueva'), findsOneWidget);
        expect(find.text('1 user created.'), findsOneWidget);
      },
    );

    testWidgets('cancelar la vista previa no importa nada', (tester) async {
      final files = FakeFileTransfer(picked: (path: '/tmp/usuarios.json', name: 'usuarios.json'));
      final repository = await pumpAdminPage(tester, files: files);

      await tester.tap(find.byKey(const Key('admin-import-users')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repository.imports.map((i) => i.dryRun), [true]);
    });

    testWidgets('sin conexión exportar e importar están deshabilitados', (tester) async {
      final files = FakeFileTransfer(picked: (path: '/tmp/usuarios.json', name: 'usuarios.json'));
      final repository = await pumpAdminPage(tester, files: files, offline: true);

      final export = tester.widget<IconButton>(find.byKey(const Key('admin-export-users')));
      final import = tester.widget<IconButton>(find.byKey(const Key('admin-import-users')));
      expect(export.onPressed, isNull);
      expect(import.onPressed, isNull);
      expect(export.tooltip, 'You need a connection');

      await tester.tap(find.byKey(const Key('admin-import-users')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(repository.imports, isEmpty);
    });
  });
}
