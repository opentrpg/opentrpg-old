import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/projector/table_projector.dart';
import '../../../core/theme/brand.dart';
import '../../../core/theme/tokens.dart';
import '../data/fog.dart';
import '../data/models.dart';
import 'map_canvas.dart';

/// The table (TV or projector): the [scene] the DM brought with "Llevar a la
/// mesa", framed as the DM framed it, with the fog opaque and only the pins
/// the players may see. Without a scene, or [paused], the waiting screen: the
/// mark on the night of the set, so nothing of the map shows in between.
class TableSceneView extends StatelessWidget {
  const TableSceneView({super.key, required this.scene, this.paused = false});

  final TableScene? scene;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scene = this.scene;
    return ColoredBox(
      color: tokens.obsidian,
      child: scene == null || paused
          ? Center(
              key: const Key('table-waiting'),
              child: Opacity(opacity: 0.6, child: BrandMark(size: 120)),
            )
          : LayoutBuilder(
              builder: (context, constraints) =>
                  _framed(constraints.biggest, scene, tokens),
            ),
    );
  }

  Widget _framed(Size screen, TableScene scene, AppTokens tokens) {
    final view = scene.view.width <= 0 || scene.view.height <= 0
        ? const Rect.fromLTWH(0, 0, 1, 1)
        : scene.view;
    // The whole map at the size that makes the framed part fill the screen.
    final width = math.min(
      screen.width / view.width,
      screen.height * scene.aspectRatio / view.height,
    );
    final height = width / scene.aspectRatio;
    final left = screen.width / 2 - view.center.dx * width;
    final top = screen.height / 2 - view.center.dy * height;
    final fog = scene.fog;
    return ClipRect(
      key: Key('table-scene-${scene.mapId}'),
      child: Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            width: width,
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.memory(
                    scene.image,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                if (fog != null)
                  Positioned.fill(
                    child: FogLayer(fog: MapFogImage(fog), opacity: 1),
                  ),
                for (final pin in scene.pins)
                  if (pin.title.trim().isNotEmpty)
                    Positioned(
                      left: (pin.x + (pin.labelOffsetX ?? 0)) * width,
                      top: (pin.y + (pin.labelOffsetY ?? 0)) * height,
                      child: FractionalTranslation(
                        translation: Offset(
                          -0.5,
                          pin.labelOffsetX != null || pin.labelOffsetY != null ? -0.5 : 0,
                        ),
                        child: PinLabel(text: pin.title),
                      ),
                    ),
                for (final pin in scene.pins)
                  Positioned(
                    left: pin.x * width - pinSize / 2,
                    top: pin.y * height - pinSize,
                    width: pinSize,
                    height: pinSize,
                    child: Icon(
                      PinIcon.fromApi(pin.icon).icon,
                      size: 36,
                      color: parsePinColor(pin.color) ?? tokens.ember,
                      shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
