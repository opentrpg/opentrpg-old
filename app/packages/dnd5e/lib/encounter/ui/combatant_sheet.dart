import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/stat_tiles.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';

import '../../catalog/data/beast_models.dart';
import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/ui/beast_page.dart' show BeastStatblock, creatureTypeLabel;
import '../../i18n/glossary.dart';
import '../../characters/domain/character_format.dart' show formatModifier, sizeLabel;
import '../../characters/models.dart' show classesLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'combatant_labels.dart';
import 'hp_block.dart';
import '../../ui/measure_format.dart';

String combatantSubtitle(Dnd5eLocalizations l, Combatant c, Beast? beast) {
  if (c.isCreature) {
    if (beast == null) return kindLabel(l, c);
    final type = creatureTypeLabel(beast.type);
    final kind =
        '${type[0].toUpperCase()}${type.substring(1)} ${sizeLabel(beast.size).toLowerCase()}';
    return beast.subtype == null
        ? kind
        : '$kind (${localizedTerm(GlossaryGroup.creatureSubtypes, beast.subtype!)})';
  }
  final m = c.character;
  if (m == null) return kindLabel(l, c);
  final classes = m.classes.isEmpty ? l.combatantSheetNoClass : classesLabel(m.classes);
  return l.combatantSheetSubtitle(kindLabel(l, c), classes, m.level);
}

class CombatantSheetHeader extends ConsumerWidget {
  const CombatantSheetHeader({super.key, required this.combatant, this.trailing, this.dragHandle});

  final Combatant combatant;
  final Widget? trailing;
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final c = combatant;
    final beast = c.creatureIndex == null
        ? null
        : ref.watch(beastDetailProvider(c.creatureIndex!)).value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          ?dragHandle,
          CombatantAvatar(combatant: c, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.displayName,
                  key: Key('sheet-name-${c.id}'),
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  combatantSubtitle(context.l5e, c, beast),
                  style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class CombatantSheetBody extends ConsumerWidget {
  const CombatantSheetBody({
    super.key,
    required this.campaignId,
    required this.combatant,
    this.attitude,
  });

  final String campaignId;
  final Combatant combatant;

  final Widget? attitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = combatant;
    final beast = c.creatureIndex == null ? null : ref.watch(beastDetailProvider(c.creatureIndex!));
    final speed = c.isCreature ? beast?.value?.speeds['walk'] : c.character?.speed;
    return ListView(
      key: Key('combatant-sheet-${c.id}'),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      children: [
        if (attitude != null) ...[attitude!, const SizedBox(height: 12)],
        StyledCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HitPointsFigure(combatant: c),
              const SizedBox(height: 6),
              CombatantHpBar(combatant: c, height: 8),
              const SizedBox(height: 12),
              HitPointsChangeCard(
                key: ValueKey('hp-card-${c.id}'),
                campaignId: campaignId,
                combatants: [c],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StatTileGrid(
          children: [
            StatTile(
              statKey: 'enc-ac-${c.id}',
              label: l.combatantSheetAc,
              value: '${c.armorClass}',
            ),
            StatTile(
              statKey: 'enc-speed-${c.id}',
              label: l.combatantSheetSpeed,
              value: speed == null ? '—' : formatFeet(speed),
            ),
            StatTile(
              statKey: 'enc-init-${c.id}',
              label: l.combatantSheetInitiative,
              value: c.initiative?.toString() ?? formatModifier(c.initiativeBonus),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (c.isCreature)
          switch (beast?.value) {
            final b? => BeastStatblock(beast: b, shrinkWrap: true, inSheet: true),
            _ when beast?.hasError ?? false => Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l.combatantSheetLoadError),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          }
        else if (c.characterId != null)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: Key('sheet-open-character-${c.id}'),
              onPressed: () =>
                  openLocation(context, AppRoutes.character(c.characterId!), newTab: true),
              icon: const AppIcon(AppIcons.scroll, size: 20),
              label: Text(l.combatantSheetOpenFull),
            ),
          ),
      ],
    );
  }
}
