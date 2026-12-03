import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/features/dice/ui/roll_input_button.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'equipment_choice_list.dart';

class EquipmentGoldSection extends ConsumerWidget {
  const EquipmentGoldSection({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final gold = state.startingGold!;
    final tokens = context.tokens;
    final range = state.goldRange;
    final roll = state.goldRoll;
    final background = state.backgroundEquipment;
    final outOfRange = roll != null && range != null && (roll < range.min || roll > range.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.wizardEquipmentGold, padding: const EdgeInsets.only(top: 16, bottom: 8)),
        StyledCard(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GoldRollField(
                initial: roll,
                dice: gold.dice,
                label: l.wizardEquipmentGoldRoll(gold.dice),
                helper: range == null ? null : l.wizardEquipmentGoldBetween(range.min, range.max),
                error: outOfRange ? l.wizardEquipmentGoldRange(range.min, range.max) : null,
                onChanged: controller.setGoldRoll,
              ),
              if (roll != null && !outOfRange)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      AppIcon(AppIcons.coins, color: tokens.boneMuted, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        l.wizardEquipmentGoldPreview(gold.multiplier, roll * gold.multiplier),
                        key: const Key('equipment-gold-preview'),
                        style: AppTypography.numeric,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (background != null)
          CheckboxListTile(
            key: const Key('equipment-keep-background'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: state.keepBackgroundEquipment,
            title: Text(l.wizardEquipmentKeepBackground),
            onChanged: (value) => controller.setKeepBackgroundEquipment(value ?? false),
          ),
        if (state.keepBackgroundEquipment && background != null) EquipmentChoiceList(args: args),
      ],
    );
  }
}

class _GoldRollField extends StatefulWidget {
  const _GoldRollField({
    required this.initial,
    required this.dice,
    required this.label,
    required this.onChanged,
    this.helper,
    this.error,
  });

  final int? initial;

  final String dice;
  final String label;
  final String? helper;
  final String? error;
  final ValueChanged<int?> onChanged;

  @override
  State<_GoldRollField> createState() => _GoldRollFieldState();
}

class _GoldRollFieldState extends State<_GoldRollField> {
  late final _controller = TextEditingController(text: widget.initial?.toString() ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('equipment-gold-roll'),
    controller: _controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.helper,
      errorText: widget.error,
      suffixIcon: RollInputButton(
        key: const Key('equipment-gold-roll-dice'),
        expression: widget.dice,
        label: context.l5e.wizardEquipmentGold,
        onRolled: (total, _) {
          _controller.text = '$total';
          widget.onChanged(total);
        },
      ),
    ),
    onChanged: (value) => widget.onChanged(int.tryParse(value)),
  );
}
