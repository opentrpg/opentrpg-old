import 'package:material_ui/material_ui.dart';

import '../../../core/motion/glitter_burst.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../domain/dice_expression.dart';

class DiceResultView extends StatelessWidget {
  const DiceResultView({
    super.key,
    required this.result,
    required this.system,
    this.label,
    this.rollContext,
  });

  final DiceResult result;
  final GameSystemUi system;
  final String? label;
  final RollContext? rollContext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = context.tokens;
    final roll = RollContext(
      kind: rollContext?.kind ?? plainRollKind,
      system: rollContext?.system ?? const {},
    );
    final tone = system.rollOutcome(result, roll)?.tone;
    final color = switch (tone) {
      RollTone.success => tokens.mossText,
      RollTone.failure => scheme.error,
      null => scheme.onSurface,
    };
    final highBackground = Color.alphaBlend(tokens.moss.withValues(alpha: 0.3), tokens.stone);
    Widget badge(RollBadge badge) => switch (badge.tone) {
      null => Text(
        badge.label,
        key: Key(badge.key),
        style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
      ),
      final tone => Chip(
        key: Key(badge.key),
        avatar: Icon(badge.icon, size: 18),
        label: Text(badge.label),
        backgroundColor: tone == RollTone.success ? highBackground : scheme.errorContainer,
      ),
    };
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
            system.rollOutcome(result, const RollContext())?.tone == RollTone.success,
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
        for (final b in system.rollBadges(result, roll)) badge(b),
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

Widget _maybeGlitter(bool glitter, Widget child) => glitter
    ? ClipRect(
        key: const Key('dice-success-clip'),
        child: GlitterBurst(
          key: const Key('dice-success-glitter'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 6),
            child: child,
          ),
        ),
      )
    : child;
