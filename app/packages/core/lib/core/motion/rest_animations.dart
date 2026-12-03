import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';
import 'one_shot.dart';
import 'rest_painters.dart';

export 'rest_painters.dart';

class CampfireBurst extends OneShotMotion {
  const CampfireBurst({
    super.key,
    required this.child,
    super.trigger,
    super.enabled,
    super.playOnMount,
    super.onCompleted,
  });

  static const duration = Duration(milliseconds: 1200);

  final Widget child;

  @override
  State<CampfireBurst> createState() => _CampfireBurstState();
}

class _CampfireBurstState extends OneShotMotionState<CampfireBurst> {
  @override
  Duration get duration => CampfireBurst.duration;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return _Overlay(
      painter: CampfirePainter(
        progress: controller,
        flame: tokens.ember,
        core: Color.lerp(tokens.ember, const Color(0xFFFFFFFF), 0.6)!,
        logs: tokens.oldGold,
      ),
      child: widget.child,
    );
  }
}

class MoonPass extends OneShotMotion {
  const MoonPass({
    super.key,
    required this.child,
    super.trigger,
    super.enabled,
    super.playOnMount,
    super.onCompleted,
  });

  static const duration = Duration(milliseconds: 1500);

  final Widget child;

  @override
  State<MoonPass> createState() => _MoonPassState();
}

class _MoonPassState extends OneShotMotionState<MoonPass> {
  @override
  Duration get duration => MoonPass.duration;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return _Overlay(
      painter: MoonPassPainter(
        progress: controller,
        night: Color.lerp(tokens.obsidian, const Color(0xFF000000), 0.35)!,
        moon: Color.lerp(tokens.oldGold, const Color(0xFFFFFFFF), 0.75)!,
        stars: tokens.oldGold,
      ),
      child: widget.child,
    );
  }
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.painter, required this.child});

  final CustomPainter painter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned.fill(
        child: IgnorePointer(child: CustomPaint(painter: painter)),
      ),
    ],
  );
}
