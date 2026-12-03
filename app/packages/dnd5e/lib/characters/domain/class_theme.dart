import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:opentrpg_core/core/theme/app_style.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../catalog/data/catalog_providers.dart';
import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

@immutable
class ClassTheme {
  const ClassTheme({required this.index, required this.labelEs, required this.icon});

  factory ClassTheme.of({required String index, required AppIcons icon}) =>
      ClassTheme(index: index, labelEs: glossaryClasses[index] ?? index, icon: icon);

  final String index;
  final String labelEs;
  final AppIcons icon;

  String labelOf(Dnd5eLocalizations l) =>
      index == adventurerThemeIndex ? l.classThemeAdventurer : labelEs;
}

const classAccentMinContrast = 3.0;

Color readableClassAccent(Color accent, AppTokens tokens) => readableOn(
  accent,
  [tokens.stone, tokens.stoneRaised],
  toward: tokens.bone,
  ratio: classAccentMinContrast,
);

const adventurerThemeIndex = 'aventurero';

const ClassTheme adventurerTheme = ClassTheme(
  index: adventurerThemeIndex,
  labelEs: '',
  icon: AppIcons.dice,
);

final Map<String, ClassTheme> classThemes = {
  for (final theme in [
    ClassTheme.of(index: 'barbarian', icon: AppIcons.barbarian),
    ClassTheme.of(index: 'bard', icon: AppIcons.bard),
    ClassTheme.of(index: 'cleric', icon: AppIcons.cleric),
    ClassTheme.of(index: 'druid', icon: AppIcons.druid),
    ClassTheme.of(index: 'fighter', icon: AppIcons.fighter),
    ClassTheme.of(index: 'monk', icon: AppIcons.monk),
    ClassTheme.of(index: 'paladin', icon: AppIcons.paladin),
    ClassTheme.of(index: 'ranger', icon: AppIcons.ranger),
    ClassTheme.of(index: 'rogue', icon: AppIcons.rogue),
    ClassTheme.of(index: 'sorcerer', icon: AppIcons.sorcerer),
    ClassTheme.of(index: 'warlock', icon: AppIcons.warlock),
    ClassTheme.of(index: 'wizard', icon: AppIcons.wizard),
  ])
    theme.index: theme,
};

String classLabelOf(String? index, String fallback) =>
    localizedTerm(GlossaryGroup.classes, fallback, index: index);

String localizedClassesLabel(List<CharacterClass> classes) =>
    classes.map((c) => '${classLabelOf(c.classIndex, c.className)} ${c.level}').join(' / ');

ClassTheme classThemeOf(String? index) => classThemes[index] ?? adventurerTheme;

Color classAccentOf(BuildContext context, Color? declared) {
  final tokens = context.tokens;
  if (declared == null || !context.appStyle.classColors) return tokens.ember;
  return readableClassAccent(declared, tokens);
}

Color classAccent(BuildContext context, WidgetRef ref, String? classIndex) =>
    classAccentOf(context, ref.watch(classColorsProvider)[classIndex]);

String? mainClassIndex(CharacterDetail character) => mainClassIndexOf(character.classes);

String? mainClassIndexOf(List<CharacterClass> classes) {
  CharacterClass? best;
  for (final c in classes) {
    if (best == null || c.level > best.level) best = c;
  }
  return best?.classIndex;
}
