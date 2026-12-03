import 'package:material_ui/material_ui.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';
import 'panel_effects.dart';
import 'slot_dice.dart';

typedef SlotDiceChoice = ({int level, String damage, bool critical});

class SlotDiceDialog extends StatefulWidget {
  const SlotDiceDialog({
    super.key,
    required this.rowId,
    required this.title,
    required this.effect,
    required this.slots,
  });

  final String rowId;
  final String title;
  final PanelEffect effect;
  final List<SpellSlot> slots;

  @override
  State<SlotDiceDialog> createState() => _SlotDiceDialogState();
}

class _SlotDiceDialogState extends State<SlotDiceDialog> {
  int? _level;
  bool _critical = false;
  bool _bonus = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final effect = widget.effect;
    final id = widget.rowId;
    final slots = [
      for (final s in widget.slots)
        if (s.max - s.used > 0) s,
    ];
    final level =
        slots.where((s) => s.level == _level).firstOrNull?.level ?? slots.firstOrNull?.level;
    final damage = level == null
        ? ''
        : slotDiceDamage(effect, level, bonus: _bonus, critical: _critical);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (slots.isEmpty) Text(l.panelSlotNone),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final slot in slots)
                  ChoiceChip(
                    key: Key('$id-level-${slot.level}'),
                    label: Text(l.panelSlotLevelChip(slot.level, slot.max - slot.used)),
                    selected: slot.level == level,
                    onSelected: (_) => setState(() => _level = slot.level),
                  ),
              ],
            ),
            if (level != null) ...[
              const SizedBox(height: 8),
              Text(l.panelSlotDamage(damage), key: Key('$id-damage')),
              CheckboxListTile(
                key: Key('$id-critical'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _critical,
                title: Text(l.panelSlotCritical),
                subtitle: Text(l.panelSlotCriticalHint),
                onChanged: (value) => setState(() => _critical = value ?? false),
              ),
              if (effect.bonusVs != null)
                CheckboxListTile(
                  key: Key('$id-bonus'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _bonus,
                  title: Text(l.panelSlotBonus(effect.bonusVs!)),
                  onChanged: (value) => setState(() => _bonus = value ?? false),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.panelCancel)),
        if (level != null)
          FilledButton(
            key: Key('$id-confirm'),
            onPressed: () =>
                Navigator.of(context)
                    .pop<SlotDiceChoice>((level: level, damage: damage, critical: _critical)),
            child: Text(l.panelSlotConfirm(damage)),
          ),
      ],
    );
  }
}
