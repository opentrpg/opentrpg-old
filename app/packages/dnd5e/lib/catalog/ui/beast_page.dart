import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart' show NameWithSource;

import '../../dnd5e_routes.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/beast_models.dart';
import '../data/catalog_controllers.dart';
import 'beast_labels.dart';
import 'beast_statblock.dart';
import 'detail_widgets.dart';

export 'beast_actions.dart' show BeastRollChips;
export 'beast_labels.dart' show creatureKindLabel, creatureTypeLabel;
export 'beast_statblock.dart' show BeastStatblock;

class BeastTile extends StatelessWidget {
  const BeastTile({super.key, required this.beast});

  final BeastSummary beast;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return ListTile(
      key: Key('beast-${beast.index}'),
      title: NameWithSource(beast.displayName, beast.source),
      subtitle: compendiumSubtitle(
        shown: beast.displayName,
        original: beast.originalName,
        facts: [
          if (!beast.isBeast) creatureTypeLabel(beast.type),
          l.catalogBeastChallengeShort(beast.challengeRatingText),
          l.catalogBeastArmorClassShort(beast.armorClass),
          l.catalogBeastHitPointsShort(beast.hitPoints),
          formatBeastSpeeds(l, beast.speeds, beast.speedTags),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Dnd5eRoutes.beast(beast.index)),
    );
  }
}

class BeastPage extends ConsumerWidget {
  const BeastPage({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(beastDetailProvider(index));
    return Scaffold(
      appBar: AppBar(title: Text(detail.value?.displayName ?? context.l5e.catalogBeastTitle)),
      body: CatalogAsyncBody<Beast>(
        value: detail,
        onRetry: () => ref.invalidate(beastDetailProvider(index)),
        builder: (b) => BeastStatblock(beast: b),
      ),
    );
  }
}
