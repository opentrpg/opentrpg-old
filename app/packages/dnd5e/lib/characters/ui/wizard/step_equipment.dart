import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'equipment_choice_list.dart';
import 'equipment_default_list.dart';
import 'equipment_gold_section.dart';
import 'equipment_item_picker.dart';
import 'equipment_line_tile.dart';
import 'equipment_trinket_section.dart';
import 'step_basics.dart' show stepPadding;

export 'equipment_line_tile.dart';
export 'equipment_phrases.dart';

class EquipmentStep extends ConsumerWidget {
  const EquipmentStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final theme = Theme.of(context);
    final classText = state.classDetail?.startingEquipmentText;
    final backgroundText = state.background?.startingEquipmentText;
    final structured = state.hasStructuredEquipment;
    final gold = state.equipmentMode == EquipmentMode.gold;

    return ListView(
      key: const Key('step-equipment'),
      padding: stepPadding,
      children: [
        Text(
          structured ? l.wizardEquipmentIntroStructured : l.wizardEquipmentIntroFree,
          style: theme.textTheme.bodySmall,
        ),
        if (structured) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const Key('equipment-mode-kit'),
                avatar: const AppIcon(AppIcons.backpack, size: 18),
                label: Text(l.wizardEquipmentModeKit),
                selected: !gold,
                onSelected: (_) => controller.setEquipmentMode(EquipmentMode.kit),
              ),
              ChoiceChip(
                key: const Key('equipment-mode-gold'),
                avatar: const AppIcon(AppIcons.coins, size: 18),
                label: Text(l.wizardEquipmentGold),
                selected: gold,
                onSelected: state.startingGold == null
                    ? null
                    : (_) => controller.setEquipmentMode(EquipmentMode.gold),
              ),
            ],
          ),
          if (gold) EquipmentGoldSection(args: args) else EquipmentChoiceList(args: args),
        ] else ...[
          if (classText != null && classText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.wizardEquipmentClass, style: theme.textTheme.titleSmall),
            Paragraphs.text(classText, key: const Key('wizard-class-equipment')),
          ],
          if (backgroundText != null && backgroundText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(l.wizardEquipmentBackground, style: theme.textTheme.titleSmall),
            Paragraphs.text(backgroundText, key: const Key('wizard-background-equipment')),
          ],
        ],
        if (structured) EquipmentDefaultList(args: args),
        EquipmentTrinketSection(args: args),
        SectionHeader(l.wizardEquipmentOthers, padding: const EdgeInsets.only(top: 16, bottom: 4)),
        Text(l.wizardEquipmentOthersHint, style: theme.textTheme.bodySmall),
        if (state.equipment.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l.wizardEquipmentNoOthers),
          ),
        for (final line in state.equipment)
          EquipmentLineTile(
            key: Key('equipment-${line.templateId}'),
            name: line.name,
            quantity: line.qty,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: Key('equipment-minus-${line.templateId}'),
                  tooltip: l.wizardEquipmentSubtract,
                  onPressed: () => controller.setEquipmentQuantity(line.templateId, line.qty - 1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                IconButton(
                  key: Key('equipment-plus-${line.templateId}'),
                  tooltip: l.wizardEquipmentAdd,
                  onPressed: () => controller.setEquipmentQuantity(line.templateId, line.qty + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                IconButton(
                  key: Key('equipment-remove-${line.templateId}'),
                  tooltip: l.wizardEquipmentRemove,
                  onPressed: () => controller.removeEquipment(line.templateId),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('wizard-add-item'),
            onPressed: () => Navigator.of(context)
                .push<void>(MaterialPageRoute(builder: (_) => EquipmentItemPickerPage(args: args))),
            icon: const Icon(Icons.add),
            label: Text(l.wizardEquipmentAddAnother),
          ),
        ),
      ],
    );
  }
}
