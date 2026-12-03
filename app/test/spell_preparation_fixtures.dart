import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';

const prepareRoute = '/characters/ch1/prepare-spells';
const prepareTodo = 'todo-open-prepare-spells:ch1';

Map<String, dynamic> prepareCleric({bool pending = false, List<Map<String, dynamic>>? spells}) =>
    makeCharacterJson(
      status: 'Active',
      combat: makeCombatJson(),
      classes: [
        {'classIndex': 'cleric', 'className': 'Cleric', 'level': 1},
      ],
      spells: spells ?? const [],
      spellPreparationPending: pending,
      spellPreparationReason: pending ? 'LongRest' : null,
    );

Future<void> tapPrepare(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapPrepareKey(WidgetTester tester, String key) =>
    tapPrepare(tester, find.byKey(Key(key)));
Checkbox prepareBox(WidgetTester tester, String key) => tester.widget<Checkbox>(
  find.descendant(of: find.byKey(Key(key)), matching: find.byType(Checkbox)),
);

Future<({FakeCharactersRepository characters, FakeRealtimeHub hub, GoRouter router})> pumpPrepare(
  WidgetTester tester, {
  Map<String, dynamic>? character,
  Map<String, dynamic>? preparation,
  String location = '/campaigns/c1/player',
  FakeCatalogRepository? catalog,
  bool open = true,
}) async {
  final characters = FakeCharactersRepository(
    characters: [character ?? prepareCleric(pending: true)],
  );
  characters.preparations['ch1'] = preparation ?? makePreparationJson();
  final fakes = AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
    characters: characters,
    catalog: catalog,
  );
  final hub = FakeRealtimeHub();
  final router = await pumpRealApp(tester, location: location, fakes: fakes, realtime: hub);
  final todo = find.byKey(const Key(prepareTodo));
  if (open && todo.evaluate().isNotEmpty) await tapPrepare(tester, todo);
  return (characters: characters, hub: hub, router: router);
}
