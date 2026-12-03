import 'package:opentrpg_core/core/theme/icons.dart';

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
  if (row.feature == null && row is! ActionRow) {
    throw PanelParseException('${o.path}: a "$kind" row needs a feature for its title');
  }
  return row;
}

RowHeader _header(JsonObj o) {
  final key = o.optStr('icon');
  return RowHeader(
    id: o.str('id'),
    feature: o.optStr('feature'),
    actionKind: o.optNamed('actionKind', _actionKinds),
    icon: key == null
        ? null
        : AppIcons.values.where((i) => i.file == key).firstOrNull ??
              (throw PanelParseException('${o.path}.icon: unknown icon "$key"')),
  );
}

PanelRow _counter(JsonObj o) =>
    CounterRow(_header(o), remaining: o.integer('remaining'), max: o.integer('max'));

PanelRow _pool(JsonObj o) => PoolRow(
  _header(o),
  remaining: o.integer('remaining'),
  max: o.integer('max'),
  spend: switch (o.map['spend']) {
    'slider' => const SliderSpend(),
    final int amount => FixedSpend(amount),
    _ => throw PanelParseException('${o.path}.spend must be "slider" or an int'),
  },
  targets: [
    for (final t in o.list('targets'))
      _targetNames['$t'] ?? (throw PanelParseException('${o.path}.targets: bad "$t"')),
  ],
);

PanelRow _die(JsonObj o) => DieRow(
  _header(o),
  die: o.str('die'),
  rollable: o.flag('rollable'),
  crit: o.flag('crit'),
  remaining: o.optInt('remaining'),
  max: o.optInt('max'),
);

PanelRow _action(JsonObj o) => ActionRow(
  _header(o),
  label: o.str('label'),
  available: o.flag('available'),
  active: o.flag('active'),
  remaining: o.optInt('remaining'),
  max: o.optInt('max'),
);

PanelRow _note(JsonObj o) => NoteRow(
  _header(o),
  text: o.str('text'),
  values: o.map.containsKey('values')
      ? {for (final e in o.obj('values').map.entries) '${e.key}': '${e.value}'}
      : null,
);

PanelRow _list(JsonObj o) =>
    ListRow(_header(o), source: o.named('source', _sources), filter: o.optStr('filter'));
