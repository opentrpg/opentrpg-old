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
  counter,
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
  'counter': PanelEffectKind.counter,
};

enum PanelEndsOn { turn, encounter, rest }

enum PanelModifierKind { attackBonus, damageBonus }

class PanelModifier {
  const PanelModifier({required this.kind, required this.value, this.condition});

  factory PanelModifier.fromJson(JsonObj o) => PanelModifier(
    kind: o.named('kind', const {
      'attackBonus': PanelModifierKind.attackBonus,
      'damageBonus': PanelModifierKind.damageBonus,
    }),
    value: o.integer('value'),
    condition: o.optStr('conditionText'),
  );

  final PanelModifierKind kind;
  final int value;
  final String? condition;
}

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
    this.endsOn,
    this.spell,
    this.dice,
    this.baseDice,
    this.dicePerLevel,
    this.cap,
    this.bonusVs,
    this.modifiers = const [],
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
      endsOn: o.optNamed('endsOn', const {
        'turn': PanelEndsOn.turn,
        'encounter': PanelEndsOn.encounter,
        'rest': PanelEndsOn.rest,
      }),
      spell: o.optStr('spell'),
      dice: o.optStr('dice'),
      baseDice: o.optStr('baseDice'),
      dicePerLevel: o.optStr('dicePerLevel'),
      cap: o.optInt('cap'),
      bonusVs: o.optStr('bonusVs'),
      modifiers: [
        for (final (i, m) in (o.optList('modifiers') ?? const []).indexed)
          PanelModifier.fromJson(JsonObj.of(m, '${o.path}.modifiers[$i]')),
      ],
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
  final PanelEndsOn? endsOn;
  final String? spell;
  final String? dice;
  final String? baseDice;
  final String? dicePerLevel;
  final int? cap;
  final String? bonusVs;
  final List<PanelModifier> modifiers;

  bool get needsRolledValue =>
      (kind == PanelEffectKind.heal ||
          kind == PanelEffectKind.roll ||
          kind == PanelEffectKind.counter) &&
      expr != null &&
      min != max;

  bool get needsChoice => switch (kind) {
    PanelEffectKind.convert ||
    PanelEffectKind.recoverSlots ||
    PanelEffectKind.concentrate ||
    PanelEffectKind.spendSlotForDice => true,
    PanelEffectKind.spend => amount == null,
    _ => false,
  };
}

List<PanelEffect> parseEffects(JsonObj o) => [
  for (final (i, e) in (o.optList('effects') ?? const []).indexed)
    PanelEffect.fromJson(JsonObj.of(e, '${o.path}.effects[$i]')),
];
