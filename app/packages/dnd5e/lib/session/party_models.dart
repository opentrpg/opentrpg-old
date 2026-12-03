import '../characters/models.dart' show CharacterCondition, DamageOutcome;
import 'party_member.dart';

export 'party_member.dart';

enum PartyRestKind {
  short('short'),
  long('long');

  const PartyRestKind(this.apiValue);

  final String apiValue;
}

class PartyAdjustResult {
  const PartyAdjustResult({required this.members, this.damage = const []});

  final List<PartyMember> members;
  final List<DamageOutcome> damage;
}

class PartyAdjustment {
  const PartyAdjustment({
    required this.characterId,
    this.hitPointsDelta,
    this.temporaryHitPoints,
    this.addConditions,
    this.removeConditions,
    this.hitPointsMax,
  });

  final String characterId;

  final int? hitPointsDelta;

  final int? temporaryHitPoints;
  final List<CharacterCondition>? addConditions;
  final List<String>? removeConditions;

  final int? hitPointsMax;

  Map<String, dynamic> toJson() => {
    'characterId': characterId,
    'hitPointsDelta': ?hitPointsDelta,
    'temporaryHitPoints': ?temporaryHitPoints,
    if (addConditions != null) 'addConditions': [for (final c in addConditions!) c.toJson()],
    'removeConditions': ?removeConditions,
    'hitPointsMax': ?hitPointsMax,
  };
}
