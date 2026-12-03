import 'package:opentrpg_core/core/theme/icons.dart';

import 'panel_effects.dart';

part 'panel_block_rows.dart';

enum PanelActionKind { action, bonus, reaction }

enum PanelListSource { classFeatures, rollTables, spellbook, beasts }

enum PanelTarget { self, other }

sealed class PanelSpend {
  const PanelSpend();
}

class SliderSpend extends PanelSpend {
  const SliderSpend();
}

class FixedSpend extends PanelSpend {
  const FixedSpend(this.amount);

  final int amount;
}

class PanelUses {
  const PanelUses({required this.max, required this.used});

  final int max;
  final int used;

  int get remaining => max - used;
}

class PanelCost {
  const PanelCost({required this.resource, required this.amount});

  final String resource;
  final int amount;
}

class RowHeader {
  const RowHeader({
    required this.id,
    this.feature,
    this.actionKind,
    this.icon,
    this.resource,
    this.costResource,
  });

  final String id;
  final String? feature;
  final String? resource;
  final String? costResource;
  final PanelActionKind? actionKind;
  final AppIcons? icon;
}

sealed class PanelRow {
  const PanelRow(this.header);

  final RowHeader header;

  String get id => header.id;
  String? get feature => header.feature;
  String? get resource => header.resource;
  PanelActionKind? get actionKind => header.actionKind;
  AppIcons? get icon => header.icon;
}

class CounterRow extends PanelRow {
  const CounterRow(super.header, {required this.uses});

  final PanelUses uses;
}

class PoolRow extends PanelRow {
  const PoolRow(super.header, {required this.uses, required this.spend, required this.targets});

  final PanelUses uses;
  final PanelSpend spend;
  final List<PanelTarget> targets;

  int get remaining => uses.remaining;
}

class DieRow extends PanelRow {
  const DieRow(super.header, {required this.die, required this.crit, this.bonus, this.uses});

  final String die;
  final String? bonus;
  final bool crit;
  final PanelUses? uses;

  String get expression {
    final value = int.tryParse(bonus ?? '0') ?? 0;
    final dice = die.startsWith('d') ? '1$die' : die;
    return switch (value) {
      0 => dice,
      > 0 => '$dice+$value',
      _ => '$dice$value',
    };
  }
}

class ActionRow extends PanelRow {
  const ActionRow(
    super.header, {
    required this.label,
    required this.available,
    required this.active,
    required this.effects,
    this.cost,
    this.costUses,
    this.uses,
  });

  final String label;
  final bool available;
  final bool active;
  final PanelCost? cost;
  final PanelUses? costUses;
  final PanelUses? uses;
  final List<PanelEffect> effects;

  bool get endable =>
      effects.any((e) => e.kind == PanelEffectKind.state || e.kind == PanelEffectKind.concentrate);
  bool get needsChoice => effects.any((e) => e.needsChoice);
  bool get needsRolledValue => effects.any((e) => e.needsRolledValue);
}

class NoteRow extends PanelRow {
  const NoteRow(super.header, {required this.text, this.values, this.valueLabels});

  final String text;
  final Map<String, String>? values;
  final Map<String, String>? valueLabels;
}

class PanelItem {
  const PanelItem({
    required this.id,
    required this.name,
    this.detail,
    this.prepared = false,
    this.description,
  });

  final String id;
  final String name;
  final String? detail;
  final bool prepared;
  final String? description;
}

class ListRow extends PanelRow {
  const ListRow(
    super.header, {
    required this.source,
    this.filter,
    this.values,
    this.valueLabels,
    this.items = const [],
  });

  final PanelListSource source;
  final String? filter;
  final Map<String, String>? values;
  final Map<String, String>? valueLabels;
  final List<PanelItem> items;
}

class PanelData {
  const PanelData({
    required this.classIndex,
    required this.level,
    required this.rows,
    this.subclassIndex,
  });

  final String classIndex;
  final String? subclassIndex;
  final int level;
  final List<PanelRow> rows;
}
