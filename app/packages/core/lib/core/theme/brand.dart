import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'tokens.dart';
import 'typography.dart';

/// The OpenTRPG mark: a resin d20 with a gold "T" engraved on its top face.
/// Drawn in `assets/brand/opentrpg-mark.svg` (the same artwork as the Android
/// launcher icon).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  static const assetPath = 'assets/brand/opentrpg-mark.svg';

  /// Height of the mark; the width follows the d20's proportions.
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    assetPath,
    height: size,
    excludeFromSemantics: true,
    placeholderBuilder: (_) => SizedBox.square(dimension: size),
  );
}

/// Mark and wordmark: "Open" in the reading face and "TRPG" in the display
/// face, with "rol de mesa" set above "TRPG" as a ruby annotation, the way
/// Japanese typography glosses a term (TRPG is the Japanese name of tabletop
/// role-playing games).
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.size = 28, this.showMark = true});

  /// Cap size of the wordmark; the mark and the annotation scale with it.
  final double size;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ruby = AppTypography.sans(
      weight: FontWeight.w600,
      fontSize: size * 0.28,
      color: tokens.oldGoldText,
    ).copyWith(letterSpacing: size * 0.06, height: 1);
    return Semantics(
      label: 'OpenTRPG, rol de mesa',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (showMark) ...[BrandMark(size: size * 1.55), SizedBox(width: size * 0.35)],
          Text(
            'Open',
            style: AppTypography.sans(
              weight: FontWeight.w700,
              fontSize: size,
              color: tokens.bone,
            ).copyWith(height: 1, letterSpacing: -size * 0.01),
          ),
          SizedBox(width: size * 0.1),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('ROL DE MESA', style: ruby, maxLines: 1),
              SizedBox(height: size * 0.1),
              Text(
                'TRPG',
                style: TextStyle(
                  fontFamily: 'Cinzel',
                  fontWeight: FontWeight.w700,
                  fontVariations: const [FontVariation.weight(700)],
                  fontSize: size,
                  height: 1,
                  color: tokens.emberText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
