import 'package:opentrpg_core/core/characters/change_detail.dart' show PayloadLine;

import '../../catalog/data/models.dart' show titleFromIndex;
import '../../i18n/glossary.dart' show goldCoinLabel;
import '../../l10n/dnd5e_l10n.dart';
import 'character_format.dart';

export 'package:opentrpg_core/core/characters/change_detail.dart' show PayloadLine;

String payloadFieldLabel(Dnd5eLocalizations l, String key) => switch (key) {
  'name' => l.payloadFormatName,
  'raceIndex' => l.payloadFormatRace,
  'subraceIndex' => l.payloadFormatSubrace,
  'backgroundIndex' => l.payloadFormatBackground,
  'alignment' => l.payloadFormatAlignment,
  'applyRacialBonuses' => l.payloadFormatApplyRacialBonuses,
  'hpMode' => l.payloadFormatHpMode,
  'baseAbilities' => l.payloadFormatBaseAbilities,
  'classes' => l.payloadFormatClasses,
  'proficiencies' => l.payloadFormatProficiencies,
  'spells' => l.payloadFormatSpells,
  'overrides' => l.payloadFormatOverrides,
  'notes' => l.payloadFormatNotes,
  'backstory' => l.payloadFormatBackstory,
  'personalityTraits' => l.payloadFormatPersonalityTraits,
  'ideals' => l.payloadFormatIdeals,
  'bonds' => l.payloadFormatBonds,
  'flaws' => l.payloadFormatFlaws,
  'backgroundDetail' => l.payloadFormatBackgroundDetail,
  'heightInches' => l.payloadFormatHeight,
  'weightPounds' => l.payloadFormatWeight,
  'copperPieces' => l.payloadFormatMoney,
  _ => key,
};

List<PayloadLine> describePayload(Dnd5eLocalizations l, Map<String, dynamic> payload) => [
  for (final e in payload.entries) describePayloadLine(l, e.key, e.value),
];

PayloadLine describePayloadLine(Dnd5eLocalizations l, String key, Object? value) =>
    (label: payloadFieldLabel(l, key), value: _format(l, key, value));

String _format(Dnd5eLocalizations l, String key, Object? value) {
  if (value == null) return '—';
  switch (key) {
    case 'copperPieces':
      if (value is num) return '${copperToGoldText(value.toInt())} $goldCoinLabel';
    case 'baseAbilities':
      if (value is Map) {
        return value.entries
            .map((e) => '${abilityAbbreviation(l, '${e.key}')} ${e.value}')
            .join(', ');
      }
    case 'classes':
      if (value is List) {
        return value.isEmpty
            ? l.payloadFormatNoneFeminine
            : value.map((e) => _classText(l, e)).join(', ');
      }
    case 'proficiencies':
      if (value is List) {
        return value.isEmpty
            ? l.payloadFormatNoneFeminine
            : value.map((e) => _proficiencyText(l, e)).join(', ');
      }
    case 'spells':
      if (value is List) {
        return value.isEmpty
            ? l.payloadFormatNoneMasculine
            : value.map((e) => _spellText(l, e)).join(', ');
      }
    case 'overrides':
      if (value is List) {
        return value.isEmpty
            ? l.payloadFormatNoneMasculine
            : value.map((e) => _overrideText(l, e)).join('; ');
      }
    case 'raceIndex' || 'subraceIndex' || 'backgroundIndex':
      if (value is String) return titleFromIndex(value);
    case 'alignment':
      if (value is String) return alignmentLabel(l, value);
    case 'hpMode':
      if (value == 'Average') return l.characterModelsHpModeAverage;
      if (value == 'Manual') return l.characterModelsHpModeManual;
  }
  return _generic(l, value);
}

String _generic(Dnd5eLocalizations l, Object? value) {
  if (value == null) return '—';
  if (value is bool) return value ? l.payloadFormatYes : l.payloadFormatNo;
  if (value is List) return value.isEmpty ? '—' : value.map((e) => _generic(l, e)).join(', ');
  if (value is Map) {
    return value.entries.map((e) => '${e.key}: ${_generic(l, e.value)}').join(', ');
  }
  return '$value';
}

String _classText(Dnd5eLocalizations l, Object? e) {
  if (e is! Map) return _generic(l, e);
  final sub = e['subclassIndex'];
  final base = '${titleFromIndex('${e['classIndex']}')} ${e['level']}';
  return sub == null ? base : '$base (${titleFromIndex('$sub')})';
}

String _proficiencyText(Dnd5eLocalizations l, Object? e) {
  if (e is! Map) return _generic(l, e);
  final key = '${e['key']}';
  final name = e['type'] == 'Skill' ? skillLabel(l, key, titleFromIndex(key)) : key;
  return e['expertise'] == true ? l.payloadFormatExpertise(name) : name;
}

String _spellText(Dnd5eLocalizations l, Object? e) {
  if (e is! Map) return _generic(l, e);
  final name = titleFromIndex('${e['spellIndex']}');
  return e['isPrepared'] == true ? l.payloadFormatPrepared(name) : name;
}

String _overrideText(Dnd5eLocalizations l, Object? e) {
  if (e is! Map) return _generic(l, e);
  final text = '${overrideFieldLabel(l, '${e['field']}')}: ${e['value']}';
  final note = e['note'];
  return note == null ? text : '$text ($note)';
}
