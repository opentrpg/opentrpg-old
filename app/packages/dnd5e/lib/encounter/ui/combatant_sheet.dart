import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/stat_tiles.dart';

import '../../catalog/data/beast_models.dart';
import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/ui/beast_page.dart' show BeastStatblock, creatureTypeLabel;
import '../../characters/domain/character_format.dart' show formatModifier, sizeLabel;
import '../../characters/models.dart' show classesLabel;
import '../../session/ui/dm/dm_character_sheet.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'hp_block.dart';

/// "Humanoide pequeño (goblinoide)" for a creature, "Guerrero 3 · Nivel 3"
/// for a character, or the kind while the creature loads.
String combatantSubtitle(Combatant c, Beast? beast) {
  if (c.isCreature) {
    if (beast == null) return c.kindLabel;
    final type = creatureTypeLabel(beast.type);
    final kind = '${type[0].toUpperCase()}${type.substring(1)} ${sizeLabel(beast.size).toLowerCase()}';
    return beast.subtype == null ? kind : '$kind (${beast.subtype})';
  }
  final m = c.character;
  if (m == null) return c.kindLabel;
  final classes = m.classes.isEmpty ? 'Sin clase' : classesLabel(m.classes);
  return '${c.kindLabel} · $classes · Nivel ${m.level}';
}

/// Speed in metres, as the sheet shows it ("9 m"); feet / 5 × 1.5.
String speedInMeters(int feet) {
  final meters = feet / 5 * 1.5;
  return meters == meters.roundToDouble() ? '${meters.round()} m' : '${meters.toStringAsFixed(1)} m';
}

/// The header of a combatant's sheet: picture, name and what it is. [trailing]
/// holds the window buttons when the sheet is a tab or a window.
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
    final beast = c.creatureIndex == null ? null : ref.watch(beastDetailProvider(c.creatureIndex!)).value;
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
                  c.name,
                  key: Key('sheet-name-${c.id}'),
                  style: theme.textTheme.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  combatantSubtitle(c, beast),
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

/// The body of a combatant's sheet: hit points with the "Cambio de vida"
/// card, armor class, speed and initiative, then the statblock of a creature
/// or the way to the full sheet of a character.
class CombatantSheetBody extends ConsumerWidget {
  const CombatantSheetBody({super.key, required this.campaignId, required this.combatant, this.attitude});

  final String campaignId;
  final Combatant combatant;

  /// The attitude selector, above the hit points.
  final Widget? attitude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = combatant;
    final beast = c.creatureIndex == null ? null : ref.watch(beastDetailProvider(c.creatureIndex!));
    final speed = c.isCreature
        ? beast?.value?.speeds['walk']
        : c.character?.speed;
    return ListView(
      key: Key('combatant-sheet-${c.id}'),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      children: [
        if (attitude != null) ...[attitude!, const SizedBox(height: 12)],
        StoneCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HitPointsFigure(combatant: c),
              const SizedBox(height: 6),
              CombatantHpBar(combatant: c, height: 8),
              const SizedBox(height: 12),
              HitPointsChangeCard(key: ValueKey('hp-card-${c.id}'), campaignId: campaignId, combatants: [c]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StatTileGrid(
          children: [
            StatTile(statKey: 'enc-ac-${c.id}', label: 'CA', value: '${c.armorClass}'),
            StatTile(
              statKey: 'enc-speed-${c.id}',
              label: 'Velocidad',
              value: speed == null ? '—' : speedInMeters(speed),
            ),
            StatTile(
              statKey: 'enc-init-${c.id}',
              label: 'Iniciativa',
              value: c.initiative?.toString() ?? formatModifier(c.initiativeBonus),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (c.isCreature)
          switch (beast?.value) {
            final b? => BeastStatblock(beast: b, shrinkWrap: true),
            _ when beast?.hasError ?? false => const Padding(
              padding: EdgeInsets.all(12),
              child: Text('No se pudo cargar la ficha de la criatura.'),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          }
        else if (c.characterId != null)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              key: Key('sheet-open-character-${c.id}'),
              onPressed: () =>
                  showDmCharacterSheet(context, campaignId: campaignId, characterId: c.characterId!),
              child: const Text('Abrir hoja completa'),
            ),
          ),
      ],
    );
  }
}
