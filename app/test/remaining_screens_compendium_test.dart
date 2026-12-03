import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart'
    show ClassDetail, ClassLevel, Feature, ItemDetail, SpellDetail;

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'remaining_screens_fixtures.dart';

void main() {
  setUpAll(loadFontsRemainingScreens);
  group('compendium detail', () {
    const fireball = SpellDetail(
      index: 'fireball',
      name: 'Fireball',
      level: 3,
      school: 'Evocation',
      castingTime: '1 action',
      range: '150 feet',
      components: ['V', 'S', 'M'],
      material: 'A tiny ball of bat guano and sulfur',
      duration: 'Instantaneous',
      classes: ['Sorcerer', 'Wizard'],
      dcAbility: 'dex',
      description: ['A bright streak flashes from your pointing finger.'],
    );
    final wizard = ClassDetail(
      index: 'wizard',
      name: 'Wizard',
      hitDie: 6,
      isSpellcaster: true,
      spellcastingAbility: 'int',
      savingThrows: const ['int', 'wis'],
      proficiencies: const [
        'Daggers',
        'Darts',
        'Slings',
        'Quarterstaffs',
        'Crossbows, light',
        'Shields',
        'Silver Gauntlets',
      ],
      levels: [
        for (var level = 1; level <= 5; level++)
          ClassLevel(
            level: level,
            profBonus: level < 5 ? 2 : 3,
            cantripsKnown: 3,
            spellSlots: [2, level > 2 ? 2 : 0, level > 4 ? 2 : 0, 0, 0, 0, 0, 0, 0],
            features: [
              if (level == 1)
                const Feature(index: 'arcane-recovery', name: 'Arcane Recovery', level: 1),
            ],
          ),
      ],
    );
    const cloak = ItemDetail(
      id: 'cloak-of-protection',
      index: 'cloak-of-protection',
      name: 'Cloak of Protection',
      category: 'MagicItem',
      subcategory: 'Wondrous Item',
      rarity: 'Uncommon',
      requiresAttunement: true,
      weightLb: 1,
      description: ['You gain a +1 bonus to AC and saving throws while you wear this cloak.'],
    );
    AppFakes compendium() => AppFakes(
      catalog: FakeCatalogRepository(
        spellDetails: const {'fireball': fireball},
        classDetails: {'wizard': wizard},
        classList: [wizard],
        itemDetails: const {'cloak-of-protection': cloak},
      ),
    );
    String factValue(WidgetTester tester, String label) => tester
        .widgetList<Text>(
          find.descendant(of: find.byKey(Key('fact-$label')), matching: find.byType(Text)),
        )
        .last
        .data!;
    for (final scale in scalesRemainingScreens) {
      testWidgets('at ${scale}x the spell gives its data in a grid and in Spanish', (tester) async {
        scaleRemainingScreens(tester, scale);
        await pumpRealApp(
          tester,
          location: '/compendium/spells/fireball',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: compendium(),
        );
        expect(find.byKey(const Key('fact-grid')), findsOneWidget);
        expect(factValue(tester, 'Casting time'), '1 acción');
        expect(factValue(tester, 'Range'), '150 pies');
        expect(factValue(tester, 'Duration'), 'Instantánea');
        expect(
          tester.getTopLeft(find.byKey(const Key('fact-Range'))).dy,
          tester.getTopLeft(find.byKey(const Key('fact-Casting time'))).dy,
        );
        final cell = tester.getSize(find.byKey(const Key('fact-Range'))).width;
        for (final label in ['Casting time', 'Duration', 'Saving throw', 'Components']) {
          final fact = find.byKey(Key('fact-$label'));
          final value = paragraphRemainingScreens(
            tester,
            find.descendant(of: fact, matching: find.byType(Text)).last,
          );
          final line = value.getFullHeightForCaret(const TextPosition(offset: 0));
          if (tester.getSize(fact).width <= cell + 1) {
            expect(value.size.height, lessThan(line * 2.5), reason: '$label: more than two lines');
          }
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('at ${scale}x the level table scrolls and says so', (tester) async {
        scaleRemainingScreens(tester, scale);
        await pumpRealApp(
          tester,
          location: '/compendium/classes/wizard',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: compendium(),
        );
        expect(
          factValue(tester, 'Proficiencies'),
          'Dagas, dardos, hondas, bastones, ballestas ligeras, escudos, Silver Gauntlets',
        );
        final table = find.byKey(const Key('class-level-table'));
        await tester.ensureVisible(table);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('scroll-hint-end')), findsOneWidget);
        expect(find.byKey(const Key('scroll-hint-start')), findsNothing);

        final scrollable = find.descendant(
          of: table,
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
          ),
        );
        final position = tester.state<ScrollableState>(scrollable).position;
        expect(position.maxScrollExtent, greaterThan(0));
        await tester.drag(table, const Offset(-2000, 0));
        await tester.pumpAndSettle();
        expect(position.pixels, position.maxScrollExtent);
        expect(find.byKey(const Key('scroll-hint-start')), findsOneWidget);
        expect(find.byKey(const Key('scroll-hint-end')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('at ${scale}x the item translates its type and does not show what it lacks', (
        tester,
      ) async {
        scaleRemainingScreens(tester, scale);
        await pumpRealApp(
          tester,
          location: '/compendium/items/cloak-of-protection',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: compendium(),
        );
        expect(find.text('Objeto maravilloso'), findsOneWidget);
        expect(find.textContaining('Wondrous'), findsNothing);
        expect(factValue(tester, 'Rarity'), 'Poco común');
        expect(factValue(tester, 'Weight'), '1 lb');
        expect(find.byKey(const Key('fact-Cost')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
