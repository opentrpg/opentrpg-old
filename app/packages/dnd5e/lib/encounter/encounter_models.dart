import '../session/party_models.dart';

// Hand-written models of the fight in progress (phase 45,
// `/api/v1/systems/dnd5e/campaigns/{id}/encounter`). Parsers are tolerant:
// missing fields fall back to neutral values.

int? _int(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _str(Object? value) => value is String && value.isNotEmpty ? value : null;

/// How a combatant stands towards the party. Players' characters are always
/// [ally]; creatures start as [enemy] and NPCs as [neutral].
enum Attitude {
  ally('Ally', 'Aliado', 'Aliados'),
  neutral('Neutral', 'Neutral', 'Neutrales'),
  enemy('Enemy', 'Enemigo', 'Enemigos');

  const Attitude(this.apiValue, this.label, this.plural);

  final String apiValue;
  final String label;
  final String plural;

  static Attitude parse(Object? value) =>
      values.firstWhere((a) => a.apiValue == value, orElse: () => Attitude.neutral);
}

/// One participant of the fight, in turn order.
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
    );
  }

  final String id;
  final bool isCreature;
  final String name;
  final String? characterId;
  final String? creatureIndex;

  /// The initiative roll, or null while it has not been rolled.
  final int? initiative;
  final int initiativeBonus;
  final Attitude attitude;
  final String? portraitFileId;
  final String? portraitUrl;
  final int armorClass;
  final int hitPointsMax;
  final int hitPointsCurrent;
  final int temporaryHitPoints;

  /// At 0 hit points: a creature is dead, a character is dying.
  final bool isDown;

  /// The character as the party shows it (null for creatures).
  final PartyMember? character;

  bool get isCharacter => !isCreature;

  /// A character without owner (a non-player character of the DM).
  bool get isNpc => isCharacter && character?.ownerUserId == null;

  /// "Monstruo", "PNJ" or "Personaje".
  String get kindLabel => isCreature
      ? 'Monstruo'
      : isNpc
      ? 'PNJ'
      : 'Personaje';

  /// The players' characters are always allies; the rest can change.
  bool get attitudeEditable => isCreature || isNpc;

  /// "JG" for "Jefe goblin", "M" for "Mirela", "BO" for "Bandido 2".
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    final letters = words.where((w) => RegExp(r'^\p{L}', unicode: true).hasMatch(w)).toList();
    if (letters.isEmpty) return words.first.substring(0, 1);
    if (letters.length == 1) return letters.first.substring(0, 1).toUpperCase();
    return (letters[0].substring(0, 1) + letters[1].substring(0, 1)).toUpperCase();
  }
}

/// The fight of the campaign: round, whose turn it is and the combatants in
/// turn order. With no fight, round 1 and no combatants.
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

/// One hit point change of `POST /encounter/hit-points`. See
/// `CombatantHitPointsChange` on the server for the order they apply in.
class HitPointsChange {
  const HitPointsChange({
    required this.combatantId,
    this.delta,
    this.grantTemporary,
    this.setCurrent,
    this.setTemporary,
  });

  final String combatantId;

  /// Negative: damage (temporary hit points first). Positive: healing.
  final int? delta;

  /// Temporary hit points that do not stack: the higher stays.
  final int? grantTemporary;

  /// Exact values, for an undo.
  final int? setCurrent;
  final int? setTemporary;

  Map<String, Object?> toJson() => {
    'combatantId': combatantId,
    'hitPointsDelta': ?delta,
    'grantTemporaryHitPoints': ?grantTemporary,
    'setHitPointsCurrent': ?setCurrent,
    'setTemporaryHitPoints': ?setTemporary,
  };
}
