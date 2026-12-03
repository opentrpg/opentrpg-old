import 'package:opentrpg_core/core/theme/icons.dart';

import 'panel_effects.dart';
import 'panel_json_reader.dart';
import 'panel_rows.dart';

const _rowKinds = <String, PanelRow Function(JsonObj)>{
  'counter': _counter,
  'pool': _pool,
  'die': _die,
  'action': _action,
  'note': _note,
  'list': _list,
};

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
  rows: [for (final (i, r) in o.list('rows').indexed) _row(JsonObj.of(r, '${o.path}.rows[$i]'))],
);

PanelRow _row(JsonObj o) {
  final kind = o.str('kind');
  final parse = _rowKinds[kind];
  if (parse == null) throw PanelParseException('${o.path}: unknown row kind "$kind"');
  final row = parse(o);
  if (row.feature == null && row is! ActionRow && row is! NoteRow) {
    throw PanelParseException('${o.path}: a "$kind" row needs a feature for its title');
  }
  return row;
}

RowHeader _header(JsonObj o) => RowHeader(
  id: o.str('id'),
  feature: o.optStr('feature'),
  actionKind: o.optNamed('actionKind', _actionKinds),
  icon: o.optNamed('icon', _icons),
  resource: o.optStr('resource'),
);

PanelUses _usesOf(JsonObj o, String key) {
  final uses = o.obj(key);
  return PanelUses(max: uses.integer('max'), used: uses.integer('used'));
}

PanelUses _uses(JsonObj o) => _usesOf(o, 'uses');

PanelUses? _optUses(JsonObj o, [String key = 'uses']) => o.has(key) ? _usesOf(o, key) : null;

PanelRow _counter(JsonObj o) => CounterRow(_header(o), uses: _uses(o));

PanelSpend _spend(JsonObj o) => switch (o.map['spend']) {
  'slider' => const SliderSpend(),
  final int amount => FixedSpend(amount),
  final String text when int.tryParse(text) != null => FixedSpend(int.parse(text)),
  _ => throw PanelParseException('${o.path}.spend must be "slider" or an amount'),
};

PanelRow _pool(JsonObj o) => PoolRow(
  _header(o),
  uses: _uses(o),
  spend: _spend(o),
  targets: [
    for (final t in o.strings('targets'))
      _targetNames[t] ?? (throw PanelParseException('${o.path}.targets: bad "$t"')),
  ],
);

PanelRow _die(JsonObj o) => DieRow(
  _header(o),
  die: o.str('die'),
  bonus: o.optStr('bonus'),
  crit: o.flag('crit'),
  uses: _optUses(o),
);

PanelRow _action(JsonObj o) {
  final cost = o.optObj('cost');
  return ActionRow(
    _header(o),
    label: o.str('label'),
    available: o.flag('available'),
    active: o.flag('active'),
    effects: parseEffects(o),
    cost: cost == null
        ? null
        : PanelCost(resource: cost.str('resource'), amount: cost.integer('amount')),
    costUses: _optUses(o, 'costUses'),
    uses: _optUses(o),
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
    _header(o),
    text: o.str('text'),
    values: values,
    valueLabels: _valueLabels(o, values),
  );
}

PanelRow _list(JsonObj o) {
  final values = _values(o);
  return ListRow(
    _header(o),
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
