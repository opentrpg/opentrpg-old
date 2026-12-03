import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../models.dart';
import '../../domain/class_theme.dart';

AppIcons levelUpStepIcon(LevelUpState state, LevelUpStep step) => switch (step.kind) {
  LevelUpStepKind.classChoice => classThemeOf(state.selectedClassIndex).icon,
  LevelUpStepKind.hitPoints => AppIcons.heart,
  LevelUpStepKind.review => AppIcons.seal,
  LevelUpStepKind.choice => switch (state.choiceOf(step.choiceKey!)?.kind) {
    LevelChoiceKind.subclass => AppIcons.crown,
    LevelChoiceKind.asiOrFeat => AppIcons.levelUp,
    LevelChoiceKind.cantripsKnown ||
    LevelChoiceKind.spellsKnown ||
    LevelChoiceKind.spellbookSpells => AppIcons.spellbook,
    LevelChoiceKind.expertise => AppIcons.sparkles,
    LevelChoiceKind.skill => AppIcons.book,
    LevelChoiceKind.language => AppIcons.scroll,
    LevelChoiceKind.tool => AppIcons.anvil,
    _ => AppIcons.rune,
  },
};

String levelUpStepTitle(Dnd5eLocalizations l, LevelUpState state, LevelUpStep step) =>
    switch (step.kind) {
      LevelUpStepKind.classChoice => l.levelUpStepClass,
      LevelUpStepKind.hitPoints => l.levelUpStepHitPoints,
      LevelUpStepKind.review => l.levelUpStepReview,
      LevelUpStepKind.choice => state.choiceOf(step.choiceKey!)?.displayName ?? l.levelUpStepChoice,
    };
