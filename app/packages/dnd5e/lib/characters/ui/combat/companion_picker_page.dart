import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../../catalog/data/beast_models.dart';
import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/catalog_repository.dart' show catalogRepositoryProvider;
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

typedef CompanionCandidatesQuery = ({double maxCr, String? type});

final companionCandidatesProvider = FutureProvider.autoDispose
    .family<List<BeastSummary>, CompanionCandidatesQuery>(
      (ref, q) => ref.watch(catalogRepositoryProvider).creatures(maxCr: q.maxCr, type: q.type),
      retry: catalogNoRetry,
    );

class CompanionPickerPage extends ConsumerWidget {
  const CompanionPickerPage({super.key, required this.feature, this.budgetLeft});

  final CompanionFeature feature;

  final double? budgetLeft;

  bool _fits(double challengeRating) => budgetLeft == null || challengeRating <= budgetLeft!;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final filter = feature.filter;
    if (filter == null) return _closedList(context);
    final CompanionCandidatesQuery query = (
      maxCr: filter.maxChallengeRating,
      type: filter.types.length == 1 ? filter.types.single : null,
    );
    final beasts = ref.watch(companionCandidatesProvider(query));
    return Scaffold(
      appBar: AppBar(title: Text(l.companionChoose)),
      body: beasts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: ListTile(
            title: Text(describeApiError(error)),
            trailing: IconButton(
              tooltip: l.companionRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(companionCandidatesProvider(query)),
            ),
          ),
        ),
        data: (list) {
          final allowed = [
            for (final b in list)
              if (feature.allows(b.challengeRating, b.size, b.type) && _fits(b.challengeRating)) b,
          ];
          return ListView(
            key: const Key('companion-picker'),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  l.companionBeastsOf(feature.filterTextOf(l)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              if (allowed.isEmpty)
                ListTile(title: Text(l.companionNoBeasts))
              else
                for (final b in allowed)
                  ListTile(
                    key: Key('companion-beast-${b.index}'),
                    title: NameWithSource(b.displayName, b.source, showBase: true),
                    subtitle: Text(
                      [
                        companionSizeLabel(l, b.size),
                        l.companionCr(b.challengeRatingText),
                        l.companionAc(b.armorClass),
                        l.companionHp(b.hitPoints),
                        formatBeastSpeeds(context.l5e, b.speeds, b.speedTags),
                      ].where((e) => e.isNotEmpty).join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DetailInfoButton(
                          key: Key('detail-beast-${b.index}'),
                          onPressed: () => openBeastDetail(context, b.index),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => Navigator.of(context).pop((index: b.index, name: b.name)),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _closedList(BuildContext context) {
    final l = context.l5e;
    return Scaffold(
      appBar: AppBar(title: Text(l.companionChoose)),
      body: ListView(
        key: const Key('companion-picker'),
        children: [
          if (budgetLeft != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                l.companionBudgetLeft(_crText(budgetLeft!)),
                key: const Key('companion-budget-left'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          for (final k in feature.creatures)
            ListTile(
              key: Key('companion-creature-${k.index}'),
              enabled: _fits(k.challengeRating),
              title: Text(k.name),
              subtitle: Text(
                [
                  if (k.type.isNotEmpty) k.type,
                  if (k.size.isNotEmpty) companionSizeLabel(l, k.size),
                  l.companionCr(k.challengeRatingText),
                ].join(' · '),
              ),
              trailing: DetailInfoButton(
                key: Key('detail-creature-${k.index}'),
                onPressed: () => openBeastDetail(context, k.index),
              ),
              onTap: () => Navigator.of(context).pop((index: k.index, name: k.name)),
            ),
        ],
      ),
    );
  }
}

String _crText(double value) => switch (value) {
  0.125 => '1/8',
  0.25 => '1/4',
  0.5 => '1/2',
  _ when value == value.roundToDouble() => '${value.round()}',
  _ => value.toStringAsFixed(2).replaceAll('.', ','),
};
