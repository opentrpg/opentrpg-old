import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/update_ui_helpers.dart';
import 'update_fakes.dart';

void main() {
  testWidgets('by default it checks the releases on opening and only offers the update', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = FakeReleasesRepository(fakeRelease());
    final prefs = await SharedPreferences.getInstance();
    await updatePumpApp(tester, updateOverrides(repository, prefs: prefs));

    expect(repository.calls, 1);
    expect(find.byKey(const Key('update-dialog')), findsOneWidget);
    expect(find.byKey(const Key('update-download')), findsOneWidget);
  });

  testWidgets('with the notice off it does not check GitHub on opening', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease());
    await updatePumpApp(tester, updateOverrides(repository, prefs: await updatePrefs()));

    expect(repository.calls, 0);
    expect(find.byKey(const Key('update-dialog')), findsNothing);
  });

  testWidgets('with the notice on it offers the new version and the download', (tester) async {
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

  testWidgets('"Later" closes the notice', (tester) async {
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

  testWidgets('without a file for the platform it opens the page on GitHub', (tester) async {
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
