import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg/app.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/update/auto_update_check.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';
import 'session_fakes.dart';

Future<SharedPreferences> updatePrefs({bool autoCheck = false, bool autoInstall = false}) async {
  SharedPreferences.setMockInitialValues({
    if (autoCheck) AutoUpdateCheck.key: true,
    if (autoInstall) AutoUpdateInstall.key: true,
  });
  return SharedPreferences.getInstance();
}

Future<void> updatePumpApp(WidgetTester tester, List<Override> overrides) async {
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

Future<void> updateOpenProfile(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('nav-profile')));
  await tester.pumpAndSettle();
}

Future<void> updateTapTile(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(
    find.byKey(Key(key)),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}
