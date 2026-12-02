import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg/app.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/update/auto_update_check.dart';
import 'package:opentrpg_core/core/update/update_installer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';
import '../helpers/session_fakes.dart';
import 'update_fakes.dart';

Future<SharedPreferences> _prefs({bool autoCheck = false, bool autoInstall = false}) async {
  SharedPreferences.setMockInitialValues({
    if (autoCheck) AutoUpdateCheck.key: true,
    if (autoInstall) AutoUpdateInstall.key: true,
  });
  return SharedPreferences.getInstance();
}

Future<void> _pumpApp(WidgetTester tester, List<Override> overrides) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides,
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        fakeCampaignsOverride,
        fakeServerInfoOverride,
        sessionsOverride(FakeSessionsRepository()),
      ],
      child: const OpenTrpgApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('nav-profile')));
  await tester.pumpAndSettle();
}

Future<void> _tapTile(WidgetTester tester, String key) async {
  // The settings list builds its rows as they scroll in.
  await tester.scrollUntilVisible(find.byKey(Key(key)), 200, scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('con el aviso apagado no consulta GitHub al abrir', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease());
    await _pumpApp(tester, updateOverrides(repository, prefs: await _prefs()));

    expect(repository.calls, 0);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });

  testWidgets('con el aviso encendido ofrece la versión nueva y la descarga', (tester) async {
    final opened = <Uri>[];
    final repository = FakeReleasesRepository(fakeRelease());
    await _pumpApp(
      tester,
      updateOverrides(repository, prefs: await _prefs(autoCheck: true), opened: opened),
    );

    expect(find.byKey(const Key('update-dialog')), findsOneWidget);
    expect(find.text('Versión 0.4.0 · 25,0 MB'), findsOneWidget);
    expect(find.text('Mejoras en el mapa.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('update-download')));
    await tester.pumpAndSettle();

    expect(opened, [Uri.parse(releaseApk)]);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });

  testWidgets('con "Instalar solas" la descarga arranca sola y ofrece reiniciar', (tester) async {
    final installer = FakeUpdateInstaller();
    final repository = FakeReleasesRepository(fakeRelease());
    await _pumpApp(
      tester,
      updateOverrides(
        repository,
        prefs: await _prefs(autoCheck: true, autoInstall: true),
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
    await _pumpApp(
      tester,
      updateOverrides(repository, prefs: await _prefs(autoCheck: true), installer: installer),
    );

    // Without "Instalar solas" it waits for the tap.
    expect(installer.installed, isEmpty);
    await tester.tap(find.byKey(const Key('update-install')));
    await tester.pumpAndSettle();
    expect(installer.installed, ['0.4.0']);
    expect(find.byKey(const Key('update-failed')), findsOneWidget);
    // The browser stays as the way out.
    expect(find.byKey(const Key('update-download')), findsOneWidget);
  });

  testWidgets('en Android el instalador del sistema toma el relevo', (tester) async {
    final installer = FakeUpdateInstaller(UpdateInstallOutcome.installerOpened);
    final repository = FakeReleasesRepository(fakeRelease());
    await _pumpApp(
      tester,
      updateOverrides(
        repository,
        prefs: await _prefs(autoCheck: true, autoInstall: true),
        installer: installer,
      ),
    );

    expect(installer.installed, ['0.4.0']);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });

  testWidgets('encender "Instalar solas" enciende también el aviso', (tester) async {
    final prefs = await _prefs();
    await _pumpApp(tester, updateOverrides(FakeReleasesRepository(), prefs: prefs));
    await _openProfile(tester);
    await _tapTile(tester, 'home-auto-install-updates');

    expect(prefs.getBool(AutoUpdateInstall.key), isTrue);
    expect(prefs.getBool(AutoUpdateCheck.key), isTrue);
  });

  testWidgets('"Más tarde" cierra el aviso', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease());
    await _pumpApp(tester, updateOverrides(repository, prefs: await _prefs(autoCheck: true)));

    await tester.tap(find.byKey(const Key('update-later')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('update-dialog')), findsNothing);
    expect(find.byKey(const Key('app-nav-bar')), findsOneWidget);
  });

  testWidgets('sin archivo para la plataforma abre la página en GitHub', (tester) async {
    final opened = <Uri>[];
    final release = fakeRelease(downloadUrl: null);
    await _pumpApp(
      tester,
      updateOverrides(
        FakeReleasesRepository(release),
        prefs: await _prefs(autoCheck: true),
        opened: opened,
      ),
    );

    await tester.tap(find.text('Ver en GitHub'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse(release.pageUrl)]);
  });

  testWidgets('el interruptor del perfil enciende el aviso', (tester) async {
    final prefs = await _prefs();
    await _pumpApp(tester, updateOverrides(FakeReleasesRepository(), prefs: prefs));
    await _openProfile(tester);

    await _tapTile(tester, 'home-auto-updates');
    expect(prefs.getBool(AutoUpdateCheck.key), isTrue);
  });

  testWidgets('"Buscar actualizaciones" consulta en el momento', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease(version: '0.3.0'));
    await _pumpApp(tester, updateOverrides(repository, prefs: await _prefs()));
    await _openProfile(tester);

    await _tapTile(tester, 'home-check-updates');
    expect(repository.calls, 1);
    expect(find.text('Tienes la última versión.'), findsOneWidget);

    repository.release = fakeRelease();
    await _tapTile(tester, 'home-check-updates');
    expect(find.byKey(const Key('update-dialog')), findsOneWidget);
  });

  testWidgets('sin red avisa que no pudo consultar GitHub', (tester) async {
    final repository = FakeReleasesRepository()..error = dioError(null);
    await _pumpApp(tester, updateOverrides(repository, prefs: await _prefs()));
    await _openProfile(tester);

    await _tapTile(tester, 'home-check-updates');
    expect(find.text('No se pudo consultar GitHub.'), findsOneWidget);
  });
}
