import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';

Future<void> motionTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> motionTapKey(WidgetTester tester, String key) =>
    motionTap(tester, find.byKey(Key(key)));

Future<bool> motionSeenWithin(WidgetTester tester, Finder finder, {int frames = 30}) async {
  for (var i = 0; i < frames; i++) {
    if (finder.evaluate().isNotEmpty) return true;
    await tester.pump();
  }
  return finder.evaluate().isNotEmpty;
}

Future<({AppFakes fakes, FakeCharactersRepository characters, FakeRealtimeHub hub})>
motionPumpPlayer(
  WidgetTester tester, {
  Map<String, dynamic>? character,
  FakeMessagesRepository? messages,
  String location = '/campaigns/c1/player',
  FakeCharactersRepository Function(Map<String, dynamic> character)? repository,
}) async {
  final json = character ?? makeCharacterJson(status: 'Active', combat: makeCombatJson());
  final characters = repository?.call(json) ?? FakeCharactersRepository(characters: [json]);
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
    characters: characters,
    messages: messages,
  );
  final hub = FakeRealtimeHub();
  await pumpRealApp(tester, location: location, fakes: fakes, realtime: hub);
  return (fakes: fakes, characters: characters, hub: hub);
}

Future<void> motionDamage(WidgetTester tester, int amount, {String button = 'hp-minus'}) async {
  await openHpSheet(tester);
  await tester.enterText(find.byKey(const Key('hp-amount')), '$amount');
  await tester.tap(find.byKey(Key(button)));
  await tester.pumpAndSettle();
}

Widget motionHarness(Widget child, {bool reduced = false}) => ProviderScope(
  child: MaterialApp(
    theme: AppTheme.dark(),
    home: MotionScope(
      reduced: reduced,
      child: Scaffold(body: child),
    ),
  ),
);

double motionShakeOffset(WidgetTester tester) {
  final transform = tester.widget<Transform>(
    find.descendant(of: find.byKey(const Key('hp-shake')), matching: find.byType(Transform)).first,
  );
  return transform.transform.getTranslation().x;
}
