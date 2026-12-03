import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/core_l10n.dart';
import 'reserved_gold.dart';
import 'tokens.dart';
import 'typography.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  static const assetPath = 'assets/brand/opentrpg-mark.svg';

  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    assetPath,
    height: size,
    excludeFromSemantics: true,
    placeholderBuilder: (_) => SizedBox.square(dimension: size),
  );
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.size = 28, this.showMark = true});

  final double size;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final rubySize = size * 0.34;
    final ruby = AppTypography.sans(
      weight: FontWeight.w600,
      fontSize: rubySize,
      color: tokens.oldGoldText,
    ).copyWith(letterSpacing: 0, height: 1);
    final rubyHeight = MediaQuery.textScalerOf(context).scale(rubySize);
    return Semantics(
      label: context.l10n.brandSemantics,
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
          Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: rubyHeight + size * 0.1),
                  Text(
                    'TRPG',
                    key: const Key('brand-trpg'),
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
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: rubyHeight,
                child: ReservedGold(
                  reason: GoldReason.brand,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.brandRuby,
                      key: const Key('brand-ruby'),
                      style: ruby,
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
