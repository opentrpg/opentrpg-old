import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/update_ui_helpers.dart';
import 'update_fakes.dart';

void main() {
  testWidgets('con el aviso apagado no consulta GitHub al abrir', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(tester, updateOverrides(repository, prefs: await updatePrefs()));

    expect(repository.calls, 0);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });

  testWidgets('con el aviso encendido ofrece la versión nueva y la descarga', (tester) async {
    final opened = <Uri>[];
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(
      tester,
      updateOverrides(repository, prefs: await updatePrefs(autoCheck: true), opened: opened),
    );

    expect(find.byKey(const Key('update-dialog')), findsOneWidget);
    expect(find.text('Version 0.4.0 · 25,0 MB'), findsOneWidget);
    expect(find.text('Mejoras en el mapa.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('update-download')));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse(releaseApk)]);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });

  testWidgets('"Más tarde" cierra el aviso', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(
      tester,
      updateOverrides(repository, prefs: await updatePrefs(autoCheck: true)),
    );

    await tester.tap(find.byKey(const Key('update-later')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('update-dialog')), findsNothing);
    expect(find.byKey(const Key('app-nav-bar')), findsOneWidget);
  });

  testWidgets('sin archivo para la plataforma abre la página en GitHub', (tester) async {
    final opened = <Uri>[];
    final release = fakeRelease(downloadUrl: null);
    await updatePumpApp(
      tester,
      updateOverrides(
        FakeReleasesRepository(release),
        prefs: await updatePrefs(autoCheck: true),
        opened: opened,
      ),
    );

    await tester.tap(find.text('View on GitHub'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse(release.pageUrl)]);
  });
}
