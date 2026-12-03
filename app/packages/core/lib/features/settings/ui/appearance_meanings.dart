import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../l10n/core_l10n.dart';

class AppearanceMeanings extends StatelessWidget {
  const AppearanceMeanings({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget meaning(String key, Color color, String label) => Row(
      key: Key('appearance-meaning-$key'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: text.bodyMedium),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              meaning('damage', tokens.blood, strings.appearanceMeaningDamage),
              meaning('healing', tokens.moss, strings.appearanceMeaningHealing),
              meaning('magic', tokens.arcane, strings.appearanceMeaningMagic),
              ReservedGold(
                reason: GoldReason.pending,
                child: meaning('pending', tokens.oldGold, strings.appearanceMeaningPending),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            strings.appearanceMeaningsHint,
            style: text.bodySmall?.copyWith(color: tokens.boneMuted),
          ),
        ],
      ),
    );
  }
}
