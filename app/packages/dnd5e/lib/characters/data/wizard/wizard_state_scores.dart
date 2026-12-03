import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../../../catalog/data/models.dart'
    show AbilityScoreMethod, AbilityScoreMethodKind, HeightWeightTable, Subrace;
import '../../domain/character_format.dart';
import '../../domain/device_l10n.dart';
import '../../domain/height_weight.dart';
import '../../models.dart';
import 'wizard_state.dart';

extension WizardStateScores on WizardState {
  int? get heightInches => parseMeasure(heightText, min: minHeightInches, max: maxHeightInches);

  int? get weightPounds => parseMeasure(weightText, min: minWeightPounds, max: maxWeightPounds);

  Map<String, Object?>? get creationSystem {
    final system = {'heightInches': ?heightInches, 'weightPounds': ?weightPounds};
    return system.isEmpty ? null : system;
  }

  String? get heightWeightError {
    final core = lookupCoreLocalizations(deviceLocale());
    final l = deviceDnd5eL10n();
    return measureError(
          heightText,
          min: minHeightInches,
          max: maxHeightInches,
          label: core.measuresHeightLabel,
          unit: l.measuresHeightUnit,
          l10n: core,
        ) ??
        measureError(
          weightText,
          min: minWeightPounds,
          max: maxWeightPounds,
          label: core.measuresWeightLabel,
          unit: l.measuresWeightUnit,
          l10n: core,
        );
  }

  HeightWeightTable? get heightWeightTable => race?.heightWeightFor(subraceIndex);

  List<CharacterSpell> get spells => [...cantrips, ...leveledSpells];

  AbilityScoreMethod? get abilityMethod =>
      abilityMethods.where((m) => m.index == methodIndex).firstOrNull;

  Map<String, int> get abilities => switch (abilityMethod?.kind) {
    AbilityScoreMethodKind.pointBuy => pointBuyScores,
    AbilityScoreMethodKind.array => {
      for (final e in arrayScores.entries)
        if (e.value < abilityMethod!.values.length) e.key: abilityMethod!.values[e.value],
    },
    AbilityScoreMethodKind.roll => {
      for (final e in rollAssignment.entries)
        if (rollValues != null) e.key: rollValues![e.value],
    },
    null => manualScores,
  };

  List<int>? get rollValues {
    final method = abilityMethod;
    if (method == null) return null;
    final parsed = [for (final t in rollInputs) method.parseRoll(t)];
    if (parsed.any((v) => v == null)) return null;
    return [for (final v in parsed) v!]..sort((a, b) => b.compareTo(a));
  }

  Map<String, int> get racialBonuses {
    if (!applyRacialBonuses) return const {};
    final bonuses = <String, int>{};
    for (final b in [...?race?.abilityBonuses, ...?subrace?.abilityBonuses]) {
      final key = abilityKeyOf(b.ability);
      bonuses[key] = (bonuses[key] ?? 0) + b.bonus;
    }
    return bonuses;
  }

  Subrace? get subrace {
    final index = subraceIndex;
    if (index == null) return null;
    return race?.subraces.where((s) => s.index == index).firstOrNull;
  }

  int? finalScore(String key) {
    final base = abilities[key];
    return base == null ? null : base + (racialBonuses[key] ?? 0);
  }

  int get pointBuySpent => abilityMethod?.totalCost(pointBuyScores.values) ?? 0;
}
