import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';

import '../../catalog/domain/catalog_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/spell_category.dart';
import '../domain/class_theme.dart' show classLabelOf;
import '../models.dart';
import 'prepare_spell_row.dart';

class PrepareClassSection extends StatefulWidget {
  const PrepareClassSection({
    super.key,
    required this.prepClass,
    required this.selected,
    required this.onToggle,
  });

  final PreparationClass prepClass;
  final Set<String> selected;
  final void Function(String index, bool on) onToggle;

  @override
  State<PrepareClassSection> createState() => _PrepareClassSectionState();
}

class _PrepareClassSectionState extends State<PrepareClassSection> {
  String _query = '';
  int? _level;
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final c = widget.prepClass;
    final theme = Theme.of(context);
    final count = widget.selected.length;
    final full = count >= c.max;
    final levels = ({for (final s in c.candidates) s.level}.toList()..sort());
    final categories = [
      for (final cat in SpellCategory.values)
        if (c.candidates.any((s) => s.category == cat.apiValue)) cat,
    ];
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final s in c.candidates)
        if ((_level == null || s.level == _level) &&
            (_category == null || s.category == _category) &&
            (query.isEmpty || s.name.toLowerCase().contains(query)))
          s,
    ];
    final key = c.classIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          classLabelOf(c.classIndex, c.className),
          padding: const EdgeInsets.only(top: 16, bottom: 8),
        ),
        Text(
          l.prepareSpellsCounter(count, c.max),
          key: Key('prepare-counter-$key'),
          style: theme.textTheme.titleMedium?.copyWith(
            color: count > c.max ? theme.colorScheme.error : null,
          ),
        ),
        if (c.alwaysPrepared.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.prepareSpellsAlways, style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final s in c.alwaysPrepared)
                Chip(
                  key: Key('prepare-always-${s.index}'),
                  avatar: SpellCategoryIcon(s.category, size: 16),
                  label: Text(s.name),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        TextField(
          key: Key('prepare-search-$key'),
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            labelText: l.prepareSpellsSearch,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final level in levels)
              FilterChip(
                key: Key('prepare-level-$key-$level'),
                label: Text(spellLevelLabel(l, level)),
                selected: _level == level,
                onSelected: (on) => setState(() => _level = on ? level : null),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
        if (categories.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final cat in categories)
                FilterChip(
                  key: Key('prepare-category-$key-${cat.apiValue}'),
                  avatar: AppIconForCategory(cat),
                  label: Text(cat.label),
                  selected: _category == cat.apiValue,
                  onSelected: (on) => setState(() => _category = on ? cat.apiValue : null),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        const SizedBox(height: 4),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l.prepareSpellsNoMatch),
          ),
        for (final s in shown)
          PrepareSpellRow(
            key: Key('prepare-spell-${s.index}'),
            spell: s,
            selected: widget.selected.contains(s.index),
            onToggle: !widget.selected.contains(s.index) && full
                ? null
                : (on) => widget.onToggle(s.index, on),
          ),
      ],
    );
  }
}

class AppIconForCategory extends StatelessWidget {
  const AppIconForCategory(this.category, {super.key});

  final SpellCategory category;

  @override
  Widget build(BuildContext context) => SpellCategoryIcon(category.apiValue, size: 16);
}
