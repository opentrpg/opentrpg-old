import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';

import '../../../dnd5e_routes.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/spell_combat.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import 'resources_section.dart' show SpellSlotsSection;
import 'spells_section.dart';
import 'wild_magic_surge.dart';

class SpellListSection extends ConsumerStatefulWidget {
  const SpellListSection({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
    this.spellRows = const [],
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  final List<Widget> spellRows;

  @override
  ConsumerState<SpellListSection> createState() => _SpellListSectionState();
}

class _SpellListSectionState extends ConsumerState<SpellListSection> {
  bool _availableOnly = true;

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    final theme = Theme.of(context);
    final l = context.l5e;
    final all = combatSpellsOf(ref, c, castableOnly: false) ?? const <CombatSpellEntry>[];
    final castable = {
      for (final s in all)
        if (s.spell.requirements.isEmpty
            ? isCastable(c, s.spell, s.spell.level ?? s.detail.level)
            : isAvailableNow(s.spell.requirements))
          s.detail.index,
    };
    final hasUnprepared = castable.length < all.length;
    final shown = !_availableOnly || !hasUnprepared
        ? all
        : [
            for (final s in all)
              if (castable.contains(s.detail.index)) s,
          ];
    final prepares = c.sheet.spellcasting.any((s) => s.preparedMax != null);
    final surgeTable = wildMagicSurgeTable(ref, c);
    final levels = {for (final s in shown) s.detail.level}.toList()..sort();
    return Column(
      key: const Key('spell-list'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpellSlotsSection(character: c, canEdit: widget.canEdit),
        ...widget.spellRows,
        if ((hasUnprepared || (prepares && widget.canEdit)) && CombatWide.of(context))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                if (hasUnprepared) ...[
                  Text(
                    l.spellsShow,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AvailableNowFilter(
                    key: const Key('spells-filter'),
                    selected: _availableOnly,
                    onChanged: (value) => setState(() => _availableOnly = value),
                  ),
                ],
                const Spacer(),
                if (prepares && widget.canEdit)
                  FilledButton.tonalIcon(
                    key: const Key('spells-prepare'),
                    style: tonalButtonStyle(context),
                    onPressed: () => context.push(Dnd5eRoutes.prepareSpells(c.id)),
                    icon: const AppIcon(AppIcons.spellbook, size: 18),
                    label: Text(l.spellsPrepare),
                  ),
              ],
            ),
          )
        else if (hasUnprepared || (prepares && widget.canEdit))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (hasUnprepared)
                  AvailableNowFilter(
                    key: const Key('spells-filter'),
                    selected: _availableOnly,
                    onChanged: (value) => setState(() => _availableOnly = value),
                  ),
                if (prepares && widget.canEdit)
                  OutlinedButton.icon(
                    key: const Key('spells-prepare'),
                    onPressed: () => context.push(Dnd5eRoutes.prepareSpells(c.id)),
                    icon: const AppIcon(AppIcons.spellbook, size: 18),
                    label: Text(l.spellsPrepare),
                  ),
              ],
            ),
          ),
        for (final level in levels)
          CombatGroup(
            key: Key('spell-level-group-$level'),
            title: level == 0 ? l.spellsCantrips : l.spellsLevel(level),
            children: [
              for (final s in shown)
                if (s.detail.level == level)
                  SpellRow(
                    key: Key('combat-spell-${s.detail.index}'),
                    character: c,
                    spell: s.spell,
                    detail: s.detail,
                    canEdit: widget.canEdit,
                    surgeTable: surgeTable,
                    castable: castable.contains(s.detail.index),
                    showRolls: false,
                  ),
            ],
          ),
        if (all.isEmpty && c.spells.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l.spellsLoading, style: theme.textTheme.bodySmall),
          ),
      ],
    );
  }
}
