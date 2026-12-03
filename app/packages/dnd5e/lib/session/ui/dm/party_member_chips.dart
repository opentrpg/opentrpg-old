import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../../characters/domain/character_format.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../party_models.dart';
import '../../../characters/domain/rest_descriptions.dart';
import '../../../ui/rule_icon_widgets.dart';

class PartyMemberChips extends StatelessWidget {
  const PartyMemberChips({super.key, required this.member, this.conditionNames = const {}});

  final PartyMember member;
  final Map<String, String> conditionNames;

  static bool hasAny(PartyMember m) =>
      m.conditions.isNotEmpty ||
      m.exhaustionLevel > 0 ||
      m.pendingRest != null ||
      m.spellPreparationPending ||
      m.pendingLevelUpTo != null;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final tokens = context.tokens;
    final l = context.l5e;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        if (m.pendingLevelUpTo != null)
          Tooltip(
            message: l.partyMemberLevelUpTooltip(m.pendingLevelUpTo!),
            child: Chip(
              key: Key('party-levelup-${m.id}'),
              avatar: AppIcon(AppIcons.levelUp, size: 16, color: tokens.emberText),
              label: Text(l.partyMemberLevelUp(m.pendingLevelUpTo!), style: AppTypography.numeric),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
          ),
        if (m.spellPreparationPending)
          Tooltip(
            message: l.partyMemberPreparingTooltip,
            child: Chip(
              key: Key('party-preparing-${m.id}'),
              avatar: AppIcon(AppIcons.spellbook, size: 16, color: tokens.arcaneText),
              label: Text(l.partyMemberPreparing),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
          ),
        if (m.pendingRest != null)
          ReservedGold(
            reason: GoldReason.pending,
            child: Tooltip(
              message: l.partyMemberRestTooltip(describeDnd5eRest(l, m.pendingRest!)),
              child: Chip(
                key: Key('party-rest-${m.id}'),
                avatar: AppIcon(
                  m.pendingRest!.kind != Dnd5eRest.long ? AppIcons.campfire : AppIcons.moon,
                  size: 16,
                  color: tokens.oldGold,
                ),
                label: Text(
                  m.pendingRest!.kind != Dnd5eRest.long
                      ? l.partyMemberShortRest
                      : l.partyMemberLongRest,
                ),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        for (final c in m.conditions)
          Chip(
            key: Key('party-condition-${m.id}-${c.index}'),
            avatar:
                conditionGlyph(c.index, color: tokens.boneMuted) ??
                AppIcon(AppIcons.chains, size: 16, color: tokens.boneMuted),
            label: Text(conditionTitle(l, c.index, conditionNames[c.index], c.note)),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        if (m.exhaustionLevel > 0)
          Chip(
            key: Key('party-exhaustion-${m.id}'),
            avatar: conditionGlyph('exhaustion', color: tokens.boneMuted),
            label: Text(l.partyMemberExhaustion(m.exhaustionLevel)),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
      ],
    );
  }
}
