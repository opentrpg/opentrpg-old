import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'motion_settings.dart';
import 'rising_runes_painter.dart';

export 'rising_runes_painter.dart';

class LevelUpCelebration extends StatefulWidget {
  const LevelUpCelebration({
    super.key,
    required this.level,
    required this.onDismiss,
    this.enabled = true,
    this.title,
  });

  static const duration = Duration(milliseconds: 1800);

  final int level;
  final VoidCallback onDismiss;
  final bool enabled;
  final String? title;

  @override
  State<LevelUpCelebration> createState() => _LevelUpCelebrationState();
}

class _LevelUpCelebrationState extends State<LevelUpCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: LevelUpCelebration.duration,
  );
  bool _started = false;

  static final _numberScale = CurveTween(curve: const Interval(0.1, 0.7, curve: Curves.elasticOut));
  static final _numberFade = CurveTween(curve: const Interval(0.1, 0.3, curve: Curves.easeOut));
  static final _footerFade = CurveTween(curve: const Interval(0.55, 0.9, curve: Curves.easeOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.enabled || MotionScope.reducedOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Material(
      key: const Key('level-up-celebration'),
      color: const Color(0xFF000000).withValues(alpha: 0.8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onDismiss,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: RisingRunesPainter(progress: _controller, color: tokens.oldGold),
              ),
            ),
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: _numberFade.transform(t),
                        child: Text(
                          widget.title ?? context.l10n.levelUpTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(color: tokens.bone),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Transform.scale(
                        scale: math.max(0, _numberScale.transform(t)),
                        child: Text(
                          '${widget.level}',
                          key: const Key('level-up-number'),
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 96,
                            fontWeight: FontWeight.w700,
                            color: tokens.oldGold,
                            fontFeatures: AppTypography.numeric.fontFeatures,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Opacity(
                        opacity: _footerFade.transform(t),
                        child: FilledButton(
                          key: const Key('level-up-dismiss'),
                          onPressed: widget.onDismiss,
                          child: Text(context.l10n.levelUpContinue),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showLevelUpCelebration(BuildContext context, {required int level, String? title}) {
  final reduced = MotionScope.reducedOf(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x00000000),
    transitionDuration: reduced ? Duration.zero : const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, _, _) => LevelUpCelebration(
      level: level,
      title: title,
      onDismiss: () => Navigator.of(dialogContext).pop(),
    ),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
