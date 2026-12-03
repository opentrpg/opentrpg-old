import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/empty_state.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'attitude_controls.dart';
import 'initiative_panel.dart';
import 'initiative_toolbar.dart';

final encounterAddButtonStyle = OutlinedButton.styleFrom(
  minimumSize: const Size(0, 40),
  padding: const EdgeInsets.symmetric(horizontal: 6),
);

class InitiativeColumn extends StatelessWidget {
  const InitiativeColumn({
    super.key,
    required this.titled,
    required this.onPrevious,
    required this.onNext,
    required this.encounter,
    required this.visible,
    required this.selected,
    required this.filter,
    required this.onFilter,
    required this.onSelect,
    required this.onRoll,
    required this.onEnd,
    required this.onAddParty,
    required this.onEditInitiative,
    required this.onAddCreature,
    required this.onAddGroup,
  });

  final bool titled;

  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Encounter encounter;
  final List<Combatant> visible;
  final Set<String> selected;
  final Attitude? filter;
  final ValueChanged<Attitude?> onFilter;
  final void Function(Combatant, SelectMode) onSelect;
  final VoidCallback onRoll;
  final VoidCallback onEnd;
  final VoidCallback onAddParty;
  final ValueChanged<Combatant> onEditInitiative;
  final VoidCallback onAddCreature;
  final VoidCallback onAddGroup;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final compact = !titled && !encounter.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titled)
          SectionHeader(
            l.encounterInitiativeTitle,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          )
        else
          const SizedBox(height: 4),
        if (compact)
          InitiativeToolbar(
            encounter: encounter,
            filter: filter,
            onFilter: onFilter,
            onPrevious: onPrevious,
            onNext: onNext,
            onRoll: onRoll,
            onEnd: onEnd,
            onAddCreature: onAddCreature,
            onAddGroup: onAddGroup,
          )
        else if (!encounter.isEmpty) ...[
          OfflineAware(
            builder: (context, canWrite) => Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: l.encounterRollTooltip(titled ? 'I' : l.encounterShortcutShiftI),
                      child: FilledButton.tonalIcon(
                        key: const Key('encounter-roll'),
                        style: tonalButtonStyle(context).merge(encounterAddButtonStyle),
                        onPressed: canWrite ? onRoll : null,
                        icon: const AppIcon(AppIcons.dice),
                        label: Text(
                          l.encounterRollButton,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('encounter-end'),
                      style: encounterAddButtonStyle,
                      onPressed: canWrite ? onEnd : null,
                      child: Text(l.encounterEnd, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: AttitudeFilter(
              combatants: encounter.combatants,
              value: filter,
              onChanged: onFilter,
            ),
          ),
        ],
        Expanded(
          child: encounter.isEmpty
              ? EmptyState(
                  title: l.encounterNobodyTitle,
                  icon: AppIcons.sword,
                  message: l.encounterNobodyMessage,
                  actions: [
                    OfflineAware(
                      builder: (context, canWrite) => titled
                          ? FilledButton(
                              key: const Key('encounter-add-party'),
                              onPressed: canWrite ? onAddParty : null,
                              child: Text(l.encounterAddParty),
                            )
                          : FilledButton.icon(
                              key: const Key('encounter-start'),
                              onPressed: canWrite ? onAddParty : null,
                              icon: const AppIcon(AppIcons.sword, size: 18),
                              label: Text(l.encounterStart),
                            ),
                    ),
                  ],
                )
              : InitiativeList(
                  encounter: encounter,
                  combatants: visible,
                  selected: selected,
                  onSelect: onSelect,
                  onEditInitiative: onEditInitiative,
                ),
        ),
        if (!compact) ...[
          const Divider(height: 1),
          OfflineAware(
            builder: (context, canWrite) => Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('encounter-add-creature'),
                      onPressed: canWrite ? onAddCreature : null,
                      style: encounterAddButtonStyle,
                      child: Text(
                        l.encounterAddCreature,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('encounter-add-group'),
                      onPressed: canWrite ? onAddGroup : null,
                      style: encounterAddButtonStyle,
                      child: Text(
                        l.encounterAddGroup,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
