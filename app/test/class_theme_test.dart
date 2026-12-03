import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_providers.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  group('classThemeOf', () {
    const srdColors = {
      'barbarian': Color(0xFFDB8E7A),
      'bard': Color(0xFFCF8CB8),
      'cleric': Color(0xFFC1A057),
      'druid': Color(0xFF89B373),
      'fighter': Color(0xFF79A7E2),
      'monk': Color(0xFF4DB4CC),
      'paladin': Color(0xFFB3A659),
      'ranger': Color(0xFF68B88F),
      'rogue': Color(0xFFA4A4A4),
      'sorcerer': Color(0xFFDC8B8B),
      'warlock': Color(0xFFAE96DA),
      'wizard': Color(0xFF86A4E4),
    };

    test('the 12 SRD classes have a name and an icon; the colour comes from the pack', () {
      const expected = {
        'barbarian': ('Bárbaro', AppIcons.barbarian),
        'bard': ('Bardo', AppIcons.bard),
        'cleric': ('Clérigo', AppIcons.cleric),
        'druid': ('Druida', AppIcons.druid),
        'fighter': ('Guerrero', AppIcons.fighter),
        'monk': ('Monje', AppIcons.monk),
        'paladin': ('Paladín', AppIcons.paladin),
        'ranger': ('Explorador', AppIcons.ranger),
        'rogue': ('Pícaro', AppIcons.rogue),
        'sorcerer': ('Hechicero', AppIcons.sorcerer),
        'warlock': ('Brujo', AppIcons.warlock),
        'wizard': ('Mago', AppIcons.wizard),
      };
      expect(classThemes.keys.toSet(), expected.keys.toSet());
      for (final MapEntry(key: index, value: (label, icon)) in expected.entries) {
        final theme = classThemeOf(index);
        expect(theme.label, capitalizeFirst(index), reason: index);
        expect(label, glossaryClasses[index], reason: index);
        expect(theme.icon, icon, reason: index);
      }
    });

    test('no SRD class colour drops below 3:1 on the cards in any palette or mode', () {
      for (final palette in AppPalette.values) {
        for (final tokens in [palette.dark, palette.light]) {
          for (final MapEntry(key: index, value: color) in srdColors.entries) {
            final accent = readableClassAccent(color, tokens);
            for (final surface in [tokens.stone, tokens.stoneRaised]) {
              expect(
                contrastRatio(accent, surface),
                greaterThanOrEqualTo(classAccentMinContrast),
                reason: '$index in ${palette.name}',
              );
            }
          }
        }
      }
    });

    test('the declared colour stays as is in dark and darkens in light', () {
      const cleric = Color(0xFFC1A057);
      expect(readableClassAccent(cleric, AppPalette.ember.dark), cleric);
      final light = readableClassAccent(cleric, AppPalette.ember.light);
      expect(light.computeLuminance(), lessThan(cleric.computeLuminance()));
    });

    test('the pack colours parse from #RRGGBB and the rest is ignored', () {
      expect(parseClassColor('#86a4e4'), const Color(0xFF86A4E4));
      for (final bad in ['86A4E4', '#86A4E', 'blue', null, 7]) {
        expect(parseClassColor(bad), isNull, reason: '$bad');
      }
      final summary = ClassSummary.fromJson({
        'index': 'wizard',
        'name': 'Wizard',
        'color': '#86A4E4',
      });
      expect(summary.color, const Color(0xFF86A4E4));
    });

    test('an unknown class or none uses the adventurer with the d20', () {
      for (final index in ['artificer', '', null]) {
        final theme = classThemeOf(index);
        expect(theme.index, 'aventurero');
        expect(theme.labelOf(l), 'Adventurer');
        expect(theme.icon, AppIcons.dice);
      }
    });

    test('the main class is the highest level one (the first on a tie)', () {
      CharacterDetail withClasses(List<Map<String, dynamic>> classes) =>
          CharacterDetail.fromJson(makeCharacterJson(classes: classes));
      expect(
        mainClassIndex(
          withClasses([
            {'classIndex': 'fighter', 'className': 'Fighter', 'level': 2},
            {'classIndex': 'wizard', 'className': 'Wizard', 'level': 5},
          ]),
        ),
        'wizard',
      );
      expect(
        mainClassIndex(
          withClasses([
            {'classIndex': 'rogue', 'className': 'Rogue', 'level': 3},
            {'classIndex': 'bard', 'className': 'Bard', 'level': 3},
          ]),
        ),
        'rogue',
      );
      expect(mainClassIndex(withClasses(const [])), isNull);
    });
  });

  group('classAccentOf', () {
    Future<Color> accentIn(WidgetTester tester, ThemeData theme, Color? declared) async {
      late Color accent;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              accent = classAccentOf(context, declared);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      return accent;
    }

    testWidgets('a class without colour or with class colours off takes the palette accent', (
      tester,
    ) async {
      const druid = Color(0xFF89B373);
      final theme = AppTheme.dark(palette: AppPalette.graphite);
      expect(await accentIn(tester, theme, null), AppPalette.graphite.dark.ember);
      expect(await accentIn(tester, theme, druid), druid);
      final off = AppTheme.dark(
        palette: AppPalette.graphite,
        style: const AppStyle(classColors: false),
      );
      expect(await accentIn(tester, off, druid), AppPalette.graphite.dark.ember);
    });

    test('the class colours come from the catalog classes that declare one', () async {
      final container = ProviderContainer(
        overrides: [
          catalogRepositoryProvider.overrideWithValue(
            FakeCatalogRepository(
              classList: const [
                ClassSummary(index: 'druid', name: 'Druid', color: Color(0xFF89B373)),
                ClassSummary(index: 'sample-class', name: 'Sample'),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(classColorsProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(classesProvider(null).future);
      expect(container.read(classColorsProvider), {'druid': const Color(0xFF89B373)});
    });
  });
}
