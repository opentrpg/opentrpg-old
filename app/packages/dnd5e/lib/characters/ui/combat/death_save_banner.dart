import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

class DeathSaveBanner extends StatelessWidget {
  const DeathSaveBanner({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final toDie = c.sheet.deathSaveFailuresToDie;
    if (c.hitPointsCurrent != 0 || c.deathSaveSuccesses >= 3 || c.deathSaveFailures >= toDie) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final l = context.l5e;
    return StyledCard(
      key: const Key('death-save-banner'),
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      stripe: context.tokens.blood,
      child: Row(
        children: [
          const Icon(Icons.edit_note, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Wrap(
              spacing: 8,
              children: [
                Text(l.vitalsDeathNote, style: theme.textTheme.bodySmall),
                if (c.sheet.deathSaveFailuresSource case final String source)
                  Text(
                    l.vitalsDeathFailuresToDie(toDie, source),
                    key: const Key('death-failures-to-die'),
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
