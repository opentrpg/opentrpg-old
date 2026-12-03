import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../own_encounter.dart';

class OwnInitiativeCard extends ConsumerStatefulWidget {
  const OwnInitiativeCard({super.key, required this.campaignId, required this.characterId});

  final String campaignId;
  final String characterId;

  @override
  ConsumerState<OwnInitiativeCard> createState() => _OwnInitiativeCardState();
}

class _OwnInitiativeCardState extends ConsumerState<OwnInitiativeCard> {
  final _field = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  int? get _value {
    final value = int.tryParse(_field.text.trim().replaceAll('−', '-'));
    return value == null || value < -20 || value > 99 ? null : value;
  }

  Future<void> _send(OwnCombatant combatant) async {
    final value = _value;
    if (value == null || _sending) return;
    setState(() => _sending = true);
    final sent = await runTableAction(
      context,
      () => ref
          .read(ownEncounterProvider(widget.campaignId).notifier)
          .setInitiative(combatant.id, value),
      success: context.l5e.ownInitiativeSent,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) _field.clear();
  }

  @override
  Widget build(BuildContext context) {
    final own = ref.watch(ownEncounterProvider(widget.campaignId)).value;
    final combatant = own?.waitingFor(widget.characterId);
    if (combatant == null) return const SizedBox.shrink();
    final l = context.l5e;
    final theme = Theme.of(context);
    final bonus = combatant.initiativeBonus >= 0
        ? '+${combatant.initiativeBonus}'
        : '−${-combatant.initiativeBonus}';
    return StyledCard(
      key: const Key('own-initiative-card'),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ReservedGold(
            reason: GoldReason.pending,
            child: AppIcon(AppIcons.dice, size: 28, color: context.tokens.oldGold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.ownInitiativeTitle, style: theme.textTheme.titleMedium),
                Text(l.ownInitiativeHint(combatant.name, bonus), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: TextField(
              key: const Key('own-initiative-field'),
              controller: _field,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[-−0-9]')),
                LengthLimitingTextInputFormatter(3),
              ],
              style: AppTypography.numeric,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _send(combatant),
            ),
          ),
          const SizedBox(width: 8),
          OfflineAware(
            builder: (context, canWrite) => FilledButton(
              key: const Key('own-initiative-send'),
              onPressed: canWrite && _value != null && !_sending ? () => _send(combatant) : null,
              child: Text(l.ownInitiativeSend),
            ),
          ),
        ],
      ),
    );
  }
}
