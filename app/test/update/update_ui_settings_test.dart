import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/auto_update_check.dart';

import '../helpers/fakes.dart';
import '../helpers/update_ui_helpers.dart';
import 'update_fakes.dart';

void main() {
  testWidgets('turning on "Install updates automatically" also turns on the notice', (
    tester,
  ) async {
    final prefs = await updatePrefs();
    await updatePumpApp(tester, updateOverrides(FakeReleasesRepository(), prefs: prefs));
    await updateOpenProfile(tester);
    await updateTapTile(tester, 'home-auto-install-updates');

    expect(prefs.getBool(AutoUpdateInstall.key), isTrue);
    expect(prefs.getBool(AutoUpdateCheck.key), isTrue);
  });

  testWidgets('the profile switch turns the notice on', (tester) async {
    final prefs = await updatePrefs();
    await updatePumpApp(tester, updateOverrides(FakeReleasesRepository(), prefs: prefs));
    await updateOpenProfile(tester);

    await updateTapTile(tester, 'home-auto-updates');
    expect(prefs.getBool(AutoUpdateCheck.key), isTrue);
  });

  testWidgets('"Check for updates" checks right away', (tester) async {
    final repository = FakeReleasesRepository(fakeRelease(version: '0.3.0'));
    await updatePumpApp(tester, updateOverrides(repository, prefs: await updatePrefs()));
    await updateOpenProfile(tester);

    await updateTapTile(tester, 'home-check-updates');
    expect(repository.calls, 1);
    expect(find.text('You have the latest version.'), findsOneWidget);

    repository.release = fakeRelease();
    await updateTapTile(tester, 'home-check-updates');
    expect(find.byKey(const Key('update-dialog')), findsOneWidget);
  });

  testWidgets('offline it warns that it could not check GitHub', (tester) async {
    final repository = FakeReleasesRepository()..error = dioError(null);
    await updatePumpApp(tester, updateOverrides(repository, prefs: await updatePrefs()));
    await updateOpenProfile(tester);

    await updateTapTile(tester, 'home-check-updates');
    expect(find.text('Could not reach GitHub.'), findsOneWidget);
  });
}
