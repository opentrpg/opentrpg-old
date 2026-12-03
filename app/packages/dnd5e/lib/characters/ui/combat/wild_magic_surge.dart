import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show RollTable;
import '../../../catalog/ui/roll_table_widgets.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'panel_host/panel_support.dart' show restoreClassResource;
import 'resources_section.dart' show resourcesOf, tidesOfChaosSuffix;

const wildMagicSurgeKey = 'wild-magic-surge';

bool isWildMagicSurgeKey(String key) =>
    key == wildMagicSurgeKey || key.endsWith('-$wildMagicSurgeKey');

RollTable? wildMagicSurgeTable(WidgetRef ref, CharacterDetail character) {
  final tables = [
    for (final subclass in {
      for (final k in character.classes)
        if (k.subclassIndex case final String index) index,
    })
      ...?ref.watch(rollTablesProvider(subclass)).value,
  ];
  return tables.where((t) => isWildMagicSurgeKey(t.key)).firstOrNull;
}

CharacterResource? tidesOfChaosOf(CharacterDetail character) =>
    resourcesOf(character)
        .where((r) => r.isAuto && (r.key?.endsWith(tidesOfChaosSuffix) ?? false))
        .firstOrNull;

class WildMagicSurgePrompt extends ConsumerWidget {
  const WildMagicSurgePrompt({
    super.key,
    required this.character,
    required this.table,
    required this.canEdit,
    this.onDismiss,
  });

  final CharacterDetail character;
  final RollTable table;
  final bool canEdit;
  final VoidCallback? onDismiss;

  Future<void> _rollD20(BuildContext context) async {
    final result = await rollAndShow(context, '1d20', label: context.l5e.wildMagicSurgeRollLabel);
    if (result == null || result.total != 1 || !context.mounted) return;
    await showRollTableSheet(context, table);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final tides = tidesOfChaosOf(character);
    return Padding(
      key: const Key('wild-magic-surge-prompt'),
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(l.wildMagicSurgePrompt, style: theme.textTheme.bodyMedium),
          FilledButton.tonal(
            key: const Key('wild-magic-surge-d20'),
            style: tonalButtonStyle(context),
            onPressed: () => _rollD20(context),
            child: Text(l.wildMagicSurgeRollD20),
          ),
          OutlinedButton(
            key: const Key('wild-magic-surge-table'),
            onPressed: () => showRollTableSheet(context, table),
            child: Text(l.wildMagicSurgeRollTable),
          ),
          if (tides != null)
            TextButton(
              key: const Key('wild-magic-surge-tides'),
              onPressed: canEdit && tides.used > 0
                  ? () => restoreClassResource(
                      context,
                      ref,
                      character,
                      tides,
                      success: l.wildMagicSurgeTidesRestored(tides.name),
                    )
                  : null,
              child: Text(l.wildMagicSurgeRestoreTides),
            ),
          if (onDismiss != null)
            IconButton(
              key: const Key('wild-magic-surge-dismiss'),
              tooltip: l.wildMagicSurgeDismiss,
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 18),
            ),
        ],
      ),
    );
  }
}
