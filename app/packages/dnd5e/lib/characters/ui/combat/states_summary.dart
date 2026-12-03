import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_state_actions.dart';
import 'combat_states.dart';

class StatesSummary extends ConsumerWidget {
  const StatesSummary({super.key, required this.character, this.canEdit = false, this.onTap});

  final CharacterDetail character;
  final bool canEdit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final labels = combatStatesOf(l, ref, character).labels;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    labels.isEmpty ? l.vitalsNoStates : labels.join(' · '),
                    key: const Key('states-summary'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: labels.isEmpty ? context.tokens.boneMuted : context.tokens.bone,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        TextButton.icon(
          key: const Key('states-add'),
          onPressed: canEdit ? () => addCombatState(context, ref, character) : null,
          icon: const Icon(Icons.add, size: 18),
          label: Text(l.vitalsState, maxLines: 1, softWrap: false),
        ),
      ],
    );
  }
}
