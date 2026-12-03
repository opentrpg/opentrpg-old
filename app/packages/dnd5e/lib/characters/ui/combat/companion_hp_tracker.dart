import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/companion_models.dart';
import '../../models.dart';
import 'combat_support.dart';

class CompanionHpTracker extends StatelessWidget {
  const CompanionHpTracker({
    super.key,
    required this.companion,
    required this.amount,
    required this.canEdit,
    required this.onTrack,
  });

  final CharacterCompanion companion;
  final TextEditingController amount;
  final bool canEdit;
  final void Function(int sign) onTrack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final tokens = context.tokens;
    final p = companion;
    final max = p.hitPointsMax;
    final fraction = max <= 0 ? 0.0 : (p.hitPointsCurrent / max).clamp(0.0, 1.0);
    final barColor = fraction > .5
        ? tokens.moss
        : fraction > .25
        ? tokens.ember
        : tokens.blood;
    final bigNumber = numericStyle(theme.textTheme.headlineMedium);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${p.hitPointsCurrent} / ', key: const Key('companion-hp'), style: bigNumber),
            StatValue(
              statKey: 'companion.hitPointsMax',
              text: '$max',
              title: l.companionMaxHp(p.name),
              breakdown: p.breakdowns['hitPointsMax'],
              style: bigNumber,
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          key: const Key('companion-hp-bar'),
          value: fraction,
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
          color: barColor,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            IconButton.filledTonal(
              key: const Key('companion-hp-minus'),
              tooltip: l.companionDamage,
              onPressed: canEdit ? () => onTrack(-1) : null,
              iconSize: 26,
              icon: const AppIcon(AppIcons.splash, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                key: const Key('companion-hp-amount'),
                controller: amount,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.companionAmount,
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton.filledTonal(
              key: const Key('companion-hp-plus'),
              tooltip: l.companionHeal,
              onPressed: canEdit ? () => onTrack(1) : null,
              iconSize: 26,
              icon: const AppIcon(AppIcons.drop, size: 26),
            ),
          ],
        ),
      ],
    );
  }
}
