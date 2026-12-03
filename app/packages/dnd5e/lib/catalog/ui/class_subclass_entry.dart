import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart' show NameWithSource;

import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' hide Page;
import 'detail_widgets.dart';

class ClassSubclassEntry extends StatelessWidget {
  const ClassSubclassEntry({super.key, required this.subclass});

  final Subclass subclass;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final byLevel = <int, List<Feature>>{};
    for (final feature in subclass.features) {
      byLevel.putIfAbsent(feature.level, () => []).add(feature);
    }
    final textTheme = Theme.of(context).textTheme;
    return ExpansionTile(
      key: Key('subclass-${subclass.index}'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: NameWithSource(subclass.displayName, subclass.source),
      subtitle: compendiumSubtitle(
        shown: subclass.displayName,
        original: subclass.originalName,
        facts: [?subclass.flavor],
      ),
      children: [
        if (subclass.description.isEmpty && byLevel.isEmpty)
          Text(l.catalogNoDescription)
        else ...[
          Paragraphs(subclass.description),
          OriginalText(
            shown: subclass.description,
            original: subclass.original,
            field: 'description',
          ),
        ],
        for (final entry in byLevel.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              entry.key > 0 ? l.catalogLevelNumber(entry.key) : l.catalogTraits,
              style: textTheme.titleSmall,
            ),
          ),
          for (final feature in entry.value)
            ExpandableEntry(
              key: Key('subclass-feature-${subclass.index}-${feature.index}'),
              title: feature.name,
              subtitle: feature.trigger == null ? null : l.catalogClassTrigger(feature.trigger!),
              description: feature.description,
              original: feature.original,
            ),
        ],
      ],
    );
  }
}
