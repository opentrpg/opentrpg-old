import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/catalog/catalog_models.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../catalog/data/beast_models.dart';
import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/ui/beast_page.dart' show creatureTypeLabel;
import '../../l10n/dnd5e_l10n.dart';
import 'creature_search.dart';

typedef CreaturePick = ({String index, int count});

Future<CreaturePick?> pickCreature(BuildContext context, String campaignId) =>
    showDialog<CreaturePick>(
      context: context,
      builder: (_) => _CreatureDialog(campaignId: campaignId),
    );

class _CreatureDialog extends ConsumerStatefulWidget {
  const _CreatureDialog({required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<_CreatureDialog> createState() => _CreatureDialogState();
}

class _CreatureDialogState extends ConsumerState<_CreatureDialog> {
  String _query = '';
  String _search = '';
  Timer? _debounce;
  BeastSummary? _picked;
  int _count = 1;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQuery(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _search = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final creatures = ref.watch(creaturesProvider(widget.campaignId));
    final q = _query.trim();
    final found = _search.isEmpty
        ? const <String>{}
        : {
            for (final b
                in ref
                        .watch(
                          creatureSearchProvider((campaignId: widget.campaignId, search: _search)),
                        )
                        .value ??
                    const <BeastSummary>[])
              b.index,
          };
    final names = {
      for (final s in ref.watch(catalogSourcesProvider).value ?? const <CatalogSource>[])
        s.id: s.name,
    };
    final builtIn = ref.watch(defaultGameSystemUiProvider).builtInSourceLabel;
    final matches = [
      for (final b in creatures.value ?? const <BeastSummary>[])
        if (q.isEmpty || creatureMatches(b, q) || found.contains(b.index)) b,
    ];
    return AlertDialog(
      title: Text(l.addCreatureTitle),
      content: SizedBox(
        width: 460,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('creature-search'),
              autofocus: true,
              decoration: InputDecoration(
                hintText: l.addCreatureSearch,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
              onChanged: _onQuery,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: creatures.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(creaturesProvider(widget.campaignId)),
                    child: Text(l.addCreatureLoadError),
                  ),
                ),
                data: (_) => matches.isEmpty
                    ? Center(child: Text(l.addCreatureNone))
                    : ListView.builder(
                        itemCount: matches.length,
                        itemBuilder: (context, i) {
                          final b = matches[i];
                          final picked = _picked?.index == b.index;
                          return ListTile(
                            key: Key('creature-option-${b.index}'),
                            dense: true,
                            selected: picked,
                            selectedTileColor: tokens.stoneRaised,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            title: Text(b.name),
                            subtitle: Text(
                              l.addCreatureSubtitle(
                                creatureSourceLabel(b, names, builtIn),
                                creatureTypeLabel(b.type),
                                b.challengeRatingText,
                                b.armorClass,
                                b.hitPoints,
                              ),
                              style: theme.textTheme.bodySmall?.merge(AppTypography.numeric),
                            ),
                            onTap: () => setState(() => _picked = b),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(l.addCreatureCount, style: theme.textTheme.labelLarge),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l.addCreatureLess,
                  onPressed: _count > 1 ? () => setState(() => _count--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$_count', key: const Key('creature-count'), style: AppTypography.numeric),
                IconButton(
                  tooltip: l.addCreatureMore,
                  onPressed: _count < 20 ? () => setState(() => _count++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.addCombatantCancel)),
        FilledButton(
          key: const Key('creature-add'),
          onPressed: _picked == null
              ? null
              : () => Navigator.pop(context, (index: _picked!.index, count: _count)),
          child: Text(_count == 1 ? l.addCreatureAdd : l.addCreatureAddCount(_count)),
        ),
      ],
    );
  }
}
