import 'package:flutter/material.dart';

import '../../../core/motion/glitter_burst.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/dice_expression.dart';

class DiceResultView extends StatelessWidget {
  const DiceResultView({
    super.key,
    required this.result,
    this.label,
    this.kind = RollKind.check,
    this.criticalRange = 20,
  });

  final DiceResult result;
  final String? label;
  final RollKind kind;
  final int criticalRange;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = context.tokens;
    final natural = result.d20Value;
    final high =
        kind.hasNaturalEffects &&
        (kind == RollKind.attack ? result.isCriticalFrom(criticalRange) : result.isCritical);
    final low = kind.hasNaturalEffects && result.isFumble;
    final color = high
        ? tokens.mossText
        : low
        ? scheme.error
        : scheme.onSurface;
    final highBackground = Color.alphaBlend(tokens.moss.withValues(alpha: 0.3), tokens.stone);
    return Column(
      key: const Key('dice-result'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (label != null)
          Text(label!, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
        Text(result.expression.toString(), style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        KeyedSubtree(
          key: ObjectKey(result),
          child: _maybeGlitter(
            natural == 20,
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 450),
              builder: (context, t, _) {
                final shown = t >= 1
                    ? result.total
                    : (result.total * 7 + (t * 24).floor() * 13) % 20 + 1;
                return Text(
                  '$shown',
                  key: const Key('dice-result-total'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ),
        if (natural != null)
          Text(
            l.diceNatural(natural),
            key: const Key('dice-natural'),
            style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
          ),
        if (high && kind == RollKind.attack)
          Chip(
            key: const Key('dice-critical'),
            avatar: const Icon(Icons.auto_awesome, size: 18),
            label: Text(l.diceCritical),
            backgroundColor: highBackground,
          ),
        if (low && kind == RollKind.attack)
          Chip(
            key: const Key('dice-fumble'),
            avatar: const Icon(Icons.warning_amber, size: 18),
            label: Text(l.diceFumble),
            backgroundColor: scheme.errorContainer,
          ),
        if (high && kind == RollKind.deathSave)
          Chip(
            key: const Key('dice-death-save-revive'),
            avatar: const Icon(Icons.favorite, size: 18),
            label: Text(l.diceDeathSaveRevive),
            backgroundColor: highBackground,
          ),
        if (low && kind == RollKind.deathSave)
          Chip(
            key: const Key('dice-death-save-double-failure'),
            avatar: const Icon(Icons.warning_amber, size: 18),
            label: Text(l.diceDeathSaveDoubleFailure),
            backgroundColor: scheme.errorContainer,
          ),
        const SizedBox(height: 8),
        Text(
          result.breakdown,
          key: const Key('dice-breakdown'),
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

Widget _maybeGlitter(bool natural20, Widget child) => natural20
    ? ClipRect(
        key: const Key('dice-natural-20-clip'),
        child: GlitterBurst(
          key: const Key('dice-natural-20-glitter'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 6),
            child: child,
          ),
        ),
      )
    : child;
