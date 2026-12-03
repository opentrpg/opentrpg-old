import 'package:opentrpg_core/core/characters/models.dart';

import '../data/entity/entity_occupancy.dart';

import '../ui/combat/panel/panel_rows.dart' show PanelData;
import 'character_counter.dart';
import 'character_resource.dart';
import 'counter_action.dart';
import 'combat_panels.dart';
import 'combat_attack.dart';
import 'json_support.dart';
import 'sheet_stats.dart';

class CombatSummary {
  const CombatSummary({
    this.attacks = const [],
    this.spellSlots = const [],
    this.pactSlots,
    this.resources = const [],
    this.quickConsumables = const [],
    this.panels = const [],
    this.panelErrors = const [],
    this.onceSinceLongRest = const [],
    this.entity,
    this.counters = const [],
    this.counterActions = const [],
  });
  factory CombatSummary.fromJson(Object? raw) {
    final json = jsonMap(raw);
    if (json == null) return const CombatSummary();
    final pact = jsonMap(json['pactSlots']);
    final parsed = parseCombatPanels(json['panels']);
    return CombatSummary(
      attacks: jsonObjects(json['attacks'], CombatAttack.fromJson),
      spellSlots: jsonObjects(json['spellSlots'], SpellSlot.fromJson),
      pactSlots: pact == null ? null : SpellSlot.fromJson(pact),
      resources: jsonObjects(json['resources'], CharacterResource.fromJson),
      quickConsumables: jsonObjects(json['quickConsumables'], QuickConsumable.fromJson),
      panels: parsed.panels,
      panelErrors: parsed.errors,
      onceSinceLongRest: jsonObjects(json['onceSinceLongRest'], OnceSinceLongRest.fromJson),
      entity: EntityCombatInfo.maybeFromJson(json['entity']),
      counters: jsonObjects(json['counters'], CharacterCounter.fromJson),
      counterActions: jsonObjects(json['counterActions'], CounterAction.fromJson),
    );
  }
  final List<CombatAttack> attacks;
  final List<SpellSlot> spellSlots;
  final SpellSlot? pactSlots;
  final List<CharacterResource> resources;
  final List<QuickConsumable> quickConsumables;
  final List<PanelData> panels;
  final List<PanelLoadError> panelErrors;
  final List<OnceSinceLongRest> onceSinceLongRest;
  final EntityCombatInfo? entity;
  final List<CharacterCounter> counters;
  final List<CounterAction> counterActions;
  List<CounterAction> actionsOf(String counterKey) => [
    for (final a in counterActions)
      if (a.counter == counterKey) a,
  ];
  List<CharacterCounter> listeningTo(CounterEvent event) => [
    for (final c in counters)
      if (c.listensTo(event)) c,
  ];
  PanelData? serverPanelOf(String classIndex) {
    for (final p in panels) {
      if (p.classIndex == classIndex) return p;
    }
    return null;
  }

  PanelLoadError? panelErrorOf(String classIndex) {
    for (final e in panelErrors) {
      if (e.classIndex == classIndex) return e;
    }
    return null;
  }
}

enum SpellCastCost {
  cantrip,

  ritual,

  use,

  slot,

  pactSlot,

  hitPoints;

  static SpellCastCost fromApi(Object? value) => switch (value) {
    'cantrip' => cantrip,
    'ritual' => ritual,
    'use' => use,
    'pactSlot' => pactSlot,
    'hitPoints' => hitPoints,
    _ => slot,
  };
}

class SpellCastResult {
  const SpellCastResult({
    required this.character,
    required this.cost,
    this.slotLevel,
    this.usesLeft,
    this.hitPointsLost,
  });
  factory SpellCastResult.fromJson(Map<String, dynamic> json) => SpellCastResult(
    character: CharacterDetail.fromJson(Map<String, dynamic>.from(json['character'] as Map)),
    cost: SpellCastCost.fromApi(json['cost']),
    slotLevel: jsonInt(json['slotLevel']),
    usesLeft: jsonInt(json['usesLeft']),
    hitPointsLost: jsonInt(json['hitPointsLost']),
  );
  final CharacterDetail character;
  final SpellCastCost cost;
  final int? slotLevel;
  final int? usesLeft;
  final int? hitPointsLost;
}

class DamageOutcome {
  const DamageOutcome({
    this.characterId = '',
    this.damage = 0,
    this.hitPointsCurrent = 0,
    this.concentratingOn,
    this.concentrationCheckDc,
    this.concentrationEnded = false,
  });
  factory DamageOutcome.fromJson(Map<String, dynamic> json) => DamageOutcome(
    characterId: jsonStr(json['characterId']),
    damage: jsonInt(json['damage']) ?? 0,
    hitPointsCurrent: jsonInt(json['hitPointsCurrent']) ?? 0,
    concentratingOn: jsonStrOrNull(json['concentratingOn']),
    concentrationCheckDc: jsonInt(json['concentrationCheckDc']),
    concentrationEnded: jsonBool(json['concentrationEnded']),
  );
  final String characterId;
  final int damage;
  final int hitPointsCurrent;
  final String? concentratingOn;
  final int? concentrationCheckDc;
  final bool concentrationEnded;
  bool get affectsConcentration => concentrationCheckDc != null || concentrationEnded;
}

class DamageResult {
  const DamageResult({required this.character, required this.outcome});
  final CharacterDetail character;
  final DamageOutcome outcome;
}
