import '../characters/models.dart'
    show
        CharacterClass,
        CharacterCondition,
        PendingRest,
        SpellPreparationReason,
        SpellSlot,
        classesLabel;
import '../l10n/dnd5e_localizations.dart';

Map<String, dynamic>? _map(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;

String _str(Object? value, [String fallback = '']) {
  if (value == null) return fallback;
  return value is String ? value : value.toString();
}

String? _strOrNull(Object? value) {
  final text = _str(value);
  return text.isEmpty ? null : text;
}

int? _int(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool _bool(Object? value) => value == true || value == 'true';

List<T> _objects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return [
    for (final e in value)
      if (e is Map) parse(Map<String, dynamic>.from(e)),
  ];
}

class PartyMember {
  const PartyMember({
    required this.id,
    required this.name,
    this.ownerUserId,
    this.ownerDisplayName,
    this.portraitUrl,
    this.classes = const [],
    this.level = 0,
    this.hitPointsCurrent = 0,
    this.hitPointsMax = 0,
    this.temporaryHitPoints = 0,
    this.armorClass = 10,
    this.initiative = 0,
    this.passivePerception = 10,
    this.speed = 30,
    this.conditions = const [],
    this.exhaustionLevel = 0,
    this.deathSaveSuccesses = 0,
    this.deathSaveFailures = 0,
    this.isDead = false,
    this.concentratingOnSpellIndex,
    this.inspiration = false,
    required this.inspirationMax,
    this.spellSlots = const [],
    this.pactSlots,
    this.pendingRest,
    this.pendingLevelUpTo,
    this.spellPreparationPending = false,
    this.spellPreparationReason,
    this.version = 0,
    this.raw = const {},
  });

  factory PartyMember.fromJson(Map<String, dynamic> json) {
    final classes = _objects(json['classes'], CharacterClass.fromJson);
    final pact = _map(json['pactSlots']);
    return PartyMember(
      id: _str(json['id']),
      name: _str(json['name']),
      ownerUserId: _strOrNull(json['ownerUserId']),
      ownerDisplayName: _strOrNull(json['ownerDisplayName']),
      portraitUrl: _strOrNull(json['portraitUrl']),
      classes: classes,
      level: _int(json['level']) ?? classes.fold<int>(0, (sum, c) => sum + c.level),
      hitPointsCurrent: _int(json['hitPointsCurrent']) ?? 0,
      hitPointsMax: _int(json['hitPointsMax']) ?? 0,
      temporaryHitPoints: _int(json['temporaryHitPoints']) ?? 0,
      armorClass: _int(json['armorClass']) ?? 10,
      initiative: _int(json['initiative']) ?? 0,
      passivePerception: _int(json['passivePerception']) ?? 10,
      speed: _int(json['speed']) ?? 30,
      conditions: _objects(json['conditions'], CharacterCondition.fromJson),
      exhaustionLevel: _int(json['exhaustionLevel']) ?? 0,
      deathSaveSuccesses: _int(json['deathSaveSuccesses']) ?? 0,
      deathSaveFailures: _int(json['deathSaveFailures']) ?? 0,
      isDead: _bool(json['isDead']),
      concentratingOnSpellIndex: _strOrNull(json['concentratingOnSpellIndex']),
      inspiration: _bool(json['inspiration']),
      inspirationMax:
          _int(json['inspirationMax']) ?? (throw const FormatException('inspirationMax')),
      spellSlots: _objects(json['spellSlots'], SpellSlot.fromJson),
      pactSlots: pact == null ? null : SpellSlot.fromJson(pact),
      pendingRest: _map(json['pendingRest']) == null
          ? null
          : PendingRest.fromJson(_map(json['pendingRest'])!),
      pendingLevelUpTo: _int(json['pendingLevelUpTo']),
      spellPreparationPending: _bool(json['spellPreparationPending']),
      spellPreparationReason: SpellPreparationReason.fromApi(json['spellPreparationReason']),
      version: _int(json['version']) ?? 0,
      raw: json,
    );
  }

  final String id;
  final String name;

  final String? ownerUserId;
  final String? ownerDisplayName;
  final String? portraitUrl;
  final List<CharacterClass> classes;
  final int level;
  final int version;
  final Map<String, dynamic> raw;
  final int hitPointsCurrent;
  final int hitPointsMax;
  final int temporaryHitPoints;
  final int armorClass;
  final int initiative;
  final int passivePerception;
  final int speed;
  final List<CharacterCondition> conditions;
  final int exhaustionLevel;
  final int deathSaveSuccesses;
  final int deathSaveFailures;
  final bool isDead;
  final String? concentratingOnSpellIndex;
  final bool inspiration;
  final int inspirationMax;
  final List<SpellSlot> spellSlots;
  final SpellSlot? pactSlots;

  final PendingRest? pendingRest;

  final int? pendingLevelUpTo;

  final bool spellPreparationPending;
  final SpellPreparationReason? spellPreparationReason;

  bool get isDown => hitPointsCurrent <= 0;
}

String memberClassesLabel(PartyMember m, Dnd5eLocalizations l) =>
    m.classes.isEmpty ? l.partyMemberNoClass : classesLabel(m.classes);
