import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../../characters/domain/character_format.dart';
import '../../../characters/domain/class_theme.dart';
import '../../../characters/ui/character_tabs.dart' show titleFromSpellIndex;
import '../../../l10n/dnd5e_l10n.dart';
import '../../party_models.dart';
import 'party_hp_bar.dart';
import 'party_member_chips.dart';
import 'party_member_portrait.dart';

class PartyMemberRow extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final m = member;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    final classTheme = classThemeOf(mainClassIndexOf(m.classes));
    final accent = classAccent(context, ref, mainClassIndexOf(m.classes));
    final low = HpBar.isLow(m);
    final classes = memberClassesLabel(m, l);
    final hpText = m.temporaryHitPoints > 0
        ? l.partyMemberHpWithTemp(m.hitPointsCurrent, m.hitPointsMax, m.temporaryHitPoints)
        : l.partyMemberHp(m.hitPointsCurrent, m.hitPointsMax);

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
              child: PartyMemberPortrait(member: m, accent: accent),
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
                          style: AppTypography.name(theme.textTheme.titleMedium),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (m.concentratingOnSpellIndex != null)
                        Tooltip(
                          message: l.partyMemberConcentration(
                            titleFromSpellIndex(m.concentratingOnSpellIndex!),
                          ),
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
                          child: ReservedGold(
                            reason: GoldReason.turn,
                            child: Tooltip(
                              message: l.partyMemberInspiration,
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
                          l.partyMemberClassLevel(classes, m.level),
                          style: theme.textTheme.bodySmall?.copyWith(color: accent),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  HpBar(member: m),
                  const SizedBox(height: 2),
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
                        l.partyMemberStats(
                          m.armorClass,
                          formatModifier(m.initiative),
                          m.passivePerception,
                        ),
                        key: Key('party-stats-${m.id}'),
                        style: theme.textTheme.bodySmall?.merge(AppTypography.numeric),
                      ),
                    ],
                  ),
                  if (m.isDown)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        m.isDead
                            ? l.partyMemberDead
                            : l.partyMemberDeathSaves(m.deathSaveSuccesses, m.deathSaveFailures),
                        key: Key('party-death-${m.id}'),
                        style: theme.textTheme.bodySmall
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: tokens.blood),
                      ),
                    ),
                  if (PartyMemberChips.hasAny(m))
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: PartyMemberChips(member: m, conditionNames: conditionNames),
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
