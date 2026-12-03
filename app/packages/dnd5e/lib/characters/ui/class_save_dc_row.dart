import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../../catalog/domain/catalog_format.dart';
import '../models.dart';
import 'sheet_tab_support.dart';

class ClassSaveDcRow extends StatelessWidget {
  const ClassSaveDcRow({super.key, required this.character, required this.dc});

  final CharacterDetail character;
  final ClassSaveDc dc;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text('${dc.name} (${abilityLabel(l, dc.ability)})', style: style)),
          StatValue(
            statKey: dc.breakdownKey,
            textKey: Key('class-save-dc-${dc.breakdownKey}'),
            title: dc.name,
            text: l.sheetDcValue(dc.dc),
            totalText: '${dc.dc}',
            breakdown: character.sheet.breakdown(dc.breakdownKey),
            style: sheetNumeric(style),
          ),
        ],
      ),
    );
  }
}
