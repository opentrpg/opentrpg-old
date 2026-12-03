import '../../../l10n/dnd5e_l10n.dart';
import 'companion_character.dart';
import 'companion_control.dart';
import 'companion_feature_parts.dart';
import 'companion_json.dart';

export 'companion_control.dart';
export 'companion_feature_parts.dart';

String companionSizeLabel(Dnd5eLocalizations l, String size) => switch (size) {
  'Tiny' => l.companionModelsSizeTiny,
  'Small' => l.companionModelsSizeSmall,
  'Medium' => l.companionModelsSizeMedium,
  'Large' => l.companionModelsSizeLarge,
  'Huge' => l.companionModelsSizeHuge,
  'Gargantuan' => l.companionModelsSizeGargantuan,
  _ => size,
};

class CompanionFeature {
  const CompanionFeature({
    required this.featureIndex,
    required this.featureName,
    this.classIndex = '',
    this.classLevel = 0,
    this.indexes = const [],
    this.filter,
    this.creatures = const [],
    this.abilityChoice,
    this.stats = const {},
    this.abilityImprovements = false,
    this.archetypes = const [],
    this.group = const CompanionGroup(),
    this.features = const [],
    this.turn,
    this.command,
    this.sharedPerRound = const [],
    this.withoutOrders,
    this.spellChannel,
  });
  factory CompanionFeature.fromJson(Map<String, dynamic> json) {
    final creatures = companionMap(json['creatures']);
    final filter = creatures['filter'];
    final choice = json['abilityChoice'];
    return CompanionFeature(
      featureIndex: companionStr(json['featureIndex']),
      featureName: companionStr(json['featureName']),
      classIndex: companionStr(json['classIndex']),
      classLevel: companionInt(json['classLevel']) ?? 0,
      indexes: companionStrings(creatures['indexes']),
      filter: filter is Map ? CompanionFilter.fromJson(Map<String, dynamic>.from(filter)) : null,
      creatures: companionObjects(creatures['options'], CompanionCreature.fromJson),
      abilityChoice: choice is Map
          ? CompanionAbilityChoice.fromJson(Map<String, dynamic>.from(choice))
          : null,
      stats: {
        for (final e in companionMap(json['stats']).entries)
          if (e.value is String) e.key: e.value as String,
      },
      abilityImprovements: json['abilityImprovements'] == true,
      archetypes: companionObjects(json['archetypes'], CompanionArchetype.fromJson),
      group: CompanionGroup.fromJson(companionMap(json['group'])),
      features: companionObjects(json['features'], CompanionFeatureText.fromJson),
      turn: companionStrOrNull(json['turn']),
      command: companionObject(json['command'], CompanionCommand.fromJson),
      sharedPerRound: companionObjects(json['sharedPerRound'], CompanionShared.fromJson),
      withoutOrders: companionObject(json['withoutOrders'], CompanionWithoutOrders.fromJson),
      spellChannel: companionObject(json['spellChannel'], CompanionSpellChannel.fromJson),
    );
  }
  final String featureIndex;
  final String featureName;
  final String classIndex;
  final int classLevel;
  final List<String> indexes;
  final CompanionFilter? filter;
  final List<CompanionCreature> creatures;
  final CompanionAbilityChoice? abilityChoice;
  final Map<String, String> stats;
  final bool abilityImprovements;
  final List<CompanionArchetype> archetypes;
  final CompanionGroup group;
  final List<CompanionFeatureText> features;
  final String? turn;
  final CompanionCommand? command;
  final List<CompanionShared> sharedPerRound;
  final CompanionWithoutOrders? withoutOrders;
  final CompanionSpellChannel? spellChannel;

  int get maxCount => group.maxCount;
  double? get challengeBudget => group.challengeBudget;
  String? get challengeBudgetText => group.challengeBudgetText;
  bool get asksChoices => abilityChoice != null || archetypes.isNotEmpty;

  double? budgetLeft(Iterable<CharacterCompanion> companions) {
    final budget = challengeBudget;
    if (budget == null) return null;
    var used = 0.0;
    for (final c in companions) {
      used += creatures.where((k) => k.index == c.beastIndex).firstOrNull?.challengeRating ?? 0;
    }
    return budget - used;
  }

  bool allows(double challengeRating, String size, String type) {
    final f = filter ?? const CompanionFilter();
    return challengeRating <= f.maxChallengeRating &&
        f.types.any((t) => t.toLowerCase() == type.toLowerCase()) &&
        (f.sizes.isEmpty || f.sizes.any((s) => s.toLowerCase() == size.toLowerCase()));
  }

  String filterTextOf(Dnd5eLocalizations l) {
    final f = filter ?? const CompanionFilter();
    return [
      if (f.types.length != 1 || f.types.single != 'beast') f.types.join(l.companionModelsFilterOr),
      l.companionModelsFilterRating(f.maxChallengeRatingText),
      if (f.sizes.isNotEmpty)
        l.companionModelsFilterSize(
          f.sizes
              .map((s) => companionSizeLabel(l, s).toLowerCase())
              .join(l.companionModelsFilterOr),
        ),
    ].join(', ');
  }
}
