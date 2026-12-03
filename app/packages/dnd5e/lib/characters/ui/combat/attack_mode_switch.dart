import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal;
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show InventoryPatch;

import '../../../items/item_mode_labels.dart';
import '../../../items/item_modes.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_errors.dart';

Future<String?> chooseItemMode(BuildContext context, CombatAttack attack) {
  final l = context.l5e;
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(l.attacksModePickerTitle(attack.localizedName))),
          for (final mode in attack.modes)
            ListTile(
              key: Key('attack-mode-${mode.key}'),
              leading: Icon(
                mode.key == attack.mode?.key ? Icons.radio_button_checked : Icons.radio_button_off,
              ),
              title: NameWithOriginal(mode.name, original: mode.originalName),
              onTap: () => Navigator.of(sheetContext).pop(mode.key),
            ),
        ],
      ),
    ),
  );
}

Future<void> switchAttackMode(
  BuildContext context,
  WidgetRef ref,
  String characterId,
  CombatAttack attack,
) async {
  final itemId = attack.itemId;
  if (itemId == null) return;
  final key = await chooseItemMode(context, attack);
  if (key == null || key == attack.mode?.key || !context.mounted) return;
  final name = attack.modes.where((m) => m.key == key).firstOrNull?.name ?? key;
  await runCombat(context, () async {
    await ref
        .read(inventoryRepositoryProvider)
        .patch(characterId, itemId, InventoryPatch(system: {'activeMode': key}));
    ref.invalidate(inventoryControllerProvider(characterId));
    ref.invalidate(characterControllerProvider(characterId));
  }, success: context.l5e.attacksModeSwitched(name));
}

class AttackModeChip extends StatelessWidget {
  const AttackModeChip({super.key, required this.attack, this.onPressed});

  final CombatAttack attack;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final cost = attack.switchCost ?? SwitchCost.none;
    return ActionChip(
      key: Key('attack-${attack.itemId}-mode'),
      avatar: const Icon(Icons.swap_horiz, size: 18),
      label: Text([?attack.mode?.name, switchCostLabel(l, cost, attack.switchText)].join(' · ')),
      tooltip: l.attacksModeTooltip,
      onPressed: onPressed,
    );
  }
}
