import 'package:opentrpg_core/core/theme/icons.dart';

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

class RowHeader {
  const RowHeader({required this.id, this.feature, this.actionKind, this.icon});

  final String id;
  final String? feature;
  final PanelActionKind? actionKind;
  final AppIcons? icon;
}

sealed class PanelRow {
  const PanelRow(this.header);

  final RowHeader header;

  String get id => header.id;
  String? get feature => header.feature;
  PanelActionKind? get actionKind => header.actionKind;
  AppIcons? get icon => header.icon;
}

class CounterRow extends PanelRow {
  const CounterRow(super.header, {required this.remaining, required this.max});

  final int remaining;
  final int max;
}

class PoolRow extends PanelRow {
  const PoolRow(
    super.header, {
    required this.remaining,
    required this.max,
    required this.spend,
    required this.targets,
  });

  final int remaining;
  final int max;
  final PanelSpend spend;
  final List<PanelTarget> targets;
}

class DieRow extends PanelRow {
  const DieRow(
    super.header, {
    required this.die,
    required this.rollable,
    required this.crit,
    this.remaining,
    this.max,
  });

  final String die;
  final bool rollable;
  final bool crit;
  final int? remaining;
  final int? max;
}

class ActionRow extends PanelRow {
  const ActionRow(
    super.header, {
    required this.label,
    required this.available,
    required this.active,
    this.remaining,
    this.max,
  });

  final String label;
  final bool available;
  final bool active;
  final int? remaining;
  final int? max;
}

class NoteRow extends PanelRow {
  const NoteRow(super.header, {required this.text, this.values});

  final String text;
  final Map<String, String>? values;
}

class ListRow extends PanelRow {
  const ListRow(super.header, {required this.source, this.filter});

  final PanelListSource source;
  final String? filter;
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
