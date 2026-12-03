import 'package:material_ui/material_ui.dart';

import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

const companionAbilities = ['str', 'dex', 'con', 'int', 'wis', 'cha'];

class CompanionImprovementsDialog extends StatefulWidget {
  const CompanionImprovementsDialog({super.key, required this.companion});

  final CharacterCompanion companion;

  @override
  State<CompanionImprovementsDialog> createState() => _CompanionImprovementsDialogState();
}

class _CompanionImprovementsDialogState extends State<CompanionImprovementsDialog> {
  late final Map<String, int> _bonuses = {...widget.companion.abilityBonuses};

  int get _budget => 2 * (widget.companion.improvements?.earned ?? 0);
  int get _used => _bonuses.values.fold(0, (a, b) => a + b);

  void _change(String ability, int delta) => setState(() {
    final value = (_bonuses[ability] ?? 0) + delta;
    if (value <= 0) {
      _bonuses.remove(ability);
    } else {
      _bonuses[ability] = value;
    }
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final left = _budget - _used;
    final valid = left >= 0 && _used.isEven;
    return AlertDialog(
      title: Text(l.companionImprovementsTitle(widget.companion.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.companionImprovementsLeft(left), key: const Key('companion-improvements-left')),
          for (final a in companionAbilities)
            Row(
              children: [
                Expanded(child: Text(abilityLabel(l, a))),
                IconButton(
                  key: Key('companion-improve-$a-minus'),
                  tooltip: l.companionImprovementsLess,
                  onPressed: (_bonuses[a] ?? 0) > 0 ? () => _change(a, -1) : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('+${_bonuses[a] ?? 0}'),
                IconButton(
                  key: Key('companion-improve-$a-plus'),
                  tooltip: l.companionImprovementsMore,
                  onPressed: left > 0 ? () => _change(a, 1) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.companionCancel)),
        FilledButton(
          key: const Key('companion-improvements-save'),
          onPressed: valid ? () => Navigator.of(context).pop(Map<String, int>.of(_bonuses)) : null,
          child: Text(l.companionSave),
        ),
      ],
    );
  }
}
