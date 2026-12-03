import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'combatant_entity_line.dart';
import 'combatant_labels.dart';
import 'combatant_row_parts.dart';
import 'hp_block.dart';

enum SelectMode { single, toggle, range }

class CombatantRow extends StatelessWidget {
  const CombatantRow({
    super.key,
    required this.combatant,
    required this.active,
    required this.selected,
    required this.onSelect,
    required this.onEditInitiative,
    this.onContextMenu,
  });

  final Combatant combatant;
  final bool active;
  final bool selected;
  final ValueChanged<SelectMode> onSelect;
  final VoidCallback onEditInitiative;
  final ValueChanged<Offset>? onContextMenu;

  static SelectMode _modeFromKeyboard() {
    final keys = HardwareKeyboard.instance;
    if (keys.isShiftPressed) return SelectMode.range;
    if (keys.isControlPressed || keys.isMetaPressed) return SelectMode.toggle;
    return SelectMode.single;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    final c = combatant;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: active
          ? BorderSide(color: tokens.oldGold, width: 1.5)
          : BorderSide(color: selected ? tokens.rune : Colors.transparent),
    );
    final row = Material(
      color: selected || active ? tokens.stoneRaised : Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: GestureDetector(
        onSecondaryTapUp: onContextMenu == null ? null : (d) => onContextMenu!(d.globalPosition),
        onLongPressStart: onContextMenu == null ? null : (d) => onContextMenu!(d.globalPosition),
        child: InkWell(
          key: Key('combatant-row-${c.id}'),
          onTap: () => onSelect(_modeFromKeyboard()),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    InitiativeBox(combatant: c, onTap: onEditInitiative),
                    const SizedBox(width: 6),
                    CombatantAvatar(combatant: c),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Tooltip(
                            message: c.displayName,
                            triggerMode: TooltipTriggerMode.manual,
                            excludeFromSemantics: true,
                            child: Text(
                              c.displayName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          AttitudeLine(combatant: c),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${c.hitPointsCurrent}/${c.hitPointsMax}',
                          key: Key('combatant-hp-${c.id}'),
                          style: theme.textTheme.titleSmall
                              ?.merge(AppTypography.numeric)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                color: CombatantHpBar.isLow(c) ? tokens.bloodText : null,
                              ),
                        ),
                        if (c.temporaryHitPoints > 0)
                          Text(
                            l.combatantTemporary(c.temporaryHitPoints),
                            style: theme.textTheme.labelSmall
                                ?.merge(AppTypography.numeric)
                                .copyWith(color: tokens.arcaneText),
                          ),
                      ],
                    ),
                  ],
                ),
                if (c.entity case final entity?)
                  Padding(
                    padding: const EdgeInsets.only(left: 46),
                    child: CombatantEntityLine(combatantId: c.id, entity: entity),
                  ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 46),
                  child: CombatantHpBar(combatant: c),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final semantic = Semantics(
      selected: selected,
      label: [
        c.displayName,
        attitudeLabel(l, c.attitude),
        kindLabel(l, c),
        l.combatantInitiativeLabel(c.initiative?.toString() ?? l.combatantInitiativeUnrolled),
        l.combatantHpLabel(c.hitPointsCurrent, c.hitPointsMax),
        if (c.isDown) downLabel(l, c),
        if (c.entity case final entity?) combatantEntityText(l, entity),
        if (active) l.combatantActive,
      ].join(', '),
      child: row,
    );
    return active ? ReservedGold(reason: GoldReason.turn, child: semantic) : semantic;
  }
}
