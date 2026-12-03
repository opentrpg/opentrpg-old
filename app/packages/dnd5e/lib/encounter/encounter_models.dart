import '../i18n/glossary_monsters.dart';
import '../session/party_models.dart';
import 'combatant_entity.dart';

export 'combatant_entity.dart';

int? _int(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _str(Object? value) => value is String && value.isNotEmpty ? value : null;

enum Attitude {
  ally('Ally'),
  neutral('Neutral'),
  enemy('Enemy');

  const Attitude(this.apiValue);

  final String apiValue;

  static Attitude parse(Object? value) =>
      values.firstWhere((a) => a.apiValue == value, orElse: () => Attitude.neutral);
}

class Combatant {
  const Combatant({
    required this.id,
    required this.isCreature,
    required this.name,
    this.characterId,
    this.creatureIndex,
    this.initiative,
    this.initiativeBonus = 0,
    this.attitude = Attitude.neutral,
    this.portraitFileId,
    this.portraitUrl,
    this.armorClass = 10,
    this.hitPointsMax = 1,
    this.hitPointsCurrent = 1,
    this.temporaryHitPoints = 0,
    this.isDown = false,
    this.character,
    this.entity,
  });

  factory Combatant.fromJson(Map<String, dynamic> json) {
    final character = json['character'];
    return Combatant(
      id: json['id']?.toString() ?? '',
      isCreature: json['kind'] == 'Creature',
      name: _str(json['name']) ?? '?',
      characterId: _str(json['characterId']),
      creatureIndex: _str(json['creatureIndex']),
      initiative: _int(json['initiative']),
      initiativeBonus: _int(json['initiativeBonus']) ?? 0,
      attitude: Attitude.parse(json['attitude']),
      portraitFileId: _str(json['portraitFileId']),
      portraitUrl: _str(json['portraitUrl']),
      armorClass: _int(json['armorClass']) ?? 10,
      hitPointsMax: _int(json['hitPointsMax']) ?? 1,
      hitPointsCurrent: _int(json['hitPointsCurrent']) ?? 0,
      temporaryHitPoints: _int(json['temporaryHitPoints']) ?? 0,
      isDown: json['isDown'] == true,
      character: character is Map
          ? PartyMember.fromJson(Map<String, dynamic>.from(character))
          : null,
      entity: CombatantEntity.maybeFromJson(json['entity']),
    );
  }

  final String id;
  final bool isCreature;
  final String name;
  final String? characterId;
  final String? creatureIndex;

  final int? initiative;
  final int initiativeBonus;
  final Attitude attitude;
  final String? portraitFileId;
  final String? portraitUrl;
  final int armorClass;
  final int hitPointsMax;
  final int hitPointsCurrent;
  final int temporaryHitPoints;

  final bool isDown;

  final PartyMember? character;

  final CombatantEntity? entity;

  bool get isCharacter => !isCreature;

  String get displayName => isCreature ? monsterName(name) : name;

  bool get isNpc => isCharacter && character?.ownerUserId == null;

  bool get attitudeEditable => isCreature || isNpc;

  String get initials {
    final words = displayName.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    final letters = words.where((w) => RegExp(r'^\p{L}', unicode: true).hasMatch(w)).toList();
    if (letters.isEmpty) return words.first.substring(0, 1);
    if (letters.length == 1) return letters.first.substring(0, 1).toUpperCase();
    return (letters[0].substring(0, 1) + letters[1].substring(0, 1)).toUpperCase();
  }
}

class Encounter {
  const Encounter({this.round = 1, this.activeCombatantId, this.combatants = const []});

  factory Encounter.fromJson(Map<String, dynamic> json) => Encounter(
    round: _int(json['round']) ?? 1,
    activeCombatantId: _str(json['activeCombatantId']),
    combatants: [
      for (final c in json['combatants'] is List ? json['combatants'] as List : const [])
        if (c is Map) Combatant.fromJson(Map<String, dynamic>.from(c)),
    ],
  );

  final int round;
  final String? activeCombatantId;
  final List<Combatant> combatants;

  Combatant? get active {
    for (final c in combatants) {
      if (c.id == activeCombatantId) return c;
    }
    return null;
  }

  Combatant? byId(String id) {
    for (final c in combatants) {
      if (c.id == id) return c;
    }
    return null;
  }

  bool get isEmpty => combatants.isEmpty;
}

class HitPointsChange {
  const HitPointsChange({
    required this.combatantId,
    this.delta,
    this.grantTemporary,
    this.setCurrent,
    this.setTemporary,
    this.entityId,
  });

  final String combatantId;

  final int? delta;

  final int? grantTemporary;

  final int? setCurrent;
  final int? setTemporary;
  final String? entityId;

  Map<String, Object?> toJson() => {
    'combatantId': combatantId,
    'hitPointsDelta': ?delta,
    'grantTemporaryHitPoints': ?grantTemporary,
    'setHitPointsCurrent': ?setCurrent,
    'setTemporaryHitPoints': ?setTemporary,
    'entityId': ?entityId,
  };
}
