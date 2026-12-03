import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/characters/models.dart' as core;
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/core/systems/roll_context.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_core/core/systems/unsupported_system_ui.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/dnd5e_events.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

class _Always implements Random {
  _Always(this.face);

  final int face;

  @override
  int nextInt(int max) => (face - 1).clamp(0, max - 1);

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

void main() {
  group('character model split', () {
    test('CharacterDetail.fromJson keeps the JSON in raw', () {
      final json = makeCharacterJson(name: 'Brenna', pendingLevelUpTo: 4);
      final detail = core.CharacterDetail.fromJson(json);
      expect(detail.name, 'Brenna');
      expect(detail.money, 1550);
      expect(detail.raw, json);
      expect(detail.raw['sheet'], json['sheet']);
    });

    test('Dnd5eCharacter.fromDetail reproduces the sheet and is cached', () {
      final detail = core.CharacterDetail.fromJson(makeCharacterJson(pendingLevelUpTo: 4));
      final dnd5e = Dnd5eCharacter.fromDetail(detail);
      expect(identical(dnd5e, Dnd5eCharacter.fromDetail(detail)), isTrue);
      expect(dnd5e.raceName, 'Human');
      expect(dnd5e.totalLevel, 3);
      expect(dnd5e.hitPointsCurrent, 20);
      expect(dnd5e.inspiration, isTrue);
      expect(dnd5e.pendingLevelUpTo, 4);
      expect(dnd5e.sheet.armorClass, 17);
      expect(dnd5e.sheet.hitPointsMax, 28);
      expect(detail.sheet.armorClass, 17);
      expect(detail.classes.single.classIndex, 'fighter');
    });

    test('the roster line comes from the summary', () {
      final summary = core.CharacterSummary.fromJson({
        'id': 'ch1',
        'campaignId': 'c1',
        'name': 'Thorin',
        'status': 'Active',
        'raceName': 'Dwarf',
        'classes': [
          {'classIndex': 'fighter', 'className': 'Fighter', 'level': 3},
        ],
      });
      expect(const Dnd5eUi().rosterSubtitle(summary), 'Dwarf · Fighter 3 · Level 3');
    });
  });

  group('system registry', () {
    test('resolves the registered system or UnsupportedSystemUi', () {
      final container = ProviderContainer(
        overrides: [
          gameSystemsProvider.overrideWithValue(const [Dnd5eUi()]),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(gameSystemUiProvider('dnd5e')), isA<Dnd5eUi>());
      final other = container.read(gameSystemUiProvider('pathfinder2e'));
      expect(other, isA<UnsupportedSystemUi>());
      expect(
        (other as UnsupportedSystemUi).notice,
        'This app does not include the system pathfinder2e.',
      );
      expect(container.read(defaultGameSystemUiProvider), isA<Dnd5eUi>());
    });

    test('with no registered systems the default system is unsupported', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(defaultGameSystemUiProvider), isA<UnsupportedSystemUi>());
    });

    testWidgets('UnsupportedSystemUi shows the notice on the sheet', (tester) async {
      const system = UnsupportedSystemUi('pathfinder2e');
      final character = core.CharacterDetail.fromJson(makeCharacterJson());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => system.combatView(context, character, canEdit: true),
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('unsupported-system')), findsOneWidget);
      expect(find.text('This app does not include the system pathfinder2e.'), findsOneWidget);
      expect(system.detailTabs(character, canEdit: true), hasLength(1));
      expect(system.routes(GlobalKey<NavigatorState>()), isEmpty);
    });

    testWidgets('the sheet of a campaign of another system shows the notice', (tester) async {
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player, systemId: 'otro')],
          ),
          characters: FakeCharactersRepository(
            characters: [makeCharacterJson(status: 'Active', ownerUserId: 'u1')],
          ),
        ),
      );
      expect(find.byKey(const Key('unsupported-system')), findsWidgets);
      expect(find.text('This app does not include the system otro.'), findsWidgets);
      expect(find.text('Thorin'), findsWidgets);
    });
  });

  group('Dnd5eUi', () {
    const ui = Dnd5eUi();

    test('classifies natural rolls', () {
      DiceResult roll(int value) => DiceExpression.parse('1d20').roll(_Always(value));
      expect(ui.rollOutcome(roll(20), const RollContext())?.key, 'critical');
      expect(ui.rollOutcome(roll(1), const RollContext())?.key, 'fumble');
      expect(ui.rollOutcome(roll(10), const RollContext()), isNull);
    });

    test('the detail tabs keep their ids and labels', () {
      final character = core.CharacterDetail.fromJson(makeCharacterJson());
      final tabs = ui.detailTabs(character, canEdit: true);
      expect([for (final t in tabs) t.id], ['summary', 'skills', 'traits', 'spells']);
      expect([for (final t in tabs) t.label], ['Summary', 'Skills', 'Traits', 'Spells']);
      expect(tabs.first.tabKey, const Key('tab-summary'));
    });

    test('the breakdown icon comes from the class', () {
      expect(
        ui.breakdownIcon(const BreakdownPart(source: 'class', label: 'Guerrero', value: 2)),
        isNotNull,
      );
      expect(
        ui.breakdownIcon(const BreakdownPart(source: 'item', label: 'Anillo', value: 1)),
        isNull,
      );
    });

    test('rebuilds the 5e realtime events', () {
      final event = CampaignEvent.fromJson({'type': 'party.rest', 'campaignId': 'c1'});
      expect(event, isA<UnknownCampaignEvent>());
      expect(dnd5eEventOf(event), isA<PartyRest>());
    });
  });
}
