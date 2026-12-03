import 'panel_json_reader.dart';
import 'panel_rows.dart';

enum PanelEffectKind {
  spend,
  heal,
  convert,
  recoverSlots,
  roll,
  state,
  concentrate,
  spendSlotForDice,
}

const _effectKinds = {
  'spend': PanelEffectKind.spend,
  'heal': PanelEffectKind.heal,
  'convert': PanelEffectKind.convert,
  'recoverSlots': PanelEffectKind.recoverSlots,
  'roll': PanelEffectKind.roll,
  'state': PanelEffectKind.state,
  'concentrate': PanelEffectKind.concentrate,
  'spendSlotForDice': PanelEffectKind.spendSlotForDice,
};

class PanelEffect {
  const PanelEffect({
    required this.kind,
    required this.crit,
    this.resource,
    this.amount,
    this.expr,
    this.min,
    this.max,
    this.target,
    this.from,
    this.to,
    this.table,
    this.budget,
    this.maxSlotLevel,
    this.label,
    this.compareOp,
    this.compareValue,
    this.key,
    this.rounds,
    this.spell,
    this.baseDice,
    this.dicePerLevel,
    this.cap,
    this.bonusVs,
  });

  factory PanelEffect.fromJson(JsonObj o) {
    final table = o.optObj('table');
    return PanelEffect(
      kind: o.named('kind', _effectKinds),
      crit: o.flag('crit'),
      resource: o.optStr('resource'),
      amount: o.optInt('amount'),
      expr: o.optStr('expr'),
      min: o.optInt('min'),
      max: o.optInt('max'),
      target: o.optNamed('target', const {'self': PanelTarget.self, 'other': PanelTarget.other}),
      from: o.optStr('from'),
      to: o.optStr('to'),
      table: table == null
          ? null
          : {
              for (final e in table.map.entries)
                int.tryParse('${e.key}') ??
                    (throw PanelParseException(
                      '${table.path}: bad level "${e.key}"',
                    )): e.value is int
                    ? e.value as int
                    : throw PanelParseException('${table.path}.${e.key} must be an int'),
            },
      budget: o.optInt('budget'),
      maxSlotLevel: o.optInt('maxSlotLevel'),
      label: o.optStr('label'),
      compareOp: o.optStr('compareOp'),
      compareValue: o.optInt('compareValue'),
      key: o.optStr('key'),
      rounds: o.optInt('rounds'),
      spell: o.optStr('spell'),
      baseDice: o.optStr('baseDice'),
      dicePerLevel: o.optStr('dicePerLevel'),
      cap: o.optInt('cap'),
      bonusVs: o.optStr('bonusVs'),
    );
  }

  final PanelEffectKind kind;
  final bool crit;
  final String? resource;
  final int? amount;
  final String? expr;
  final int? min;
  final int? max;
  final PanelTarget? target;
  final String? from;
  final String? to;
  final Map<int, int>? table;
  final int? budget;
  final int? maxSlotLevel;
  final String? label;
  final String? compareOp;
  final int? compareValue;
  final String? key;
  final int? rounds;
  final String? spell;
  final String? baseDice;
  final String? dicePerLevel;
  final int? cap;
  final String? bonusVs;

  bool get needsRolledValue =>
      (kind == PanelEffectKind.heal || kind == PanelEffectKind.roll) && expr != null && min != max;

  bool get needsChoice => switch (kind) {
    PanelEffectKind.convert ||
    PanelEffectKind.recoverSlots ||
    PanelEffectKind.spendSlotForDice => true,
    PanelEffectKind.spend => amount == null,
    _ => false,
  };

  bool get choiceSupported => needsChoice && kind != PanelEffectKind.convert;
}

List<PanelEffect> parseEffects(JsonObj o) => [
  for (final (i, e) in (o.optList('effects') ?? const []).indexed)
    PanelEffect.fromJson(JsonObj.of(e, '${o.path}.effects[$i]')),
];
