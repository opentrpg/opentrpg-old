import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../domain/character_format.dart' show abilityAbbreviation;
import '../../models.dart';

String? describeSelection(Dnd5eLocalizations l, LevelUpState state, LevelUpChoice choice) {
  final selection = state.selectionOf(choice.key);
  if (choice.kind == LevelChoiceKind.asiOrFeat) {
    if (selection.mode == ImprovementMode.asi) {
      final parts = [
        for (final ability in abilityKeys)
          if ((selection.asi[ability] ?? 0) > 0)
            '+${selection.asi[ability]} ${abilityAbbreviation(l, ability)}',
      ];
      return parts.isEmpty ? null : parts.join(', ');
    }
    final feat = selection.feat == null ? null : choice.option(selection.feat!);
    if (feat == null) return null;
    final increase = feat.abilityIncrease;
    final ability =
        selection.featAbility ??
        (increase != null && !increase.needsPick ? increase.options.first : null);
    return increase == null || ability == null
        ? feat.name
        : '${feat.name} (+${increase.amount} ${abilityAbbreviation(l, ability)})';
  }
  final names = [
    for (final s in selection.selected)
      if (s.trim().isNotEmpty) choice.freeText ? s.trim() : (choice.option(s)?.name ?? s),
  ];
  final replaced = selection.replaced.isEmpty
      ? null
      : [
          for (final index in selection.replaced)
            choice.known.where((k) => k.index == index).map((k) => k.name).firstOrNull ?? index,
        ].join(', ');
  if (names.isEmpty && replaced == null) return null;
  return [
    if (names.isNotEmpty) names.join(', '),
    if (replaced != null) l.levelUpReviewReplaces(replaced),
  ].join(' · ');
}

String replacePolicyText(Dnd5eLocalizations l, ChoiceReplace replace) =>
    l.levelUpChoiceReplacePolicy(
      replace.policy,
      replace.levels.join(', '),
      replace.rest ?? '',
      replace.count,
    );
