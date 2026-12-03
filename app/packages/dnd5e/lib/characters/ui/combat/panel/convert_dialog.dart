import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';
import 'panel_effects.dart';
import 'panel_rows.dart';

typedef ConvertOption = ({int level, int points, bool enabled});

List<ConvertOption> convertOptions(
  PanelEffect effect,
  List<SpellSlot> slots,
  Map<String, PanelUses> uses,
) {
  final toPoints = effect.from == 'slot';
  final resource = uses[toPoints ? effect.to : effect.from];
  final levels = (effect.table ?? const <int, int>{}).keys.toList()..sort();
  return [
    for (final level in levels)
      if (slots.where((s) => s.level == level).firstOrNull case final slot?)
        (
          level: level,
          points: effect.table![level]!,
          enabled: toPoints
              ? slot.used < slot.max && (resource == null || resource.used >= effect.table![level]!)
              : slot.used > 0 && (resource == null || resource.remaining >= effect.table![level]!),
        ),
  ];
}

class ConvertDialog extends StatelessWidget {
  const ConvertDialog({
    super.key,
    required this.rowId,
    required this.title,
    required this.effect,
    required this.options,
  });

  final String rowId;
  final String title;
  final PanelEffect effect;
  final List<ConvertOption> options;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final toPoints = effect.from == 'slot';
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!options.any((o) => o.enabled))
              Text(l.panelConvertNone, key: Key('$rowId-convert-none')),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final option in options)
                  ActionChip(
                    key: Key('$rowId-level-${option.level}'),
                    label: ArrowText(
                      toPoints
                          ? l.panelConvertSlotChip(option.level, option.points)
                          : l.panelConvertPointsChip(option.points, option.level),
                    ),
                    onPressed: option.enabled
                        ? () => Navigator.of(context).pop(option.level)
                        : null,
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.panelCancel)),
      ],
    );
  }
}
