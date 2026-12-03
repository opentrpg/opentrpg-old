import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'characters_fixtures.dart';
import 'helpers/character_fakes.dart';

List<Map<String, dynamic>> _table() => [
  makeCharacterJson(id: 'mine1', name: 'Mirela', status: 'Active'),
  makeCharacterJson(id: 'mine2', name: 'Teodric'),
  makeCharacterJson(
    id: 'other1',
    name: 'Ortiga',
    ownerUserId: 'p2',
    ownerDisplayName: 'Caro',
    status: 'Active',
  ),
  makeCharacterJson(id: 'draft2', name: 'Borrador', ownerUserId: 'p2', ownerDisplayName: 'Caro'),
  makeCharacterJson(id: 'npc1', name: 'Guardia', ownerUserId: null, status: 'Active'),
];

double _top(WidgetTester tester, String key) => tester.getTopLeft(find.byKey(Key(key))).dy;

void main() {
  testWidgets('a player sees their characters first and then the rest of the party', (
    tester,
  ) async {
    await pumpCharactersApp(
      tester,
      characters: FakeCharactersRepository(characters: _table()),
      location: '/campaigns/c1/characters',
    );

    expect(find.text('YOUR CHARACTERS'), findsOneWidget);
    expect(find.text('THE PARTY'), findsOneWidget);
    expect(_top(tester, 'characters-mine'), lessThan(_top(tester, 'character-mine1')));
    expect(_top(tester, 'character-mine2'), lessThan(_top(tester, 'characters-party')));
    expect(_top(tester, 'characters-party'), lessThan(_top(tester, 'character-other1')));
    expect(find.text('HP 20 / 28'), findsNWidgets(2));
    expect(find.text('Player: Caro'), findsOneWidget);
    expect(find.text('Human · Fighter 3 · Level 3'), findsNWidgets(3));
    expect(find.byKey(const Key('character-draft2')), findsNothing);
    expect(find.byKey(const Key('character-npc1')), findsNothing);
    expect(find.text('NPCS'), findsNothing);
  });

  testWidgets('the DM sees the player characters first and the NPCs in their own section', (
    tester,
  ) async {
    await pumpCharactersApp(
      tester,
      characters: FakeCharactersRepository(isDm: true, characters: _table().reversed.toList()),
      location: '/campaigns/c1/characters',
      role: CampaignRole.dm,
    );

    expect(find.text('YOUR CHARACTERS'), findsNothing);
    expect(find.text('THE PARTY'), findsNothing);
    expect(_top(tester, 'character-other1'), lessThan(_top(tester, 'characters-npcs')));
    expect(_top(tester, 'characters-npcs'), lessThan(_top(tester, 'character-npc1')));
  });
}
