import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/character_tabs.dart';
import 'package:opentrpg_dnd5e/characters/ui/level_up/character_choices_section.dart';

import 'helpers/character_fakes.dart';

void main() {
  group('sheet: resistances, breath weapon and origin choices', () {
    CharacterDetail dragonborn() => CharacterDetail.fromJson(
      makeCharacterJson(
        status: 'Active',
        resistances: [
          {'damageType': 'fire', 'source': 'race', 'label': 'Linaje dracónico (rojo)'},
          {'damageType': 'poison', 'source': 'race', 'label': 'Resistencia enana'},
        ],
        breathWeapon: {
          'name': 'Aliento',
          'source': 'race',
          'damageType': 'fire',
          'dice': '2d6',
          'saveAbility': 'dex',
          'area': 'cono de 15 pies',
          'dc': 13,
        },
        breakdowns: {
          'breathWeapon.dc': makeBreakdownJson([
            ('base', 'Base', 8),
            ('proficiency', 'Competencia', 2),
            ('ability', 'Constitución', 3),
          ]),
        },
      ),
    );

    testWidgets('the resistances and the breath weapon are visible and the DC is explained', (
      tester,
    ) async {
      final c = dragonborn();
      expect(c.sheet.resistances.map((r) => r.damageType), ['fire', 'poison']);
      expect(c.sheet.breathWeapon!.dc, 13);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: SummaryTab(character: c)),
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('breath-weapon')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('resistance-fire')), findsOneWidget);
      expect(find.text('fuego · Linaje dracónico (rojo)'), findsOneWidget);
      expect(find.text('veneno · Resistencia enana'), findsOneWidget);
      expect(find.text('Aliento'), findsOneWidget);
      expect(
        find.text('2d6 fuego damage · cono de 15 pies · Dexterity saving throw'),
        findsOneWidget,
      );
      expect(find.text('DC 13'), findsOneWidget);

      await tester.tap(find.byKey(const Key('stat-breath-weapon-dc')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('breakdown-sheet')), findsOneWidget);
      final sheet = find.byKey(const Key('breakdown-sheet'));
      expect(find.descendant(of: sheet, matching: find.text('Competencia')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Constitución')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '13');
    });

    testWidgets('without resistances or breath there are no sections', (tester) async {
      final c = CharacterDetail.fromJson(makeCharacterJson(status: 'Active'));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: SummaryTab(character: c)),
        ),
      );
      expect(find.byKey(const Key('resistances')), findsNothing);
      expect(find.byKey(const Key('breath-weapon')), findsNothing);
    });

    testWidgets('the origin choices (level 0) appear under "Race and background"', (tester) async {
      final json = makeCharacterJson(status: 'Active')
        ..['choices'] = [
          {
            'level': 0,
            'classIndex': '',
            'key': 'race.skills',
            'name': 'Habilidades (raza)',
            'kind': 'Skill',
            'selected': [
              {'index': 'insight', 'name': 'Perspicacia'},
            ],
          },
        ];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: CharacterChoicesSection(character: CharacterDetail.fromJson(json))),
        ),
      );
      expect(find.text('Race and background'), findsOneWidget);
      expect(find.text('Perspicacia'), findsOneWidget);
      expect(find.text('Level 0'), findsNothing);
    });
  });
}
