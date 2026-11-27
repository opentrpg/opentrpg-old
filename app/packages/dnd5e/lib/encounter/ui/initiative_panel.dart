import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'hp_block.dart';

/// How a click on a row selects: alone, added to the selection (Ctrl) or the
/// range from the last one (Shift).
enum SelectMode { single, toggle, range }

/// The combatants in turn order, one row each: initiative, picture, name with
/// attitude and kind, hit points and their bar. The one whose turn it is wears
/// the gold border ([GoldReason.turn]); the selected ones a raised background.
class InitiativeList extends StatelessWidget {
  const InitiativeList({
    super.key,
    required this.encounter,
    required this.combatants,
    required this.selected,
    required this.onSelect,
    required this.onEditInitiative,
    this.onContextMenu,
  });

  final Encounter encounter;

  /// The combatants shown (the filter may hide some), in turn order.
  final List<Combatant> combatants;
  final Set<String> selected;
  final void Function(Combatant combatant, SelectMode mode) onSelect;
  final ValueChanged<Combatant> onEditInitiative;

  /// Right click or long press on a row, at a global position.
  final void Function(Combatant combatant, Offset position)? onContextMenu;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const Key('initiative-list'),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
      itemCount: combatants.length,
      itemBuilder: (context, i) {
        final c = combatants[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: CombatantRow(
            combatant: c,
            active: c.id == encounter.activeCombatantId,
            selected: selected.contains(c.id),
            onSelect: (mode) => onSelect(c, mode),
            onEditInitiative: () => onEditInitiative(c),
            onContextMenu: onContextMenu == null ? null : (p) => onContextMenu!(c, p),
          ),
        );
      },
    );
  }
}

/// One combatant of the [InitiativeList].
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
                    _InitiativeBox(combatant: c, onTap: onEditInitiative),
                    const SizedBox(width: 6),
                    CombatantAvatar(combatant: c),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // The whole name on hover when it does not fit; a long
                          // press stays for the context menu.
                          Tooltip(
                            message: c.name,
                            triggerMode: TooltipTriggerMode.manual,
                            excludeFromSemantics: true,
                            child: Text(
                              c.name,
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _AttitudeLine(combatant: c),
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
                            '+${c.temporaryHitPoints} temp',
                            style: theme.textTheme.labelSmall
                                ?.merge(AppTypography.numeric)
                                .copyWith(color: tokens.arcaneText),
                          ),
                      ],
                    ),
                  ],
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
        c.name,
        c.attitude.label,
        c.kindLabel,
        'Iniciativa ${c.initiative ?? 'sin tirar'}',
        'PG ${c.hitPointsCurrent} de ${c.hitPointsMax}',
        if (c.isDown) downLabel(c),
        if (active) 'Es su turno',
      ].join(', '),
      child: row,
    );
    // Whose turn it is: the only gold of the panel.
    return active ? ReservedGold(reason: GoldReason.turn, child: semantic) : semantic;
  }
}

/// "Muerto" for a creature at 0 hit points, "Inconsciente" for a character.
String downLabel(Combatant c) => c.isCreature ? 'Muerto' : 'Inconsciente';

/// "Enemigo · Monstruo" in the attitude colour, or the down state.
class _AttitudeLine extends StatelessWidget {
  const _AttitudeLine({required this.combatant});

  final Combatant combatant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final c = combatant;
    if (c.isDown) {
      return Row(
        children: [
          AppIcon(AppIcons.skull, size: 14, color: tokens.bloodText),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${downLabel(c)} · ${c.kindLabel}',
              key: Key('combatant-down-${c.id}'),
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.bloodText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: c.attitude.label,
            style: TextStyle(color: attitudeTextColor(context, c.attitude), fontWeight: FontWeight.w600),
          ),
          TextSpan(text: ' · ${c.kindLabel}'),
        ],
      ),
      key: Key('combatant-attitude-${c.id}'),
      style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// The initiative roll in tabular figures ("—" before rolling); a click edits it.
class _InitiativeBox extends StatelessWidget {
  const _InitiativeBox({required this.combatant, required this.onTap});

  final Combatant combatant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final value = combatant.initiative;
    return Tooltip(
      message: 'Cambiar iniciativa',
      child: InkWell(
        key: Key('combatant-initiative-${combatant.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 40,
          height: 48,
          child: Center(
            child: Text(
              value?.toString() ?? '—',
              style: theme.textTheme.titleMedium
                  ?.merge(AppTypography.numeric)
                  .copyWith(color: value == null ? tokens.boneMuted : tokens.bone),
            ),
          ),
        ),
      ),
    );
  }
}
