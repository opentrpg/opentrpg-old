import 'package:opentrpg_core/core/theme/icons.dart';

import 'panel_effects.dart';
import 'panel_json_reader.dart';
import 'panel_rows.dart';

const _actionKinds = {
  'action': PanelActionKind.action,
  'bonus': PanelActionKind.bonus,
  'reaction': PanelActionKind.reaction,
};
const _icons = {
  'rage': AppIcons.barbarian,
  'heal': AppIcons.heart,
  'shield': AppIcons.shield,
  'sword': AppIcons.sword,
  'fist': AppIcons.monk,
  'wind': AppIcons.fog,
  'star': AppIcons.sparkles,
  'book': AppIcons.book,
  'flame': AppIcons.flame,
  'moon': AppIcons.moon,
  'eye': AppIcons.eye,
  'music': AppIcons.bard,
  'paw': AppIcons.druid,
  'bolt': AppIcons.bolt,
  'dice': AppIcons.dice,
  'clock': AppIcons.clock,
  'target': AppIcons.pin,
};

RowHeader rowHeader(JsonObj o) => RowHeader(
  id: o.str('id'),
  feature: o.optStr('feature'),
  actionKind: o.optNamed('actionKind', _actionKinds),
  icon: o.optNamed('icon', _icons),
  resource: o.optStr('resource'),
  costResource: o.optObj('cost')?.str('resource'),
);

PanelUses usesOf(JsonObj o, String key) {
  final uses = o.obj(key);
  return PanelUses(max: uses.integer('max'), used: uses.integer('used'));
}

PanelUses? optUses(JsonObj o, String key) => o.has(key) ? usesOf(o, key) : null;

PanelRow parseBoxesRow(JsonObj o) => BoxesRow(
  rowHeader(o),
  uses: usesOf(o, 'uses'),
  label: o.optStr('label'),
  die: o.optStr('die'),
  effects: parseEffects(o),
);

PanelRow parseStateRow(JsonObj o) => StateRow(
  rowHeader(o),
  label: o.str('label'),
  available: o.flag('available'),
  active: o.flag('active'),
  effects: parseEffects(o),
  costUses: optUses(o, 'costUses'),
);

PanelRow parseTargetRow(JsonObj o) => TargetRow(
  rowHeader(o),
  label: o.str('label'),
  available: o.flag('available'),
  active: o.flag('active'),
  effects: parseEffects(o),
  targetName: o.optStr('targetName'),
  costUses: optUses(o, 'costUses'),
);

PanelRow parseStoredRollsRow(JsonObj o) => StoredRollsRow(
  rowHeader(o),
  rolls: [
    for (final (i, v) in (o.optList('rolls') ?? const []).indexed)
      v is int ? v : throw PanelParseException('${o.path}.rolls[$i] must be an int'),
  ],
  pending: o.has('rollsPending') && o.flag('rollsPending'),
  die: o.optStr('die'),
  uses: optUses(o, 'uses'),
);

PanelRow parseHitPointCastRow(JsonObj o) => HitPointCastRow(
  rowHeader(o),
  levels: [
    for (final (i, l) in (o.optList('levels') ?? const []).indexed)
      _castLevel(JsonObj.of(l, '${o.path}.levels[$i]')),
  ],
  fromLevel: o.optInt('fromLevel'),
  uses: optUses(o, 'uses'),
);

CastLevel _castLevel(JsonObj o) =>
    CastLevel(level: o.integer('level'), hitPoints: o.integer('hitPoints'));
