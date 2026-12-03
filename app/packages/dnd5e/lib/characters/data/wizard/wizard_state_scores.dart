import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../../../catalog/data/models.dart' show HeightWeightTable, Subrace;
import '../../domain/character_format.dart';
import '../../domain/height_weight.dart';
import '../../models.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';

extension WizardStateScores on WizardState {
  int? get heightInches => parseMeasure(heightText, min: minHeightInches, max: maxHeightInches);

  int? get weightPounds => parseMeasure(weightText, min: minWeightPounds, max: maxWeightPounds);

  String? get heightWeightError {
    final core = lookupCoreLocalizations(deviceLocale());
    return measureError(
          heightText,
          min: minHeightInches,
          max: maxHeightInches,
          label: core.measuresHeightLabel,
          unit: core.measuresHeightUnit,
          l10n: core,
        ) ??
        measureError(
          weightText,
          min: minWeightPounds,
          max: maxWeightPounds,
          label: core.measuresWeightLabel,
          unit: core.measuresWeightUnit,
          l10n: core,
        );
  }

  HeightWeightTable? get heightWeightTable => race?.heightWeightFor(subraceIndex);

  List<CharacterSpell> get spells => [...cantrips, ...leveledSpells];

  Map<String, int> get abilities => switch (method) {
    AbilityMethod.pointBuy => pointBuyScores,
    AbilityMethod.standardArray => arrayScores,
    AbilityMethod.rolled => {
      for (final e in rollAssignment.entries)
        if (rollValues != null) e.key: rollValues![e.value],
    },
    AbilityMethod.manual => manualScores,
  };

  List<int>? get rollValues {
    final parsed = [for (final t in rollInputs) parseRollScore(t)];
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

  int get pointBuySpent => pointBuyTotal(pointBuyScores.values);
}
