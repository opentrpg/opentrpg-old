import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../../l10n/dnd5e_l10n.dart';

Future<AdvantageMode?> chooseAttackMode(BuildContext context, String name) {
  final l = context.l5e;
  return showModalBottomSheet<AdvantageMode>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(l.attacksRollLabel(name))),
          ListTile(
            key: const Key('mode-normal'),
            leading: const AppIcon(AppIcons.dice),
            title: Text(l.attacksModeNormal),
            onTap: () => Navigator.of(sheetContext).pop(AdvantageMode.normal),
          ),
          ListTile(
            key: const Key('mode-advantage'),
            leading: const Icon(Icons.arrow_upward),
            title: Text(l.attacksModeAdvantage),
            onTap: () => Navigator.of(sheetContext).pop(AdvantageMode.advantage),
          ),
          ListTile(
            key: const Key('mode-disadvantage'),
            leading: const Icon(Icons.arrow_downward),
            title: Text(l.attacksModeDisadvantage),
            onTap: () => Navigator.of(sheetContext).pop(AdvantageMode.disadvantage),
          ),
        ],
      ),
    ),
  );
}

class AttackChip extends StatelessWidget {
  const AttackChip({
    super.key,
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return FilterChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      selectedColor: Color.alphaBlend(tokens.ember.withValues(alpha: 0.24), tokens.stone),
      checkmarkColor: tokens.bone,
      onSelected: onSelected,
    );
  }
}
