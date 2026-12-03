import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/update_installer.dart';

import '../helpers/update_ui_helpers.dart';
import 'update_fakes.dart';

void main() {
  testWidgets('con "Instalar solas" la descarga arranca sola y ofrece reiniciar', (tester) async {
    final installer = FakeUpdateInstaller();
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(
      tester,
      updateOverrides(
        repository,
        prefs: await updatePrefs(autoCheck: true, autoInstall: true),
        installer: installer,
      ),
    );

    expect(installer.installed, ['0.4.0']);
    expect(find.byKey(const Key('update-ready')), findsOneWidget);
    await tester.tap(find.byKey(const Key('update-restart')));
    await tester.pumpAndSettle();
    expect(installer.restarts, 1);
  });

  testWidgets('donde se puede instalar, "Instalar" la baja; si falla lo dice', (tester) async {
    final installer = FakeUpdateInstaller(UpdateInstallOutcome.failed);
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(
      tester,
      updateOverrides(repository, prefs: await updatePrefs(autoCheck: true), installer: installer),
    );
    expect(installer.installed, isEmpty);
    await tester.tap(find.byKey(const Key('update-install')));
    await tester.pumpAndSettle();
    expect(installer.installed, ['0.4.0']);
    expect(find.byKey(const Key('update-failed')), findsOneWidget);
    expect(find.byKey(const Key('update-download')), findsOneWidget);
  });

  testWidgets('en Android el instalador del sistema toma el relevo', (tester) async {
    final installer = FakeUpdateInstaller(UpdateInstallOutcome.installerOpened);
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(
      tester,
      updateOverrides(
        repository,
        prefs: await updatePrefs(autoCheck: true, autoInstall: true),
        installer: installer,
      ),
    );

    expect(installer.installed, ['0.4.0']);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });
}
