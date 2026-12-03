import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/data/models.dart' show ClassDetail, Feature, RaceDetail, Trait;
import '../../catalog/ui/detail_widgets.dart';
import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

class TraitsAsyncSection<T> extends StatelessWidget {
  const TraitsAsyncSection({
    super.key,
    required this.title,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final String title;
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final List<Widget> Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(title),
        ...value.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (error, _) => [
            Text(describeApiError(error)),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l5e.sheetTraitsRetry),
            ),
          ],
          data: builder,
        ),
      ],
    );
  }
}

class ClassFeatures extends ConsumerWidget {
  const ClassFeatures({super.key, required this.characterClass});

  final CharacterClass characterClass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final cls = characterClass;
    final detail = ref.watch(classDetailProvider(cls.classIndex));
    return TraitsAsyncSection<ClassDetail>(
      title: l.sheetFeaturesClassTitle(cls.localizedName, cls.level),
      value: detail,
      onRetry: () => ref.invalidate(classDetailProvider(cls.classIndex)),
      builder: (data) {
        final features = <Feature>[
          for (final level in data.levels)
            if (level.level <= cls.level) ...level.features,
        ];
        final subclass = data.subclasses.where((s) => s.index == cls.subclassIndex).firstOrNull;
        final subclassFeatures = [
          if (subclass != null)
            for (final f in subclass.features)
              if (f.level <= cls.level) f,
        ];
        if (features.isEmpty && subclassFeatures.isEmpty) {
          return [Text(l.sheetFeaturesNone)];
        }
        return [
          for (final f in features)
            ExpandableEntry(
              title: featureName(
                f.name,
                contentLanguage: f.language,
                translated: f.original != null,
              ),
              originalTitle: f.name,
              subtitle: l.sheetFeaturesLevel(f.level),
              description: f.description,
            ),
          for (final f in subclassFeatures)
            ExpandableEntry(
              title: featureName(
                f.name,
                contentLanguage: f.language,
                translated: f.original != null,
              ),
              originalTitle: f.name,
              subtitle: l.sheetFeaturesSubclassLevel(subclass!.name, f.level),
              description: f.description,
            ),
        ];
      },
    );
  }
}

class RaceTraits extends ConsumerWidget {
  const RaceTraits({super.key, required this.raceIndex, this.subraceIndex});

  final String raceIndex;
  final String? subraceIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final detail = ref.watch(raceDetailProvider(raceIndex));
    return TraitsAsyncSection<RaceDetail>(
      title: l.sheetTraitsRacial,
      value: detail,
      onRetry: () => ref.invalidate(raceDetailProvider(raceIndex)),
      builder: (data) {
        final subrace = data.subraces.where((s) => s.index == subraceIndex).firstOrNull;
        final traits = <Trait>[...data.traits, ...?subrace?.traits];
        if (traits.isEmpty) return [Text(l.sheetTraitsRacialNone)];
        return [for (final t in traits) ExpandableEntry(title: t.name, description: t.description)];
      },
    );
  }
}
