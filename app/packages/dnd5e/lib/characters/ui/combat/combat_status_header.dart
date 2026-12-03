import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../models.dart';
import '../entity/entity_header_hp.dart';
import 'dead_notice.dart';
import 'death_save_banner.dart';
import 'hp_strip.dart';
import 'states_summary.dart';

class CombatStatusHeader extends StatelessWidget {
  const CombatStatusHeader({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
    this.onShowStates,
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;
  final VoidCallback? onShowStates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = character;
    return DecoratedBox(
      key: const Key('combat-status'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: context.tokens.rune)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HpStrip(character: c, canEdit: canEdit),
            if (c.occupancy case final occupancy?) EntityHeaderHp(occupancy: occupancy),
            StatesSummary(character: c, canEdit: canEdit, onTap: onShowStates),
            DeathSaveBanner(character: c),
            CombatDeadNotice(character: c, isDm: isDm),
          ],
        ),
      ),
    );
  }
}
