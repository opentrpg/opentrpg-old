import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart' hide Page;
import '../domain/catalog_format.dart';
import 'detail_widgets.dart';

class RulePage extends ConsumerWidget {
  const RulePage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rule = ref.watch(ruleDetailProvider(index));
    return Scaffold(
      appBar: AppBar(title: Text(rule.value?.title ?? context.l5e.catalogRuleTitle)),
      body: CatalogAsyncBody<Rule>(
        value: rule,
        onRetry: () => ref.invalidate(ruleDetailProvider(index)),
        builder: (r) => DetailList(
          children: [
            OriginalName(shown: r.title, original: r.originalTitle),
            Align(alignment: Alignment.centerLeft, child: SourceChip(r.source)),
            ProvenanceLine(r.provenance),
            if (r.category.isNotEmpty || r.tags.isNotEmpty)
              Text(
                [
                  if (r.category.isNotEmpty) ruleCategoryLabel(context.l5e, r.category),
                  ...r.tags,
                ].join(' · '),
                key: const Key('rule-meta'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            const SizedBox(height: 8),
            Paragraphs(r.body, key: const Key('rule-body')),
            OriginalText(shown: r.body, original: r.original, field: 'body'),
          ],
        ),
      ),
    );
  }
}
