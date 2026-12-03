import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/ui/beast_labels.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import '../../ui/measure_format.dart';

bool hasSenses(CharacterSheet sheet) => sheet.senses.isNotEmpty || sheet.attacksPerAction > 1;

class SummarySenses extends StatelessWidget {
  const SummarySenses({super.key, required this.sheet});

  final CharacterSheet sheet;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          value,
        ],
      ),
    );
    final source = sheet.attacksPerActionSource;
    return Column(
      key: const Key('summary-senses'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetSummarySenses),
        for (final e in sheet.senses.entries)
          row(
            senseLabel(l, e.key),
            StatValue(
              statKey: 'sense-${e.key}',
              text: formatFeet(e.value.value),
              title: senseLabel(l, e.key),
              breakdown: e.value.breakdown,
              textKey: Key('summary-sense-${e.key}'),
            ),
          ),
        if (sheet.attacksPerAction > 1)
          row(
            l.sheetSummaryAttacksPerAction,
            StatValue(
              statKey: 'attacks-per-action',
              text: '${sheet.attacksPerAction}',
              title: l.sheetSummaryAttacksPerAction,
              lines: [?source],
              textKey: const Key('summary-attacks-per-action'),
            ),
          ),
      ],
    );
  }
}
