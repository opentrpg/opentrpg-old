import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('the owner in draft sees send to DM while a player does not see activate', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.text('Editar hoja'), findsOneWidget);
      expect(find.text('Enviar al DM'), findsOneWidget);
      expect(find.text('Activar'), findsNothing);

      await tester.tap(find.byKey(const Key('character-submit')));
      await tester.pumpAndSettle();
      expect(repository.submitted, ['ch1']);
      expect(find.text('Enviado al DM para aprobación'), findsOneWidget);
      expect(find.text('Enviar al DM'), findsNothing);
      expect(find.text('1 solicitud pendiente'), findsOneWidget);
    });

    testWidgets('a player with an active character sees neither activate nor send', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active')],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.text('Editar hoja'), findsOneWidget);
      expect(find.text('Activar'), findsNothing);
      expect(find.text('Enviar al DM'), findsNothing);
      expect(find.byKey(const Key('character-menu')), findsNothing);
    });

    testWidgets('the DM activates a draft character', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        characters: [makeCharacterJson(ownerUserId: 'p2')],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/characters/ch1',
        role: CampaignRole.dm,
      );

      expect(find.text('Activar'), findsOneWidget);
      expect(find.text('Enviar al DM'), findsNothing);
      await tester.tap(find.byKey(const Key('character-activate')));
      await tester.pumpAndSettle();

      expect(repository.activated, ['ch1']);
      expect(find.text('Personaje activado.'), findsOneWidget);
      expect(find.text('Activar'), findsNothing);
      expect(find.text('Active'), findsOneWidget);
    });

    testWidgets('deleting asks for confirmation', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await tester.tap(find.byKey(const Key('character-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();

      expect(repository.deleted, ['ch1']);
      expect(find.text('Personaje eliminado.'), findsOneWidget);
    });

    testWidgets('a 403 is shown in Spanish with retry', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()])
        ..error = dioError(403);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(
        find.text('You do not have permission to do that with this character.'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });

  group('skills tab (phase 28)', () {
    FakeCharactersRepository repo() {
      final json = makeCharacterJson();
      final sheet = json['sheet'] as Map<String, dynamic>;
      Map<String, dynamic> skill(String index, String name, String ability, int value) => {
        'index': index,
        'name': name,
        'ability': ability,
        'value': value,
        'proficient': false,
        'expertise': false,
      };
      sheet['skills'] = [
        ...(sheet['skills'] as List),
        skill('acrobatics', 'Acrobatics', 'dex', 2),
        skill('arcana', 'Arcana', 'int', 0),
        skill('insight', 'Insight', 'wis', 1),
        skill('persuasion', 'Persuasion', 'cha', -1),
      ];
      return FakeCharactersRepository(characters: [json]);
    }

    testWidgets('groups by ability in sheet order, without Constitution', (tester) async {
      await pumpCharactersApp(tester, characters: repo(), location: '/characters/ch1');
      await openDetailTab(tester, 'tab-skills');

      expect(find.byKey(const Key('skills-hint')), findsOneWidget);
      const groups = ['str', 'dex', 'int', 'wis', 'cha'];
      for (final g in groups) {
        expect(find.byKey(Key('skills-group-$g')), findsOneWidget, reason: g);
      }
      expect(find.byKey(const Key('skills-group-con')), findsNothing);
      expect(find.text('Strength +3'), findsOneWidget);
      double top(String key) => tester.getTopLeft(find.byKey(Key(key))).dy;
      for (var i = 1; i < groups.length; i++) {
        expect(top('skills-group-${groups[i]}'), greaterThan(top('skills-group-${groups[i - 1]}')));
      }
      expect(top('skill-acrobatics'), lessThan(top('skill-stealth')));
      expect(top('skill-stealth'), greaterThan(top('skills-group-dex')));
      expect(top('skill-stealth'), lessThan(top('skills-group-int')));
      expect(
        find.descendant(
          of: find.byKey(const Key('skill-athletics')),
          matching: find.text('Competente'),
        ),
        findsOneWidget,
      );
      expect(tester.widget<ListTile>(find.byKey(const Key('skill-stealth'))).subtitle, isNull);
    });

    testWidgets('tapping rolls and long press asks for advantage or disadvantage', (tester) async {
      await pumpCharactersApp(tester, characters: repo(), location: '/characters/ch1');
      await openDetailTab(tester, 'tab-skills');

      await tapAndSettle(tester, find.byKey(const Key('skill-athletics')));
      expect(find.text('1d20+5'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.longPress(find.byKey(const Key('skill-stealth')));
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.byKey(const Key('mode-disadvantage')));
      expect(find.text('dis+2'), findsOneWidget);
    });

    testWidgets('combat no longer has skills', (tester) async {
      await pumpCharactersApp(tester, characters: repo(), location: '/characters/ch1');
      await tapAndSettle(tester, find.byKey(const Key('tab-combat')));
      await tapAndSettle(tester, find.byKey(const Key('combat-tab-status')));
      expect(find.byKey(const Key('combat-stats-grid')), findsOneWidget);
      expect(find.byKey(const Key('quick-skills')), findsNothing);
      expect(find.byKey(const Key('all-skills')), findsNothing);
    });
  });
}
