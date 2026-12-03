import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/features/dice/ui/roll_input_button.dart';

import '../../../catalog/domain/catalog_format.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'equipment_line_tile.dart';

class EquipmentTrinketSection extends ConsumerStatefulWidget {
  const EquipmentTrinketSection({super.key, required this.args});

  final WizardArgs args;

  @override
  ConsumerState<EquipmentTrinketSection> createState() => _EquipmentTrinketSectionState();
}

class _EquipmentTrinketSectionState extends ConsumerState<EquipmentTrinketSection> {
  late final TextEditingController _roll;
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    final state = ref.read(characterWizardControllerProvider(widget.args));
    _roll = TextEditingController(text: state.trinketRoll?.toString() ?? '');
    _text = TextEditingController(text: state.trinketText);
  }

  @override
  void dispose() {
    _roll.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(widget.args));
    final controller = ref.read(characterWizardControllerProvider(widget.args).notifier);
    final theme = Theme.of(context);
    final trinket = state.trinket;

    return Column(
      key: const Key('equipment-trinket'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.wizardEquipmentTrinket, padding: const EdgeInsets.only(top: 16, bottom: 4)),
        Text(l.wizardEquipmentTrinketHint, style: theme.textTheme.bodySmall),
        TextField(
          key: const Key('trinket-roll'),
          controller: _roll,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          decoration: InputDecoration(
            labelText: l.wizardEquipmentTrinketRoll,
            helperText: l.wizardEquipmentTrinketBetween(trinketRollMin, trinketRollMax),
            errorText: state.trinketError,
            suffixIcon: RollInputButton(
              key: const Key('trinket-roll-dice'),
              expression: '1d100',
              label: l.wizardEquipmentTrinket,
              onRolled: (total, _) {
                _roll.text = '$total';
                controller.setTrinketRoll(total);
              },
            ),
          ),
          onChanged: (value) => controller.setTrinketRoll(int.tryParse(value)),
        ),
        if (state.trinketRoll != null && state.trinketError == null && state.trinketTable == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          ),
        if (trinket != null) ...[
          EquipmentLineTile(key: const Key('trinket-item'), name: trinket.name, quantity: 1),
          if (trinket.description.isNotEmpty)
            Text(cleanText(trinket.description), style: theme.textTheme.bodySmall),
        ],
        if (state.trinketNeedsText)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              key: const Key('trinket-text'),
              controller: _text,
              maxLength: trinketTextMaxLength,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l.wizardEquipmentTrinketDescribe,
                helperText: l.wizardEquipmentTrinketHelper(trinketItemName(l)),
              ),
              onChanged: controller.setTrinketText,
            ),
          ),
        if (state.trinketRoll != null || state.trinketText.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('trinket-none'),
              onPressed: () {
                _roll.clear();
                _text.clear();
                controller.clearTrinket();
              },
              child: Text(l.wizardEquipmentTrinketNone),
            ),
          ),
      ],
    );
  }
}
