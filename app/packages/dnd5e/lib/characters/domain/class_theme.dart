import 'package:material_ui/material_ui.dart';

import 'package:opentrpg_core/core/theme/app_style.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

@immutable
class ClassTheme {
  const ClassTheme({
    required this.index,
    required this.labelEs,
    required this.accentLight,
    required this.accentDark,
    required this.icon,
  });

  factory ClassTheme.of({required String index, required Color accent, required AppIcons icon}) =>
      ClassTheme(
        index: index,
        labelEs: glossaryClasses[index] ?? index,
        accentLight: accent,
        accentDark: lightenAccent(accent),
        icon: icon,
      );

  final String index;
  final String labelEs;
  final Color accentLight;
  final Color accentDark;
  final AppIcons icon;

  String labelOf(Dnd5eLocalizations l) =>
      index == adventurerThemeIndex ? l.classThemeAdventurer : labelEs;

  Color accent(Brightness brightness) => brightness == Brightness.dark ? accentDark : accentLight;

  Color accentOn(AppTokens tokens, Brightness brightness) =>
      readableClassAccent(accent(brightness), tokens);
}

const classAccentMinContrast = 3.0;

Color readableClassAccent(Color accent, AppTokens tokens) => readableOn(
  accent,
  [tokens.stone, tokens.stoneRaised],
  toward: tokens.bone,
  ratio: classAccentMinContrast,
);

Color lightenAccent(Color color) => Color.lerp(color, Colors.white, 0.2)!;

const adventurerThemeIndex = 'aventurero';

final ClassTheme adventurerTheme = ClassTheme(
  index: adventurerThemeIndex,
  labelEs: '',
  accentLight: AppTokens.light.ember,
  accentDark: AppTokens.dark.ember,
  icon: AppIcons.dice,
);

final Map<String, ClassTheme> classThemes = {
  for (final theme in [
    ClassTheme.of(index: 'barbarian', accent: const Color(0xFFA6341B), icon: AppIcons.barbarian),
    ClassTheme.of(index: 'bard', accent: const Color(0xFFB0579A), icon: AppIcons.bard),
    ClassTheme.of(index: 'cleric', accent: const Color(0xFFD9A441), icon: AppIcons.cleric),
    ClassTheme.of(index: 'druid', accent: const Color(0xFF4F7F3A), icon: AppIcons.druid),
    ClassTheme.of(index: 'fighter', accent: const Color(0xFF6E7F99), icon: AppIcons.fighter),
    ClassTheme.of(index: 'monk', accent: const Color(0xFF3F8FA8), icon: AppIcons.monk),
    ClassTheme.of(index: 'paladin', accent: const Color(0xFFC7B46A), icon: AppIcons.paladin),
    ClassTheme.of(index: 'ranger', accent: const Color(0xFF2F6B4F), icon: AppIcons.ranger),
    ClassTheme.of(index: 'rogue', accent: const Color(0xFF4A4A4A), icon: AppIcons.rogue),
    ClassTheme.of(index: 'sorcerer', accent: const Color(0xFFC2453F), icon: AppIcons.sorcerer),
    ClassTheme.of(index: 'warlock', accent: const Color(0xFF5E3A8A), icon: AppIcons.warlock),
    ClassTheme.of(index: 'wizard', accent: const Color(0xFF3A5CA8), icon: AppIcons.wizard),
  ])
    theme.index: theme,
};

String classLabelOf(String? index, String fallback, {String? localized}) =>
    localizedTerm(GlossaryGroup.classes, fallback, index: index, localized: localized);

String localizedClassesLabel(List<CharacterClass> classes) =>
    classes.map((c) => '${classLabelOf(c.classIndex, c.className)} ${c.level}').join(' / ');

ClassTheme classThemeOf(String? index) => classThemes[index] ?? adventurerTheme;

Color classAccentOf(BuildContext context, String? classIndex) {
  final theme = classThemes[classIndex];
  final tokens = context.tokens;
  if (theme == null || !context.appStyle.classColors) return tokens.ember;
  return theme.accentOn(tokens, Theme.of(context).brightness);
}

String? mainClassIndex(CharacterDetail character) => mainClassIndexOf(character.classes);

String? mainClassIndexOf(List<CharacterClass> classes) {
  CharacterClass? best;
  for (final c in classes) {
    if (best == null || c.level > best.level) best = c;
  }
  return best?.classIndex;
}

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
