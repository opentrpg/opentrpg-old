part of 'panel_rows.dart';

class BoxesRow extends PanelRow {
  const BoxesRow(super.header, {required this.uses, this.label, this.die, this.effects = const []});

  static const maxBoxes = 8;

  final PanelUses uses;
  final String? label;
  final String? die;
  final List<PanelEffect> effects;

  bool get asBoxes => uses.max <= maxBoxes;
  bool get needsRolledValue => effects.any((e) => e.needsRolledValue);
}

class StateRow extends PanelRow {
  const StateRow(
    super.header, {
    required this.label,
    required this.available,
    required this.active,
    required this.effects,
    this.costUses,
  });

  final String label;
  final bool available;
  final bool active;
  final List<PanelEffect> effects;
  final PanelUses? costUses;

  PanelEffect? get state => effects.where((e) => e.kind == PanelEffectKind.state).firstOrNull;
  PanelEndsOn? get endsOn => state?.endsOn;
}

class TargetRow extends PanelRow {
  const TargetRow(
    super.header, {
    required this.label,
    required this.available,
    required this.active,
    required this.effects,
    this.targetName,
    this.costUses,
  });

  final String label;
  final bool available;
  final bool active;
  final List<PanelEffect> effects;
  final String? targetName;
  final PanelUses? costUses;

  PanelEffect? get concentration =>
      effects.where((e) => e.kind == PanelEffectKind.concentrate).firstOrNull;
}

class StoredRollsRow extends PanelRow {
  const StoredRollsRow(
    super.header, {
    required this.rolls,
    required this.pending,
    this.die,
    this.uses,
  });

  final List<int> rolls;
  final bool pending;
  final String? die;
  final PanelUses? uses;
}

class CastLevel {
  const CastLevel({required this.level, required this.hitPoints});

  final int level;
  final int hitPoints;
}

class HitPointCastRow extends PanelRow {
  const HitPointCastRow(super.header, {required this.levels, this.fromLevel, this.uses});

  final List<CastLevel> levels;
  final int? fromLevel;
  final PanelUses? uses;
}

List<PanelEffect> effectsOf(PanelRow row) => switch (row) {
  ActionRow(:final effects) ||
  BoxesRow(:final effects) ||
  StateRow(:final effects) ||
  TargetRow(:final effects) => effects,
  _ => const [],
};

String? labelOf(PanelRow row) => switch (row) {
  ActionRow(:final label) || StateRow(:final label) || TargetRow(:final label) => label,
  BoxesRow(:final label) => label,
  _ => null,
};
