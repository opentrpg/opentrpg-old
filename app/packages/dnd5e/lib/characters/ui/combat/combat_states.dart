import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show Condition;
import '../../dnd5e_characters_controller.dart';
import '../../domain/character_format.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../character_tabs.dart' show titleFromSpellIndex;

class CombatStates {
  const CombatStates({
    required this.concentration,
    required this.spellIndex,
    required this.conditions,
    required this.exhaustion,
  });

  final String? concentration;

  final String? spellIndex;

  final List<(String, String)> conditions;

  final String? exhaustion;

  bool get isEmpty => concentration == null && conditions.isEmpty && exhaustion == null;

  List<String> get labels => [
    ?concentration,
    for (final (_, title) in conditions) title,
    ?exhaustion,
  ];
}

CombatStates combatStatesOf(Dnd5eLocalizations l, WidgetRef ref, CharacterDetail c) {
  final names = {
    for (final cond in ref.watch(conditionsProvider(null)).value ?? const <Condition>[])
      cond.index: cond.displayName,
  };
  final concentrating = c.concentratingOnSpellIndex;
  final marked = c.conditions.any((k) => k.index == concentrationConditionIndex);
  final spellName = concentrating == null
      ? null
      : ref.watch(spellInfoProvider(spellInfoKey([concentrating]))).value?[concentrating]?.name ??
            titleFromSpellIndex(concentrating);
  final concentrationTitle = conditionTitle(
    l,
    concentrationConditionIndex,
    names[concentrationConditionIndex],
  );
  return CombatStates(
    concentration: concentrating == null && !marked
        ? null
        : spellName == null
        ? concentrationTitle
        : '$concentrationTitle: $spellName',
    spellIndex: concentrating,
    conditions: [
      for (final cond in c.conditions)
        if (cond.index != concentrationConditionIndex)
          (cond.index, conditionTitle(l, cond.index, names[cond.index], cond.note)),
    ],
    exhaustion: c.exhaustionLevel == 0
        ? null
        : '${conditionTitle(l, 'exhaustion', names['exhaustion'])} ${c.exhaustionLevel}',
  );
}
