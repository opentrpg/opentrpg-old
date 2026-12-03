import 'package:opentrpg_core/features/items/data/models.dart' show CharacterItem;

import '../../catalog/data/models.dart' show ReferenceEntry;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';

typedef ProficiencyGroupRow = ({String key, bool expertise, List<ProficiencySource> sources});

String proficiencySourceLabel(Dnd5eLocalizations l, ProficiencySource source) => switch (source) {
  ProficiencySource.manual => l.proficienciesSourceManual,
  _ => source.labelOf(l).toLowerCase(),
};

String armorWeaponProficiencyName(Dnd5eLocalizations l, String key) {
  final normalized = catalogKeyOf(key);
  final label = armorWeaponProficiencyLabel(l, normalized);
  if (label != null) return label;
  return _titled(key);
}

String _titled(String key) {
  final text = key.replaceAll('-', ' ').trim();
  return text.isEmpty ? key : '${text[0].toUpperCase()}${text.substring(1)}';
}

bool carriesTool(List<CharacterItem> items, String key, String? toolName) {
  final wanted = {catalogKeyOf(key), if (toolName != null) catalogKeyOf(toolName)};
  for (final item in items) {
    final index = item.templateIndex;
    if (index != null && index.isNotEmpty) {
      if (catalogKeyOf(index) == catalogKeyOf(key)) return true;
      if (!item.hasOverrides) continue;
    }
    for (final name in [item.effective.name, ?item.templateName]) {
      if (name.trim().isNotEmpty && wanted.contains(catalogKeyOf(name))) return true;
    }
  }
  return false;
}

class ProficiencyReferenceIndex {
  const ProficiencyReferenceIndex(this.byIndex);

  final Map<String, ReferenceEntry>? byIndex;

  ReferenceEntry? entryOf(String key) {
    final entries = byIndex;
    if (entries == null) return null;
    final direct = entries[key];
    if (direct != null) return direct;
    final wanted = catalogKeyOf(key);
    for (final e in entries.values) {
      if (catalogKeyOf(e.index) == wanted || catalogKeyOf(e.name) == wanted) return e;
    }
    return null;
  }

  String nameOf(String key) {
    final name = entryOf(key)?.name;
    if (name != null && name.trim().isNotEmpty) return name;
    return _titled(key);
  }
}
