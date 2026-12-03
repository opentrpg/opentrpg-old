import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' hide Page;
import 'detail_widgets.dart';

Future<void> showConditionSheet(BuildContext context, Condition condition) => showInfoSheet(
  context,
  key: const Key('condition-sheet'),
  title: condition.displayName,
  subtitle: condition.displayName == condition.originalName ? null : condition.originalName,
  description: condition.description,
  original: condition.original,
  provenance: condition.provenance,
);

Future<void> showInfoSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  List<String> description = const [],
  CatalogProvenance? provenance,
  ContentOriginal? original,
  Key key = const Key('info-sheet'),
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        key: key,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null)
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ProvenanceLine(provenance),
            const SizedBox(height: 12),
            description.isEmpty ? Text(context.l5e.catalogNoDescription) : Paragraphs(description),
            OriginalText(shown: description, original: original, field: 'description'),
          ],
        ),
      ),
    ),
  );
}
