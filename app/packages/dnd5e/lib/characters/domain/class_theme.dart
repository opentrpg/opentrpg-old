import 'package:flutter/material.dart';

import 'package:opentrpg_core/core/theme/app_style.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../models.dart';

/// Visual identity of an SRD class: Spanish name, accent colour (light and
/// dark variants) and icon.
@immutable
class ClassTheme {
  const ClassTheme({
    required this.index,
    required this.labelEs,
    required this.accentLight,
    required this.accentDark,
    required this.icon,
  });

  /// Lighter variant of [accent] for dark backgrounds (~20 % towards white).
  factory ClassTheme.of({
    required String index,
    required String labelEs,
    required Color accent,
    required AppIcons icon,
  }) => ClassTheme(
    index: index,
    labelEs: labelEs,
    accentLight: accent,
    accentDark: lightenAccent(accent),
    icon: icon,
  );

  final String index;
  final String labelEs;
  final Color accentLight;
  final Color accentDark;
  final AppIcons icon;

  /// The accent for [brightness]: the class hue before it meets a palette.
  Color accent(Brightness brightness) => brightness == Brightness.dark ? accentDark : accentLight;

  /// The accent on the surfaces of [tokens] (its brightness picks the variant):
  /// the class hue, moved towards the text colour just enough to reach 3:1
  /// on the cards ([AppTokens.stone] and [AppTokens.stoneRaised]).
  Color accentOn(AppTokens tokens, Brightness brightness) =>
      readableClassAccent(accent(brightness), tokens);
}

/// Minimum contrast of a class accent (icons, borders) on the cards.
const classAccentMinContrast = 3.0;

/// [accent] adjusted to the active set: unchanged when it already reaches
/// [classAccentMinContrast] on [AppTokens.stone] and [AppTokens.stoneRaised],
/// otherwise moved towards [AppTokens.bone].
Color readableClassAccent(Color accent, AppTokens tokens) => readableOn(
  accent,
  [tokens.stone, tokens.stoneRaised],
  toward: tokens.bone,
  ratio: classAccentMinContrast,
);

/// [color] moved 20 % towards white: the accent variant used in dark mode.
Color lightenAccent(Color color) => Color.lerp(color, Colors.white, 0.2)!;

/// Index of the fallback theme (no class, or a class outside the SRD).
const adventurerThemeIndex = 'aventurero';

/// Fallback: d20 icon and the set's resin as accent (the gold is reserved
/// for a turn or a decision that waits).
final ClassTheme adventurerTheme = ClassTheme(
  index: adventurerThemeIndex,
  labelEs: 'Aventurero',
  accentLight: AppTokens.light.ember,
  accentDark: AppTokens.dark.ember,
  icon: AppIcons.d20,
);

/// The 12 SRD classes by index.
final Map<String, ClassTheme> classThemes = {
  for (final theme in [
    ClassTheme.of(
      index: 'barbarian',
      labelEs: 'Bárbaro',
      accent: const Color(0xFFA6341B),
      icon: AppIcons.barbarian,
    ),
    ClassTheme.of(
      index: 'bard',
      labelEs: 'Bardo',
      accent: const Color(0xFFB0579A),
      icon: AppIcons.bard,
    ),
    ClassTheme.of(
      index: 'cleric',
      labelEs: 'Clérigo',
      accent: const Color(0xFFD9A441),
      icon: AppIcons.cleric,
    ),
    ClassTheme.of(
      index: 'druid',
      labelEs: 'Druida',
      accent: const Color(0xFF4F7F3A),
      icon: AppIcons.druid,
    ),
    ClassTheme.of(
      index: 'fighter',
      labelEs: 'Guerrero',
      accent: const Color(0xFF6E7F99),
      icon: AppIcons.fighter,
    ),
    ClassTheme.of(
      index: 'monk',
      labelEs: 'Monje',
      accent: const Color(0xFF3F8FA8),
      icon: AppIcons.monk,
    ),
    ClassTheme.of(
      index: 'paladin',
      labelEs: 'Paladín',
      accent: const Color(0xFFC7B46A),
      icon: AppIcons.paladin,
    ),
    ClassTheme.of(
      index: 'ranger',
      labelEs: 'Explorador',
      accent: const Color(0xFF2F6B4F),
      icon: AppIcons.ranger,
    ),
    ClassTheme.of(
      index: 'rogue',
      labelEs: 'Pícaro',
      accent: const Color(0xFF4A4A4A),
      icon: AppIcons.rogue,
    ),
    ClassTheme.of(
      index: 'sorcerer',
      labelEs: 'Hechicero',
      accent: const Color(0xFFC2453F),
      icon: AppIcons.sorcerer,
    ),
    ClassTheme.of(
      index: 'warlock',
      labelEs: 'Brujo',
      accent: const Color(0xFF5E3A8A),
      icon: AppIcons.warlock,
    ),
    ClassTheme.of(
      index: 'wizard',
      labelEs: 'Mago',
      accent: const Color(0xFF3A5CA8),
      icon: AppIcons.wizard,
    ),
  ])
    theme.index: theme,
};

/// The Spanish name of the class [index] ("Guerrero"), the one the combat
/// view titles its class panels with; [fallback] (the name the content gives)
/// for a class outside the SRD.
String classLabelOf(String? index, String fallback) => classThemes[index]?.labelEs ?? fallback;

/// "Guerrero 3 / Mago 2": [classes] with their Spanish names ([classLabelOf]);
/// empty without classes.
String localizedClassesLabel(List<CharacterClass> classes) =>
    classes.map((c) => '${classLabelOf(c.classIndex, c.className)} ${c.level}').join(' / ');

/// The theme of [index]; [adventurerTheme] for null or unknown classes.
ClassTheme classThemeOf(String? index) => classThemes[index] ?? adventurerTheme;

/// The accent [classIndex] shows at [context]: the class colour adjusted to
/// the active set ([ClassTheme.accentOn]), or the set's resin
/// ([AppTokens.ember]) when class colours are off ([AppStyle.classColors])
/// or there is no SRD class.
Color classAccentOf(BuildContext context, String? classIndex) {
  final theme = classThemes[classIndex];
  final tokens = context.tokens;
  if (theme == null || !context.appStyle.classColors) return tokens.ember;
  return theme.accentOn(tokens, Theme.of(context).brightness);
}

/// The class that gives a character its colour: the highest level one (the
/// first on a tie); null without classes.
String? mainClassIndex(CharacterDetail character) => mainClassIndexOf(character.classes);

/// [mainClassIndex] of a list of classes (a summary or a party member).
String? mainClassIndexOf(List<CharacterClass> classes) {
  CharacterClass? best;
  for (final c in classes) {
    if (best == null || c.level > best.level) best = c;
  }
  return best?.classIndex;
}

/// Gives [child] the accent of [classIndex] as `colorScheme.primary` (with a
/// readable `onPrimary`). Used only on the character header and the class
/// panels. Follows [classAccentOf], so with class colours
/// off it is the palette accent.
class ClassAccent extends StatelessWidget {
  const ClassAccent({super.key, required this.classIndex, required this.child});

  final String? classIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = classAccentOf(context, classIndex);
    final onAccent = ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(primary: accent, onPrimary: onAccent),
      ),
      child: child,
    );
  }
}
