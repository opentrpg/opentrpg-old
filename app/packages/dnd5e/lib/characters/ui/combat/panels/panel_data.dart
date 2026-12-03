import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dnd5e_characters_controller.dart';
import '../../../models.dart';
import '../resources_section.dart' show resourcesOf;

int? panelInt(Object? value) =>
    value is num ? value.toInt() : (value is String ? int.tryParse(value) : null);

Map<String, dynamic> panelMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

({int max, int used}) panelUses(Object? value) {
  final map = panelMap(value);
  return (max: panelInt(map['max']) ?? 0, used: panelInt(map['used']) ?? 0);
}

List<String> panelStrings(Object? value) =>
    value is List ? [for (final e in value) '$e'] : const [];

Dnd5eCharacterController panelController(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

CharacterResource? findResource(CharacterDetail character, String key, [String? nameFragment]) {
  final resources = resourcesOf(character);
  for (final r in resources) {
    if (r.key == key) return r;
  }
  if (nameFragment == null) return null;
  final fragment = nameFragment.toLowerCase();
  for (final r in resources) {
    if (r.name.toLowerCase().contains(fragment)) return r;
  }
  return null;
}

const unlimitedUses = 999;

int remainingOf(CharacterResource? resource) =>
    resource == null ? 0 : (resource.max - resource.used).clamp(0, resource.max);

String usesText(CharacterResource resource) =>
    resource.max >= unlimitedUses ? '∞' : '${remainingOf(resource)} / ${resource.max}';
