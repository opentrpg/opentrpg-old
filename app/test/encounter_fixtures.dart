import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_repository.dart';

import 'helpers/app_pump.dart';
import 'helpers/encounter_fakes.dart';

const wideScreen = Size(1400, 900);

Future<FakeEncounterRepository> pumpEncounter(
  WidgetTester tester, {
  FakeEncounterRepository? encounter,
  Size size = wideScreen,
  AppFakes? fakes,
}) async {
  final repository =
      encounter ??
      FakeEncounterRepository(
        combatants: [
          makeCreatureCombatant(
            id: 'jefe',
            name: 'Jefe goblin',
            initiative: 17,
            hitPointsMax: 21,
            hitPointsCurrent: 14,
          ),
          makeCreatureCombatant(
            id: 'lobo',
            name: 'Lobo',
            index: 'wolf',
            initiative: 12,
            hitPointsMax: 11,
            hitPointsCurrent: 4,
          ),
        ],
      );
  await pumpRealApp(
    tester,
    location: '/campaigns/c1/encounter',
    size: size,
    fakes: fakes,
    overrides: [encounterRepositoryProvider.overrideWithValue(repository)],
  );
  return repository;
}

String? filterCount(String segment) {
  final texts = find.descendant(
    of: find.byKey(Key('attitude-filter-$segment')),
    matching: find.byType(Text),
  );
  return (texts.evaluate().first.widget as Text).data;
}
