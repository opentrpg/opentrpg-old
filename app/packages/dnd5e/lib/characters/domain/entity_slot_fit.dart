import 'package:opentrpg_core/features/items/data/models.dart';

import '../../items/dnd5e_item.dart';
import '../data/entity_models.dart';

String? installedInOf(CharacterItem item) {
  final value = item.system['installedIn'];
  return value is String && value.isNotEmpty ? value : null;
}

bool _ranged(EffectiveItem item) =>
    Dnd5eItem.of(item).properties.any((p) => p.toLowerCase() == 'ammunition') ||
    (item.subcategory?.toLowerCase().contains('ranged') ?? false);

bool fitsEntitySlot(EntitySlot slot, CharacterItem entry) {
  if (installedInOf(entry) != null) return false;
  final item = entry.effective;
  final weapon = item.category.toLowerCase() == 'weapon';
  if (slot.kinds.contains('weapon') && !weapon) return false;
  if (slot.kinds.isEmpty && !weapon) return false;
  final sub = item.subcategory?.toLowerCase() ?? '';
  if (slot.categories.isNotEmpty && !slot.categories.any((c) => sub.startsWith(c))) return false;
  return switch (slot.range) {
    'ranged' => _ranged(item),
    'melee' => !_ranged(item),
    _ => true,
  };
}

List<CharacterItem> entitySlotCandidates(EntitySlot slot, Iterable<CharacterItem> items) => [
  for (final item in items)
    if (fitsEntitySlot(slot, item)) item,
];
