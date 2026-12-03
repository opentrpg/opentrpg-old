import 'package:material_ui/material_ui.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';

class ArcaneRecoveryDialog extends StatefulWidget {
  const ArcaneRecoveryDialog({
    super.key,
    required this.slots,
    required this.budget,
    this.maxLevel = 5,
    this.title,
  });

  final List<SpellSlot> slots;
  final int budget;
  final int maxLevel;
  final String? title;

  @override
  State<ArcaneRecoveryDialog> createState() => _ArcaneRecoveryDialogState();
}

class _ArcaneRecoveryDialogState extends State<ArcaneRecoveryDialog> {
  final Map<int, int> _chosen = {};

  int get _sum => _chosen.entries.fold(0, (s, e) => s + e.key * e.value);

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final slots = [
      for (final s in widget.slots)
        if (s.level <= widget.maxLevel) s,
    ];
    final left = widget.budget - _sum;
    return AlertDialog(
      title: Text(widget.title ?? l.arcaneRecoveryTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.arcaneRecoveryDialogSelected(_sum, widget.budget), key: const Key('arcane-sum')),
            const SizedBox(height: 8),
            if (slots.isEmpty) Text(l.arcaneRecoveryDialogNoSlots(widget.maxLevel)),
            for (final slot in slots)
              Row(
                key: Key('arcane-level-${slot.level}'),
                children: [
                  Expanded(child: Text(l.arcaneRecoveryDialogSlot(slot.level, slot.used))),
                  IconButton(
                    key: Key('arcane-level-${slot.level}-minus'),
                    tooltip: l.arcaneRecoveryDialogLess,
                    onPressed: (_chosen[slot.level] ?? 0) > 0
                        ? () => setState(() => _chosen[slot.level] = _chosen[slot.level]! - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: 24,
                    child: Text('${_chosen[slot.level] ?? 0}', textAlign: TextAlign.center),
                  ),
                  IconButton(
                    key: Key('arcane-level-${slot.level}-plus'),
                    tooltip: l.arcaneRecoveryDialogMore,
                    onPressed: (_chosen[slot.level] ?? 0) < slot.used && slot.level <= left
                        ? () => setState(() => _chosen[slot.level] = (_chosen[slot.level] ?? 0) + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.arcaneRecoveryDialogCancel),
        ),
        FilledButton(
          key: const Key('arcane-confirm'),
          onPressed: _sum == 0
              ? null
              : () => Navigator.of(context).pop(
                  [
                    for (final e in _chosen.entries)
                      for (var i = 0; i < e.value; i++) e.key,
                  ]..sort(),
                ),
          child: Text(l.arcaneRecoveryDialogConfirm),
        ),
      ],
    );
  }
}
