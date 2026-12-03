import 'package:flutter/foundation.dart';

import 'panel_effects.dart';
import 'panel_json_blocks.dart';
import 'panel_json_reader.dart';
import 'panel_rows.dart';

const _rowKinds = <String, PanelRow Function(JsonObj)>{
  'counter': _counter,
  'boxes': parseBoxesRow,
  'state': parseStateRow,
  'target': parseTargetRow,
  'storedRolls': parseStoredRollsRow,
  'hitPointCast': parseHitPointCastRow,
  'pool': _pool,
  'die': _die,
  'action': _action,
  'note': _note,
  'list': _list,
};

const _targetNames = {'self': PanelTarget.self, 'other': PanelTarget.other};
const _sources = {
  'classFeatures': PanelListSource.classFeatures,
  'rollTables': PanelListSource.rollTables,
  'spellbook': PanelListSource.spellbook,
  'beasts': PanelListSource.beasts,
};

List<PanelData> parsePanels(Object? json) {
  if (json is! List) throw const PanelParseException('panels must be a list');
  return [for (final (i, p) in json.indexed) _panelData(JsonObj.of(p, 'panels[$i]'))];
}

PanelData _panelData(JsonObj o) => PanelData(
  classIndex: o.str('classIndex'),
  subclassIndex: o.optStr('subclassIndex'),
  level: o.integer('level'),
  rows: [
    for (final (i, r) in o.list('rows').indexed) ?_readableRow(JsonObj.of(r, '${o.path}.rows[$i]')),
  ],
);

PanelRow? _readableRow(JsonObj o) {
  try {
    return _row(o);
  } on PanelParseException catch (e) {
    debugPrint('Skipping an unreadable class panel row: ${e.message}');
    return null;
  }
}

PanelRow _row(JsonObj o) {
  final kind = o.str('kind');
  final parse = _rowKinds[kind];
  if (parse == null) throw PanelParseException('${o.path}: unknown row kind "$kind"');
  final row = parse(o);
  if (row.feature == null && labelOf(row) == null && row is! NoteRow) {
    throw PanelParseException('${o.path}: a "$kind" row needs a feature for its title');
  }
  return row;
}

PanelRow _counter(JsonObj o) => CounterRow(rowHeader(o), uses: usesOf(o, 'uses'));

PanelSpend _spend(JsonObj o) => switch (o.map['spend']) {
  'slider' => const SliderSpend(),
  final int amount => FixedSpend(amount),
  final String text when int.tryParse(text) != null => FixedSpend(int.parse(text)),
  _ => throw PanelParseException('${o.path}.spend must be "slider" or an amount'),
};

PanelRow _pool(JsonObj o) => PoolRow(
  rowHeader(o),
  uses: usesOf(o, 'uses'),
  spend: _spend(o),
  targets: [
    for (final t in o.strings('targets'))
      _targetNames[t] ?? (throw PanelParseException('${o.path}.targets: bad "$t"')),
  ],
);

PanelRow _die(JsonObj o) => DieRow(
  rowHeader(o),
  die: o.str('die'),
  bonus: o.optStr('bonus'),
  crit: o.flag('crit'),
  uses: optUses(o, 'uses'),
);

PanelRow _action(JsonObj o) {
  final cost = o.optObj('cost');
  return ActionRow(
    rowHeader(o),
    label: o.str('label'),
    available: o.flag('available'),
    active: o.flag('active'),
    effects: parseEffects(o),
    cost: cost == null
        ? null
        : PanelCost(resource: cost.str('resource'), amount: cost.integer('amount')),
    costUses: optUses(o, 'costUses'),
    uses: optUses(o, 'uses'),
  );
}

Map<String, String>? _values(JsonObj o) {
  final values = o.optObj('values');
  return values == null
      ? null
      : {
          for (final e in values.map.entries)
            '${e.key}': e.value is String
                ? e.value as String
                : throw PanelParseException('${values.path}.${e.key} must be a String'),
        };
}

Map<String, String>? _valueLabels(JsonObj o, Map<String, String>? values) {
  if (values == null) return null;
  final labels = o.optObj('valueLabels');
  final missing = values.keys.where((k) => labels?.map[k] is! String);
  if (missing.isNotEmpty) {
    throw PanelParseException('${o.path}.valueLabels: no label for "${missing.first}"');
  }
  return {for (final k in values.keys) k: labels!.map[k]! as String};
}

PanelRow _note(JsonObj o) {
  final values = _values(o);
  return NoteRow(
    rowHeader(o),
    text: o.str('text'),
    values: values,
    valueLabels: _valueLabels(o, values),
  );
}

PanelRow _list(JsonObj o) {
  final values = _values(o);
  return ListRow(
    rowHeader(o),
    source: o.named('source', _sources),
    filter: o.optStr('filter'),
    values: values,
    valueLabels: _valueLabels(o, values),
    items: [
      for (final (i, item) in (o.optList('items') ?? const []).indexed)
        _item(JsonObj.of(item, '${o.path}.items[$i]')),
    ],
  );
}

PanelItem _item(JsonObj o) => PanelItem(
  id: o.str('id'),
  name: o.str('name'),
  detail: o.optStr('detail'),
  prepared: o.has('prepared') && o.flag('prepared'),
  description: o.has('description') ? o.strings('description').join('\n\n') : null,
);
