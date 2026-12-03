import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/data/models.dart' show ReferenceKinds;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'proficiency_row.dart';
import 'proficiency_support.dart';

export 'proficiency_support.dart';

class ProficienciesSection extends ConsumerWidget {
  const ProficienciesSection({super.key, required this.character});

  final CharacterDetail character;

  static const _types = [
    ProficiencyType.armor,
    ProficiencyType.weapon,
    ProficiencyType.tool,
    ProficiencyType.language,
  ];

  static String _title(Dnd5eLocalizations l, ProficiencyType type) => switch (type) {
    ProficiencyType.armor => l.proficienciesArmor,
    ProficiencyType.weapon => l.proficienciesWeapons,
    ProficiencyType.tool => l.proficienciesTools,
    _ => l.proficienciesLanguages,
  };

  List<ProficiencyGroupRow> _rows(ProficiencyType type) {
    final byKey = <String, ProficiencyGroupRow>{};
    for (final p in character.proficiencies) {
      if (p.type != type || p.key.trim().isEmpty) continue;
      final previous = byKey[p.key];
      byKey[p.key] = (
        key: p.key,
        expertise: p.expertise || (previous?.expertise ?? false),
        sources: [
          ...?previous?.sources,
          if (!(previous?.sources.contains(p.source) ?? false)) p.source,
        ],
      );
    }
    return byKey.values.toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final groups = [for (final type in _types) (type: type, rows: _rows(type))]
        .where((g) => g.rows.isNotEmpty)
        .toList();
    if (groups.isEmpty) return const SizedBox.shrink();

    final hasTools = groups.any((g) => g.type == ProficiencyType.tool);
    final hasLanguages = groups.any((g) => g.type == ProficiencyType.language);
    final tools = hasTools
        ? ProficiencyReferenceIndex(ref.watch(referenceProvider(ReferenceKinds.tools)).value)
        : const ProficiencyReferenceIndex(null);
    final languages = hasLanguages
        ? ProficiencyReferenceIndex(ref.watch(referenceProvider(ReferenceKinds.languages)).value)
        : const ProficiencyReferenceIndex(null);
    final inventory = hasTools
        ? ref.watch(inventoryControllerProvider(character.id)).value?.items
        : null;

    String nameOf(ProficiencyType type, String key) => switch (type) {
      ProficiencyType.tool => tools.nameOf(key),
      ProficiencyType.language => languages.nameOf(key),
      _ => armorWeaponProficiencyName(l, key),
    };

    return Column(
      key: const Key('proficiencies'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups) ...[
          SectionHeader.flush(_title(l, group.type)),
          for (final (:row, :name) in [
            for (final r in group.rows) (row: r, name: nameOf(group.type, r.key)),
          ]..sort((a, b) => foldText(a.name).compareTo(foldText(b.name))))
            ProficiencyRow(
              type: group.type,
              row: row,
              name: name,
              entry: switch (group.type) {
                ProficiencyType.tool => tools.entryOf(row.key),
                ProficiencyType.language => languages.entryOf(row.key),
                _ => null,
              },
              inInventory: group.type == ProficiencyType.tool && inventory != null
                  ? carriesTool(inventory, row.key, tools.entryOf(row.key)?.name)
                  : null,
            ),
        ],
      ],
    );
  }
}
