import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show RollTable;
import '../../../catalog/ui/roll_table_widgets.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'panel_host/panel_support.dart' show restoreClassResource;
import 'resources_section.dart' show resourcesOf;

List<SheetTrigger> slotTriggersFor(CharacterDetail character, int slotLevel) => [
  for (final t in character.sheet.triggers)
    if (t.firesOnSlot(slotLevel)) t,
];

class SlotTriggerPrompt extends ConsumerWidget {
  const SlotTriggerPrompt({
    super.key,
    required this.character,
    required this.slotLevel,
    required this.canEdit,
    this.onDismiss,
  });

  final CharacterDetail character;
  final int slotLevel;
  final bool canEdit;
  final VoidCallback? onDismiss;

  Future<void> _roll(
    BuildContext context,
    SheetTrigger trigger,
    SheetTriggerEffect effect,
    RollTable? table,
  ) async {
    final result = await rollAndShow(context, effect.expr!, label: trigger.source);
    if (result == null || table == null || !effect.succeeds(result.total) || !context.mounted) {
      return;
    }
    await showRollTableSheet(context, table);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final triggers = slotTriggersFor(character, slotLevel);
    if (triggers.isEmpty) return const SizedBox.shrink();
    final tables = ref.watch(rollTablesProvider(null)).value ?? const <RollTable>[];
    return Padding(
      key: const Key('slot-trigger-prompt'),
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var t = 0; t < triggers.length; t++)
                  _trigger(context, ref, t, triggers[t], tables),
              ],
            ),
          ),
          if (onDismiss != null)
            IconButton(
              key: const Key('slot-trigger-dismiss'),
              tooltip: context.l5e.slotTriggerDismiss,
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 18),
            ),
        ],
      ),
    );
  }

  Widget _trigger(
    BuildContext context,
    WidgetRef ref,
    int t,
    SheetTrigger trigger,
    List<RollTable> tables,
  ) {
    final l = context.l5e;
    final resources = resourcesOf(character);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(trigger.source, style: Theme.of(context).textTheme.bodyMedium),
        for (var i = 0; i < trigger.effects.length; i++)
          ...switch (trigger.effects[i]) {
            final e when e.kind == TriggerEffectKind.rollTable => [
              if (e.expr != null)
                FilledButton.tonalIcon(
                  key: Key('slot-trigger-$t-roll-$i'),
                  style: tonalButtonStyle(context),
                  onPressed: () =>
                      _roll(context, trigger, e, tables.where((x) => x.key == e.table).firstOrNull),
                  icon: const AppIcon(AppIcons.dice),
                  label: Text(l.slotTriggerRoll(e.expr!)),
                ),
              if (tables.where((x) => x.key == e.table).firstOrNull case final table?)
                OutlinedButton(
                  key: Key('slot-trigger-$t-table-$i'),
                  onPressed: () => showRollTableSheet(context, table),
                  child: Text(l.slotTriggerOpenTable(table.name)),
                ),
            ],
            final e when e.kind == TriggerEffectKind.restoreResource => [
              if (resources.where((r) => r.key == e.resource).firstOrNull case final held?)
                TextButton(
                  key: Key('slot-trigger-$t-restore-$i'),
                  onPressed: canEdit && held.used > 0
                      ? () => restoreClassResource(
                          context,
                          ref,
                          character,
                          held,
                          amount: e.amount,
                          success: l.slotTriggerRestored(held.name),
                        )
                      : null,
                  child: Text(l.slotTriggerRestore(held.name)),
                ),
            ],
            final e => [Text(e.text, style: Theme.of(context).textTheme.bodySmall)],
          },
      ],
    );
  }
}
