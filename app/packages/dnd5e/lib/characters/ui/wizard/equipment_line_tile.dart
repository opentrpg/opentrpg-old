import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';

class EquipmentLineTile extends StatelessWidget {
  const EquipmentLineTile({super.key, required this.name, required this.quantity, this.trailing});

  final String name;
  final int quantity;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(name),
      subtitle: Text(context.l5e.wizardEquipmentQuantity(quantity)),
      trailing: trailing,
    );
  }
}

class EquipmentOriginBadge extends StatelessWidget {
  const EquipmentOriginBadge(this.origin, {super.key});

  final EquipmentOrigin origin;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: tokens.rune),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        origin.labelOf(context.l5e),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: tokens.boneMuted),
      ),
    );
  }
}
