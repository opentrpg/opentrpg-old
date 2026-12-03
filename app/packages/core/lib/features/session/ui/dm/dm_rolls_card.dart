import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../activity/roll_history.dart';

class DmRollsCard extends StatelessWidget {
  const DmRollsCard({super.key, required this.campaignId});

  final String campaignId;

  static const _latest = 5;

  void _openAll(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              context.l10n.sessionDmRollsHistory,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(child: RollHistoryList(campaignId: campaignId)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    return ParchmentCard(
      key: const Key('dm-rolls'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.rune, color: context.tokens.boneMuted),
              const SizedBox(width: 8),
              Expanded(child: Text(strings.sessionDmRolls, style: theme.textTheme.titleMedium)),
              TextButton(
                key: const Key('dm-rolls-all'),
                onPressed: () => _openAll(context),
                child: Text(strings.sessionDmRollsAll),
              ),
            ],
          ),
          RollHistoryList(campaignId: campaignId, limit: _latest, shrinkWrap: true),
        ],
      ),
    );
  }
}
