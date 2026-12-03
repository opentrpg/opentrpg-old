import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;
import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart' hide Page;
import 'detail_widgets.dart';

class OptionDetailPage extends ConsumerWidget {
  const OptionDetailPage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final option = ref.watch(optionDetailProvider(index));
    return Scaffold(
      appBar: AppBar(title: Text(option.value?.name ?? l.catalogOptionTitle)),
      body: CatalogAsyncBody<OptionDetail>(
        value: option,
        onRetry: () => ref.invalidate(optionDetailProvider(index)),
        builder: (o) => DetailList(
          key: Key('option-detail-${o.index}'),
          children: [
            NameWithOriginal(
              o.name,
              key: const Key('option-detail-name'),
              original: o.original?.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Align(alignment: Alignment.centerLeft, child: SourceChip(o.source)),
            ProvenanceLine(o.provenance),
            const SizedBox(height: 8),
            FactRow(l.catalogOptionSet, o.setName),
            FactRow(l.catalogOptionCategory, o.category),
            FactRow(l.catalogOptionPrerequisites, o.prerequisitesText),
            if (o.prerequisitesText case final text?)
              OriginalText(
                shown: [text],
                original: o.original,
                field: 'prerequisitesText',
                rich: false,
              ),
            FactRow(l.catalogOptionTrigger, o.trigger),
            if (o.trigger case final trigger?)
              OriginalText(shown: [trigger], original: o.original, field: 'trigger', rich: false),
            if (o.repeatable) Text(l.catalogOptionRepeatable, key: const Key('option-repeatable')),
            SectionHeader.flush(l.catalogDescription),
            o.description.isEmpty ? Text(l.catalogNoDescription) : Paragraphs(o.description),
            OriginalText(shown: o.description, original: o.original, field: 'description'),
          ],
        ),
      ),
    );
  }
}
