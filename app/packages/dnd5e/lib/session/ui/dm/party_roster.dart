import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/files/authenticated_image.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/resin.dart';
import 'package:opentrpg_core/core/theme/textures.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../../catalog/data/models.dart' show Condition;
import '../../../characters/domain/character_format.dart';
import '../../../characters/domain/class_theme.dart';
import '../../../characters/models.dart' show RestKind, classesLabel;
import '../../../characters/ui/character_tabs.dart' show titleFromSpellIndex;
import '../../party_models.dart';

/// The party at a glance for the DM: one row per active character. Tapping a
/// row calls [onOpen]; its checkbox toggles it in
/// [selected] through [onToggle].
class PartyRoster extends StatelessWidget {
  const PartyRoster({
    super.key,
    required this.members,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
    this.conditions = const [],
  });

  final List<PartyMember> members;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final ValueChanged<PartyMember> onOpen;

  /// SRD conditions, for their names.
  final List<Condition> conditions;

  @override
  Widget build(BuildContext context) {
    if (members.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text('No hay personajes activos en la campaña.', key: Key('party-empty')),
        ),
      );
    }
    final names = {for (final c in conditions) c.index: c.displayName};
    return RuneCard(
      key: const Key('party-roster'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (i, m) in members.indexed) ...[
            if (i > 0) const Divider(height: 1),
            PartyMemberRow(
              member: m,
              selected: selected.contains(m.id),
              conditionNames: names,
              onToggle: () => onToggle(m.id),
              onOpen: () => onOpen(m),
            ),
          ],
        ],
      ),
    );
  }
}

/// One character of the [PartyRoster]: its checkbox for the party actions,
/// the portrait in a small resin ring, name and class, a thin hit point bar
/// (in [AppTokens.blood] at 25 % or less) and the hit points in tabular
/// figures. Tapping the row opens the sheet.
class PartyMemberRow extends StatelessWidget {
  const PartyMemberRow({
    super.key,
    required this.member,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
    this.conditionNames = const {},
  });

  final PartyMember member;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final Map<String, String> conditionNames;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final classTheme = classThemeOf(mainClassIndexOf(m.classes));
    final accent = classAccentOf(context, mainClassIndexOf(m.classes));
    final low = HpBar.isLow(m);
    final classes = m.classes.isEmpty ? 'Sin clase' : classesLabel(m.classes);
    final hpText = m.temporaryHitPoints > 0
        ? 'PG ${m.hitPointsCurrent} / ${m.hitPointsMax} (+${m.temporaryHitPoints} temp.)'
        : 'PG ${m.hitPointsCurrent} / ${m.hitPointsMax}';

    return InkWell(
      key: Key('party-member-${m.id}'),
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              key: Key('party-select-${m.id}'),
              value: selected,
              onChanged: (_) => onToggle(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: _Portrait(member: m, accent: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.name,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (m.concentratingOnSpellIndex != null)
                        Tooltip(
                          message:
                              'Concentración: ${titleFromSpellIndex(m.concentratingOnSpellIndex!)}',
                          child: AppIcon(
                            AppIcons.anchor,
                            key: Key('party-concentration-${m.id}'),
                            size: 20,
                            color: tokens.arcane,
                          ),
                        ),
                      if (m.inspiration)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          // The inspiration is the player's resource of the turn.
                          child: ReservedGold(
                            reason: GoldReason.turn,
                            child: Tooltip(
                              message: 'Inspiración',
                              child: AppIcon(AppIcons.sparkles, size: 18, color: tokens.oldGold),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      AppIcon(classTheme.icon, size: 16, color: accent),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '$classes · Nivel ${m.level}',
                          style: theme.textTheme.bodySmall?.copyWith(color: accent),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  HpBar(member: m),
                  const SizedBox(height: 2),
                  // The stats drop to their own line when the row is too narrow
                  // for both (a phone with the portrait and the checkbox).
                  Wrap(
                    spacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        hpText,
                        key: Key('party-hp-${m.id}'),
                        style: theme.textTheme.labelLarge
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: low ? tokens.bloodText : null),
                      ),
                      Text(
                        'CA ${m.armorClass} · Inic. ${formatModifier(m.initiative)} · '
                        'Perc. ${m.passivePerception}',
                        key: Key('party-stats-${m.id}'),
                        style: theme.textTheme.bodySmall?.merge(AppTypography.numeric),
                      ),
                    ],
                  ),
                  if (m.isDown)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Salvaciones de muerte: ${m.deathSaveSuccesses} éxitos · '
                        '${m.deathSaveFailures} fallos',
                        key: Key('party-death-${m.id}'),
                        style: theme.textTheme.bodySmall
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: tokens.blood),
                      ),
                    ),
                  if (m.conditions.isNotEmpty ||
                      m.exhaustionLevel > 0 ||
                      m.pendingRest != null ||
                      m.spellPreparationPending ||
                      m.pendingLevelUpTo != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          if (m.pendingLevelUpTo != null)
                            Tooltip(
                              message: 'Nivel concedido: sube a nivel ${m.pendingLevelUpTo}',
                              child: Chip(
                                key: Key('party-levelup-${m.id}'),
                                avatar: AppIcon(
                                  AppIcons.levelUp,
                                  size: 16,
                                  color: tokens.emberText,
                                ),
                                label: Text(
                                  'Nivel ${m.pendingLevelUpTo}',
                                  style: AppTypography.numeric,
                                ),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          if (m.spellPreparationPending)
                            Tooltip(
                              message: 'Preparando conjuros',
                              child: Chip(
                                key: Key('party-preparing-${m.id}'),
                                avatar: AppIcon(
                                  AppIcons.spellbook,
                                  size: 16,
                                  color: tokens.arcaneText,
                                ),
                                label: const Text('Prepara'),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                          // A rest asked for waits for the DM's decision.
                          if (m.pendingRest != null)
                            ReservedGold(
                              reason: GoldReason.pending,
                              child: Tooltip(
                                message: 'Pide un ${m.pendingRest!.description}',
                                child: Chip(
                                  key: Key('party-rest-${m.id}'),
                                  avatar: AppIcon(
                                    m.pendingRest!.kind == RestKind.short
                                        ? AppIcons.campfire
                                        : AppIcons.moon,
                                    size: 16,
                                    color: tokens.oldGold,
                                  ),
                                  label: Text(
                                    m.pendingRest!.kind == RestKind.short
                                        ? 'Descanso corto'
                                        : 'Descanso largo',
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          for (final c in m.conditions)
                            Chip(
                              key: Key('party-condition-${m.id}-${c.index}'),
                              avatar: AppIcon(AppIcons.chains, size: 16, color: tokens.boneMuted),
                              label: Text(conditionTitle(c.index, conditionNames[c.index], c.note)),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                          if (m.exhaustionLevel > 0)
                            Chip(
                              key: Key('party-exhaustion-${m.id}'),
                              label: Text('Agotamiento ${m.exhaustionLevel}'),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.member, required this.accent});

  final PartyMember member;
  final Color accent;

  static const _size = 36.0;
  static const _ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final url = member.portraitUrl;
    final initial = member.name.isEmpty ? '?' : member.name[0].toUpperCase();
    return SizedBox(
      width: _size + 2 * _ring,
      height: _size + 2 * _ring,
      child: ResinSurface(
        key: Key('party-ring-${member.id}'),
        shape: const CircleBorder(),
        seed: 11,
        glitter: 0.6,
        child: Padding(
          padding: const EdgeInsets.all(_ring),
          child: ClipOval(
            child: url == null
                ? ColoredBox(
                    color: context.tokens.stoneRaised,
                    child: Center(
                      child: Text(initial, style: TextStyle(color: accent, fontSize: 16)),
                    ),
                  )
                : AuthenticatedImage(url: url, width: _size, height: _size, compact: true),
          ),
        ),
      ),
    );
  }
}

/// Thin hit point bar: the current hit points in resin, or in
/// [AppTokens.blood] at 25 % or less ([isLow]), then the temporary ones in the
/// arcane colour, over the track of what is missing.
class HpBar extends StatelessWidget {
  const HpBar({super.key, required this.member});

  final PartyMember member;

  static const height = 6.0;

  /// At 25 % of the maximum or less.
  static bool isLow(PartyMember member) {
    final max = member.hitPointsMax < 1 ? 1 : member.hitPointsMax;
    return member.hitPointsCurrent.clamp(0, max) / max <= 0.25;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final max = member.hitPointsMax < 1 ? 1 : member.hitPointsMax;
    final current = member.hitPointsCurrent.clamp(0, max);
    final temp = member.temporaryHitPoints < 0 ? 0 : member.temporaryHitPoints;
    final low = isLow(member);
    return Semantics(
      label: 'Barra de PG',
      value: '$current de $max',
      child: ClipRRect(
        key: Key('party-hp-bar-${member.id}'),
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: ColoredBox(
            color: tokens.stoneRaised,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (current > 0)
                  Expanded(
                    flex: current,
                    child: low
                        ? ColoredBox(
                            key: Key('party-hp-low-${member.id}'),
                            color: tokens.blood,
                            child: const SizedBox.expand(),
                          )
                        : ResinSurface(
                            key: Key('party-hp-fill-${member.id}'),
                            shape: const RoundedRectangleBorder(),
                            seed: 7,
                          ),
                  ),
                if (temp > 0)
                  Expanded(
                    flex: temp,
                    child: ColoredBox(
                      key: Key('party-temp-bar-${member.id}'),
                      color: tokens.arcane,
                      child: const SizedBox.expand(),
                    ),
                  ),
                if (max - current > 0) Spacer(flex: max - current),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
