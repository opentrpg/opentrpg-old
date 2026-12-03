import 'package:opentrpg_core/core/characters/change_detail.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'character_format.dart';
import 'device_l10n.dart';
import 'dnd5e_change_request_types.dart';
import 'item_change_detail.dart';
import 'payload_format.dart';

export 'package:opentrpg_core/core/characters/change_detail.dart';

export 'dnd5e_change_request_types.dart' show Dnd5eChangeRequestType;

ChangeDetail describeChange(ChangeRequest request) =>
    describeDnd5eChange(request) ?? describeCoreChange(request)!;

ChangeDetail? describeDnd5eChange(ChangeRequest request) {
  final strings = deviceDnd5eL10n();
  final payload = request.payload;
  final before = request.before;
  return switch (request.type) {
    ChangeRequestType.editSheet => SheetChangeDetail(_sheetFields(strings, payload, before)),
    ChangeRequestType.addItem ||
    ChangeRequestType.customItem => describeItemChange(strings, payload, before),
    Dnd5eChangeRequestType.companion => SheetChangeDetail(
      _companionFields(strings, payload, before),
    ),
    Dnd5eChangeRequestType.itemEnhancement => SheetChangeDetail(
      _enhancementFields(strings, payload, before),
    ),
    Dnd5eChangeRequestType.retrainChoice => SheetChangeDetail([
      (
        label: payload['label'] is String
            ? payload['label'] as String
            : strings.changeDetailsRetrain,
        before: before?['summary'] is String ? before!['summary'] as String : null,
        after: payload['summary'] is String ? payload['summary'] as String : '—',
      ),
    ]),
    ChangeRequestType.removeItem || ChangeRequestType.adjustMoney => null,
    _ => PlainChangeDetail(describePayload(strings, payload)),
  };
}

List<FieldChange> _companionFields(
  Dnd5eLocalizations l,
  Map<String, dynamic> payload,
  Map<String, dynamic>? before,
) {
  String? text(Object? value) => value is String && value.isNotEmpty ? value : null;
  return [
    (
      label: l.changeDetailsBeast,
      before: text(before?['beastName']) ?? text(before?['beastIndex']),
      after: text(payload['beastName']) ?? text(payload['beastIndex']) ?? '—',
    ),
    (
      label: l.changeDetailsName,
      before: text(before?['name']),
      after: text(payload['name']) ?? '—',
    ),
    if (payload['ability'] != null || before?['ability'] != null)
      (
        label: l.changeDetailsCompanionAbility,
        before: text(before?['ability'])?.toUpperCase(),
        after: text(payload['ability'])?.toUpperCase() ?? '—',
      ),
    if (payload['archetype'] != null || before?['archetype'] != null)
      (
        label: l.changeDetailsCompanionArchetype,
        before: text(before?['archetype']),
        after: text(payload['archetype']) ?? '—',
      ),
    if (payload['hitDiceRolled'] != null)
      (
        label: l.changeDetailsCompanionHitDice,
        before: before?['hitDiceRolled']?.toString(),
        after: '${payload['hitDiceRolled']}',
      ),
  ];
}

List<FieldChange> _enhancementFields(
  Dnd5eLocalizations l,
  Map<String, dynamic> payload,
  Map<String, dynamic>? before,
) {
  String list(Object? value) {
    final options = [
      if (value is List)
        for (final o in value)
          if (o is String && o.isNotEmpty) o[0].toUpperCase() + o.substring(1).replaceAll('-', ' '),
    ];
    return options.isEmpty ? '—' : options.join(', ');
  }

  final item = payload['itemName'] is String
      ? payload['itemName'] as String
      : l.changeDetailsItemFallback;
  return [
    (
      label: l.changeDetailsEnhancements(item),
      before: before == null ? null : list(before['options']),
      after: list(payload['options']),
    ),
  ];
}

List<FieldChange> _sheetFields(
  Dnd5eLocalizations l,
  Map<String, dynamic> payload,
  Map<String, dynamic>? before,
) {
  final previousByLabel = {
    for (final e in (before ?? const <String, dynamic>{}).entries)
      payloadFieldLabel(l, e.key): describePayloadLine(l, e.key, e.value).value,
  };
  final fields = <FieldChange>[];
  for (final e in payload.entries) {
    if (e.key == 'baseAbilities') {
      fields.addAll(_abilityFields(l, payload['baseAbilities'], before?['baseAbilities']));
      continue;
    }
    final line = describePayloadLine(l, e.key, e.value);
    fields.add((label: line.label, before: previousByLabel[line.label], after: line.value));
  }
  return fields;
}

List<FieldChange> _abilityFields(Dnd5eLocalizations l, Object? after, Object? before) {
  if (after is! Map) return const [];
  String text(Object? score) {
    final value = scoreAsInt(score);
    if (value == null) return '—';
    return '$value (${formatModifier(abilityModifierOf(value))})';
  }

  return [
    for (final e in after.entries)
      (
        label: abilityName(l, '${e.key}'),
        before: before is Map && before.containsKey(e.key) ? text(before[e.key]) : null,
        after: text(e.value),
      ),
  ];
}
