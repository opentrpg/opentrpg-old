import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/infinite_scroll_list.dart';

import '../../catalog/data/models.dart' show SpellSummary;
import '../../catalog/domain/catalog_format.dart';
import '../../catalog/ui/catalog_detail_links.dart';
import '../../i18n/glossary.dart' show schoolLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/action_type.dart';
import '../../ui/spell_category.dart';

class SpellPickerResults extends StatelessWidget {
  const SpellPickerResults({
    super.key,
    required this.error,
    required this.loading,
    required this.items,
    required this.hasMore,
    required this.chosen,
    required this.isPicked,
    required this.onRetry,
    required this.onLoadMore,
    required this.onToggle,
  });

  final Object? error;
  final bool loading;
  final List<SpellSummary> items;
  final bool hasMore;
  final Set<String> chosen;
  final bool Function(String index) isPicked;
  final VoidCallback onRetry;
  final Future<void> Function() onLoadMore;
  final void Function(SpellSummary spell) onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    if (error != null && items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(describeApiError(error!), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l.spellPickerRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (loading && items.isEmpty) return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) return Center(child: Text(l.spellPickerNoMatch));
    return InfiniteScrollList(
      listKey: const Key('spell-picker-list'),
      itemCount: items.length,
      hasMore: hasMore,
      onLoadMore: onLoadMore,
      itemBuilder: (context, i) {
        final spell = items[i];
        final locked = chosen.contains(spell.index);
        final toggle = locked ? null : () => onToggle(spell);
        return ListTile(
          key: Key('picker-spell-${spell.index}'),
          enabled: !locked,
          onTap: toggle,
          leading: SpellCategoryIcon(spell.category),
          title: Text(spell.name),
          subtitle: CastingTimeSubtitle(
            castingTime: spell.castingTime,
            text: [
              spellLevelLabel(l, spell.level),
              if (spell.school != null) schoolLabel(spell.school!),
              if (spell.concentration) l.spellPickerConcentration,
            ].join(' · '),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DetailInfoButton(
                key: Key('detail-spell-${spell.index}'),
                onPressed: () => openSpellDetail(context, spell.index),
              ),
              Checkbox(
                value: locked || isPicked(spell.index),
                onChanged: toggle == null ? null : (_) => toggle(),
              ),
            ],
          ),
        );
      },
    );
  }
}
