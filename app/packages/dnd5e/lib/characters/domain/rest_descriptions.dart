import 'package:opentrpg_core/core/characters/json_parsing.dart';
import 'package:opentrpg_core/core/characters/rest_models.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../l10n/dnd5e_l10n.dart';

abstract final class Dnd5eRest {
  static const short = 'short';
  static const long = 'long';
}

Map<String, int> hitDiceMap(Object? value) {
  final dice = jsonMap(value) ?? const {};
  return {
    for (final e in dice.entries)
      if ((jsonInt(e.value) ?? 0) > 0) e.key: jsonInt(e.value)!,
  };
}

Map<String, int> restHitDice(PendingRest rest) => hitDiceMap(rest.payload['hitDice']);

List<RestOption> dnd5eRestOptions(Dnd5eLocalizations l) => [
  RestOption(key: Dnd5eRest.short, label: l.restKindShort, icon: AppIcons.campfire),
  RestOption(key: Dnd5eRest.long, label: l.restKindLong, icon: AppIcons.moon),
];

String _names(Object? items) =>
    [for (final item in items is List ? items : const []) jsonStr(jsonMap(item)?['name'])]
        .join(', ');

List<String> restReplacements(Dnd5eLocalizations l, PendingRest rest) => [
  for (final r
      in rest.payload['replacements'] is List ? rest.payload['replacements'] as List : const [])
    if (jsonMap(r) case final replacement?)
      l.restDescriptionReplacement(
        _names(replacement['replaced']),
        _names(replacement['selected']),
      ),
];

String describeDnd5eRest(Dnd5eLocalizations l, PendingRest rest) {
  final count = restHitDice(rest).values.fold(0, (sum, n) => sum + n);
  final base = rest.kind == Dnd5eRest.long
      ? l.restDescriptionLong
      : count == 0
      ? l.restDescriptionShort
      : l.restDescriptionShortDice(count);
  final replacements = restReplacements(l, rest);
  return replacements.isEmpty
      ? base
      : l.restDescriptionWithReplacements(base, replacements.join(', '));
}
