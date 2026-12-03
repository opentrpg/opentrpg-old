import 'package:flutter/material.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import 'smite_damage.dart';

class SmiteDialog extends StatefulWidget {
  const SmiteDialog({super.key, required this.base});

  final String base;

  @override
  State<SmiteDialog> createState() => _SmiteDialogState();
}

class _SmiteDialogState extends State<SmiteDialog> {
  bool _critical = false;
  bool _undead = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final damage = widget.base.isEmpty
        ? ''
        : smiteDamage(widget.base, againstUndead: _undead, critical: _critical);
    return AlertDialog(
      title: Text(l.smiteDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.smiteDialogDamage(damage), key: const Key('smite-result')),
          if (damage.isNotEmpty) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('smite-critical'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _critical,
              title: Text(l.smiteDialogCritical),
              subtitle: Text(l.smiteDialogCriticalHint),
              onChanged: (value) => setState(() => _critical = value ?? false),
            ),
            CheckboxListTile(
              key: const Key('smite-undead'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _undead,
              title: Text(l.smiteDialogUndead),
              subtitle: Text(l.smiteDialogUndeadHint),
              onChanged: (value) => setState(() => _undead = value ?? false),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.smiteDialogClose)),
        if (damage.isNotEmpty)
          FilledButton(
            key: const Key('smite-roll'),
            onPressed: () => Navigator.of(context).pop((damage: damage, critical: _critical)),
            child: Text(l.smiteDialogRoll(damage)),
          ),
      ],
    );
  }
}
