import 'package:material_ui/material_ui.dart';

import '../../catalog/data/models.dart' show ReferenceEntry;
import '../../catalog/ui/catalog_detail_links.dart' show DetailInfoButton;
import '../../catalog/ui/reference_sheet.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'proficiency_support.dart';

class ProficiencyRow extends StatelessWidget {
  const ProficiencyRow({
    super.key,
    required this.type,
    required this.row,
    required this.name,
    required this.entry,
    required this.inInventory,
  });

  final ProficiencyType type;
  final ProficiencyGroupRow row;
  final String name;
  final ReferenceEntry? entry;
  final bool? inInventory;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final origin = row.sources.map((s) => proficiencySourceLabel(l, s)).join(', ');
    final hasInfo = type == ProficiencyType.tool || type == ProficiencyType.language;
    final subtitle = [
      if (row.expertise) l.proficienciesExpertise,
      l.proficienciesOrigin(origin),
      if (inInventory case final bool carried)
        carried ? l.proficienciesInInventory : l.proficienciesNotCarried,
    ].join(' · ');
    final id = '${type.apiValue.toLowerCase()}-${row.key}';
    return ListTile(
      key: Key('proficiency-$id'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        row.expertise ? Icons.stars : Icons.circle,
        size: 18,
        semanticLabel: row.expertise ? l.proficienciesExpertise : l.proficienciesProficient,
      ),
      title: Text(name),
      subtitle: Text(subtitle, key: Key('proficiency-detail-$id')),
      trailing: hasInfo
          ? DetailInfoButton(
              key: Key('proficiency-info-$id'),
              tooltip: l.proficienciesViewDescription,
              onPressed: () => showReferenceSheet(
                context,
                title: name,
                subtitle: type == ProficiencyType.tool
                    ? l.proficienciesKindTool
                    : l.proficienciesKindLanguage,
                description: entry?.description ?? const [],
              ),
            )
          : null,
    );
  }
}
