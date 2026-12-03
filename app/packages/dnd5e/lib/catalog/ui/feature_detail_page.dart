import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../characters/domain/class_theme.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/catalog_providers.dart';
import '../data/models.dart' hide Page;
import 'detail_widgets.dart';

class FeatureDetailPage extends ConsumerWidget {
  const FeatureDetailPage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final feature = ref.watch(featureDetailProvider(index));
    return Scaffold(
      appBar: AppBar(title: Text(feature.value?.name ?? l.catalogFeatureTitle)),
      body: CatalogAsyncBody<Feature>(
        value: feature,
        onRetry: () => ref.invalidate(featureDetailProvider(index)),
        builder: (f) => DetailList(
          children: [
            NameWithOriginal(
              f.name,
              key: const Key('feature-detail-name'),
              original: f.original?.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FactRow(l.catalogLevel, f.level > 0 ? '${f.level}' : null),
            FactRow(
              l.catalogClass,
              f.classIndex == null
                  ? null
                  : ref
                            .watch(classesProvider(null))
                            .value
                            ?.where((c) => c.index == f.classIndex)
                            .firstOrNull
                            ?.displayName ??
                        classLabelOf(f.classIndex, titleFromIndex(f.classIndex!)),
            ),
            FactRow(
              l.catalogSubclass,
              f.subclassIndex == null ? null : titleFromIndex(f.subclassIndex!),
            ),
            SectionHeader.flush(l.catalogDescription),
            f.description.isEmpty ? Text(l.catalogNoDescription) : Paragraphs(f.description),
            OriginalText(shown: f.description, original: f.original, field: 'description'),
            if (f.trigger case final trigger?) ...[
              Text(l.catalogClassTrigger(trigger)),
              OriginalText(shown: [trigger], original: f.original, field: 'trigger', rich: false),
            ],
          ],
        ),
      ),
    );
  }
}
