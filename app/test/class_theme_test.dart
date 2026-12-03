import 'dart:ui' show Locale;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/character_fakes.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  group('classThemeOf', () {
    const expected = {
      'barbarian': ('Bárbaro', Color(0xFFA6341B), AppIcons.barbarian),
      'bard': ('Bardo', Color(0xFFB0579A), AppIcons.bard),
      'cleric': ('Clérigo', Color(0xFFD9A441), AppIcons.cleric),
      'druid': ('Druida', Color(0xFF4F7F3A), AppIcons.druid),
      'fighter': ('Guerrero', Color(0xFF6E7F99), AppIcons.fighter),
      'monk': ('Monje', Color(0xFF3F8FA8), AppIcons.monk),
      'paladin': ('Paladín', Color(0xFFC7B46A), AppIcons.paladin),
      'ranger': ('Explorador', Color(0xFF2F6B4F), AppIcons.ranger),
      'rogue': ('Pícaro', Color(0xFF4A4A4A), AppIcons.rogue),
      'sorcerer': ('Hechicero', Color(0xFFC2453F), AppIcons.sorcerer),
      'warlock': ('Brujo', Color(0xFF5E3A8A), AppIcons.warlock),
      'wizard': ('Mago', Color(0xFF3A5CA8), AppIcons.wizard),
    };

    test('the 12 SRD classes have a name, an accent and an icon', () {
      expect(classThemes.keys.toSet(), expected.keys.toSet());
      for (final MapEntry(key: index, value: (label, accent, icon)) in expected.entries) {
        final theme = classThemeOf(index);
        expect(theme.index, index);
        expect(theme.labelEs, label, reason: index);
        expect(theme.accentLight, accent, reason: index);
        expect(theme.icon, icon, reason: index);
        expect(theme.accent(Brightness.light), accent);
      }
    });

    test('the dark variant is the accent lightened by 20 %', () {
      for (final theme in classThemes.values) {
        expect(theme.accentDark, lightenAccent(theme.accentLight), reason: theme.index);
        expect(theme.accent(Brightness.dark), theme.accentDark);
        expect(
          theme.accentDark.computeLuminance(),
          greaterThan(theme.accentLight.computeLuminance()),
          reason: theme.index,
        );
      }
    });

    test('no class accent drops below 3:1 on the cards in any set or brightness', () {
      for (final palette in AppPalette.values) {
        for (final brightness in Brightness.values) {
          final tokens = brightness == Brightness.dark ? palette.dark : palette.light;
          for (final theme in classThemes.values) {
            final accent = theme.accentOn(tokens, brightness);
            for (final surface in [tokens.stone, tokens.stoneRaised]) {
              expect(
                contrastRatio(accent, surface),
                greaterThanOrEqualTo(classAccentMinContrast),
                reason: '${theme.index} in ${palette.name} ${brightness.name}',
              );
            }
          }
        }
      }
    });

    test('the accent keeps the hue of the class when it is already readable', () {
      final cleric = classThemeOf('cleric');
      expect(cleric.accentOn(AppPalette.ember.dark, Brightness.dark), cleric.accentDark);
      final light = cleric.accentOn(AppPalette.ember.light, Brightness.light);
      expect(light, isNot(cleric.accentLight));
      expect(light.computeLuminance(), lessThan(cleric.accentLight.computeLuminance()));
    });

    test('an unknown class or none uses the adventurer with the d20 and the resin', () {
      for (final index in ['artificer', '', null]) {
        final theme = classThemeOf(index);
        expect(theme.index, 'aventurero');
        expect(theme.labelOf(l), 'Adventurer');
        expect(theme.icon, AppIcons.dice);
        expect(theme.accentLight, AppTokens.light.ember);
        expect(theme.accentDark, AppTokens.dark.ember);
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

  group('ClassAccent', () {
    Future<ThemeData> themeInside(WidgetTester tester, Brightness brightness, String? index) async {
      late ThemeData inner;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: ClassAccent(
            classIndex: index,
            child: Builder(
              builder: (context) {
                inner = Theme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return inner;
    }

    testWidgets('the primary color becomes the class accent in light and dark', (tester) async {
      final light = await themeInside(tester, Brightness.light, 'druid');
      expect(
        light.colorScheme.primary,
        classThemeOf('druid').accentOn(AppTokens.light, Brightness.light),
      );
      expect(light.colorScheme.onPrimary, Colors.white);

      final dark = await themeInside(tester, Brightness.dark, 'druid');
      expect(
        dark.colorScheme.primary,
        classThemeOf('druid').accentOn(AppTokens.dark, Brightness.dark),
      );

      final paladin = await themeInside(tester, Brightness.dark, 'paladin');
      expect(paladin.colorScheme.onPrimary, Colors.black);

      final none = await themeInside(tester, Brightness.light, null);
      expect(none.colorScheme.primary, AppTokens.light.ember);
    });

    testWidgets('without class colors it uses the accent of the palette', (tester) async {
      late ThemeData inner;
      late Color accent;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(
            palette: AppPalette.graphite,
            style: const AppStyle(classColors: false),
          ),
          home: ClassAccent(
            classIndex: 'barbarian',
            child: Builder(
              builder: (context) {
                inner = Theme.of(context);
                accent = classAccentOf(context, 'barbarian');
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(inner.colorScheme.primary, AppPalette.graphite.dark.ember);
      expect(accent, AppPalette.graphite.dark.ember);
    });

    testWidgets('it leaves the rest of the scheme alone', (tester) async {
      final base = ThemeData(brightness: Brightness.light).colorScheme;
      final inner = await themeInside(tester, Brightness.light, 'wizard');
      expect(inner.colorScheme.secondary, base.secondary);
      expect(inner.colorScheme.surface, base.surface);
      expect(inner.colorScheme.error, base.error);
    });
  });
}
