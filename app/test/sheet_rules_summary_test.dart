import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/character_tabs.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import 'helpers/character_fakes.dart';
import 'sheet_rules_fixtures.dart';
import 'helpers/icon_expect.dart';

void main() {
  group('Defenses', () {
    testWidgets('resistances, immunities, conditions and lost saving throws with their source', (
      tester,
    ) async {
      final c = sheetRulesCharacter(
        resistances: [
          {'damageType': 'cold', 'label': 'Escamado'},
        ],
        sheetExtra: {
          'immunities': [
            {'type': 'poison', 'source': 'race', 'label': 'Escamado'},
          ],
          'conditionImmunities': [
            {'type': 'charmed', 'source': 'feature', 'label': 'Mente firme (nivel 3)'},
          ],
          'lostSavingThrows': [
            {'type': 'wis', 'source': 'feat', 'label': 'Renuncia (dote inicial)'},
          ],
          'lostSkills': [
            {'type': 'athletics', 'source': 'race', 'label': 'Pétreo'},
          ],
        },
      );
      expect(c.sheet.lostSkills.single.type, 'athletics');
      expect(c.sheet.immunities.single.type, 'poison');
      expect(c.sheet.lostSavingThrows.single.label, 'Renuncia (dote inicial)');

      await pumpSheetTab(tester, SummaryTab(character: c));

      expect(find.byKey(const Key('defenses')), findsOneWidget);
      expect(find.text('DEFENSES'), findsOneWidget);
      expect(find.byKey(const Key('resistance-cold')), findsOneWidget);
      expect(find.byKey(const Key('immunity-poison')), findsOneWidget);
      expect(find.text('veneno · Escamado'), findsOneWidget);
      expect(find.byKey(const Key('condition-immunity-charmed')), findsOneWidget);
      expect(find.text('hechizado · Mente firme (nivel 3)'), findsOneWidget);
      expectIconBefore(
        tester,
        find.byKey(const Key('damage-type-icon-cold')),
        find.descendant(
          of: find.byKey(const Key('resistance-cold')),
          matching: find.textContaining('Escamado'),
        ),
        expected: AppIcons.damageCold,
      );
      expectIconBefore(
        tester,
        find.byKey(const Key('condition-icon-charmed')),
        find.text('hechizado · Mente firme (nivel 3)'),
        expected: AppIcons.conditionCharmed,
      );
      expectIconBefore(
        tester,
        find.descendant(
          of: find.byKey(const Key('ability-label-wis')),
          matching: find.byType(AppIcon),
        ),
        find.descendant(
          of: find.byKey(const Key('ability-label-wis')),
          matching: find.byType(Text),
        ),
        expected: AppIcons.abilityWisdom,
      );
      expect(find.byKey(const Key('lost-save-wis')), findsOneWidget);
      expect(find.textContaining('Renuncia (dote inicial)'), findsOneWidget);
      expect(find.byKey(const Key('lost-skills')), findsOneWidget);
      expect(find.byKey(const Key('lost-skill-athletics')), findsOneWidget);
      expect(find.textContaining('Pétreo'), findsOneWidget);
    });

    testWidgets('the size source names the race in the device language', (tester) async {
      debugGlossaryLanguageOverride = 'es';
      addTearDown(() => debugGlossaryLanguageOverride = null);
      final c = sheetRulesCharacter(sheetExtra: {'size': 'Medium', 'sizeSource': 'Human'});
      await pumpSheetTab(tester, SummaryTab(character: c));
      expect(find.textContaining(RegExp(r' · Humano$')), findsOneWidget);
    });

    testWidgets('without defenses there is no section', (tester) async {
      await pumpSheetTab(tester, SummaryTab(character: sheetRulesCharacter()));
      expect(find.byKey(const Key('defenses')), findsNothing);
      expect(find.byKey(const Key('summary-size')), findsNothing);
    });
  });

  group('Summary', () {
    testWidgets('class DC, size and extra speeds are explained when tapped', (tester) async {
      final c = sheetRulesCharacter(
        sheetExtra: {
          'classSaveDcs': [
            {
              'classIndex': 'vigia',
              'name': 'CD de vigilancia',
              'ability': 'wis',
              'dc': 12,
              'breakdownKey': 'classSaveDc.vigia.0',
            },
          ],
          'size': 'Small',
          'sizeSource': 'Escamado',
          'speeds': {
            'swim': {'value': 30, 'tags': <String>[]},
            'climb': {'value': 20, 'tags': <String>[]},
          },
        },
        breakdowns: {
          'classSaveDc.vigia.0': makeBreakdownJson([
            ('base', 'Base', 8),
            ('proficiency', 'Competencia', 2),
            ('ability', 'Sabiduría', 1),
            ('feature', 'Ojo atento (nivel 3)', 1),
          ]),
          'speed.swim': makeBreakdownJson([('race', 'Escamado', 30)]),
        },
      );
      await pumpSheetTab(tester, SummaryTab(character: c));

      expect(find.text('CLASS DC'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('class-save-dc-classSaveDc.vigia.0'))).data,
        'DC 12',
      );
      expect(find.text('Size: Small · Escamado', findRichText: true), findsOneWidget);
      expect(find.byKey(const Key('tile-speed-swim')), findsOneWidget);
      expect(find.byKey(const Key('tile-speed-climb')), findsOneWidget);
      expect(find.text('Swim'), findsOneWidget);
      expect(find.text('Climb'), findsOneWidget);

      await tapSheetRules(tester, find.byKey(const Key('class-save-dc-classSaveDc.vigia.0')));
      final sheet = find.byKey(const Key('breakdown-sheet'));
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text('Ojo atento (nivel 3)')),
        findsOneWidget,
      );
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '12');
    });
  });

  group('Skills', () {
    testWidgets('the three passives are shown and explained', (tester) async {
      final c = sheetRulesCharacter(
        sheetExtra: {'passiveInvestigation': 12, 'passiveInsight': 16},
        breakdowns: {
          'passiveInsight': makeBreakdownJson([
            ('base', 'Base', 10),
            ('ability', 'Sabiduría', 1),
            ('feat', 'Oído fino (dote inicial)', 5),
          ]),
        },
      );
      await pumpSheetTab(tester, SkillsTab(character: c));

      expect(find.byKey(const Key('passives')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('passive-passivePerception'))).data, '11');
      expect(tester.widget<Text>(find.byKey(const Key('passive-passiveInvestigation'))).data, '12');
      expect(tester.widget<Text>(find.byKey(const Key('passive-passiveInsight'))).data, '16');

      await tapSheetRules(tester, find.byKey(const Key('passive-passiveInsight')));
      expect(find.text('Oído fino (dote inicial)'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('breakdown-total'))).data, '16');
    });
  });
}
