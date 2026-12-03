import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';

import '../../domain/character_format.dart';
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'equipment_line_tile.dart';

class EquipmentDefaultList extends ConsumerWidget {
  const EquipmentDefaultList({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final theme = Theme.of(context);
    final copper = state.startingCopper;
    final hasLines = state.startingLines.isNotEmpty;

    final goldByOrigin = {
      EquipmentOrigin.characterClass: state.rolledCopper,
      EquipmentOrigin.background: state.backgroundCopper,
    };

    return Column(
      key: const Key('equipment-included'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.wizardEquipmentInitial, padding: const EdgeInsets.only(top: 16, bottom: 4)),
        Text(l.wizardEquipmentInitialHint, style: theme.textTheme.bodySmall),
        if (!hasLines && copper <= 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l.wizardEquipmentComplete),
          ),
        for (final origin in EquipmentOrigin.values)
          if (state.startingLinesFrom(origin).isNotEmpty || goldByOrigin[origin]! > 0) ...[
            Padding(
              key: Key('equipment-origin-${origin.name}'),
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                origin == EquipmentOrigin.characterClass
                    ? l.wizardEquipmentFromClass
                    : l.wizardEquipmentFromBackground,
                style: theme.textTheme.titleSmall,
              ),
            ),
            for (final line in state.startingLinesFrom(origin))
              EquipmentLineTile(
                key: Key('equipment-default-${line.templateId}'),
                name: line.name,
                quantity: line.qty,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    EquipmentOriginBadge(origin),
                    DetailInfoButton(
                      key: Key('detail-item-${line.templateId}'),
                      onPressed: () => openItemDetail(context, line.templateId),
                    ),
                  ],
                ),
              ),
            if (goldByOrigin[origin]! > 0)
              ListTile(
                key: Key('equipment-default-gold-${origin.name}'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.wizardEquipmentGoldAmount(copperToGoldText(goldByOrigin[origin]!))),
                subtitle: Text(l.wizardEquipmentGold),
                trailing: EquipmentOriginBadge(origin),
              ),
          ],
      ],
    );
  }
}
