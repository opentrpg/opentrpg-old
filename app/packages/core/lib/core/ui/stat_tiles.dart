import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import 'breakdown.dart';
import '../theme/styled_card.dart';
import '../theme/typography.dart';
import 'stat_value.dart';

class StatTileGrid extends StatelessWidget {
  const StatTileGrid({super.key, required this.children});

  final List<Widget> children;

  static const minTileWidth = 120.0;

  static const maxTileWidth = 180.0;

  static const maxColumns = 6;

  static const tileHeight = 104.0;

  static const _spacing = 8.0;

  static int columnsFor(int count, double width) {
    if (count <= 0) return 1;
    final columns = math.min(count, math.max(3, math.min(_fit(width), maxColumns)));
    final rows = (count / columns).ceil();
    final balanced = (count / rows).ceil();
    if (!strandsShortRow(count, balanced)) return balanced;
    for (var c = balanced - 1; c >= 2; c--) {
      if (!strandsShortRow(count, c)) return c;
    }
    return balanced;
  }

  static bool strandsShortRow(int count, int columns) {
    final rest = count % columns;
    return count > columns && rest > 0 && rest <= 2;
  }

  static int _fit(double width) => ((width + _spacing) / (minTileWidth + _spacing)).floor();

  @override
  Widget build(BuildContext context) {
    final height = math.max(tileHeight, MediaQuery.textScalerOf(context).scale(tileHeight * 0.85));
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: _StatTileGridDelegate(count: children.length, height: height),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

class _StatTileGridDelegate extends SliverGridDelegate {
  const _StatTileGridDelegate({required this.count, required this.height});

  final int count;
  final double height;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    const spacing = StatTileGrid._spacing;
    final width = constraints.crossAxisExtent;
    final columns = StatTileGrid.columnsFor(count, width);
    final slots = math.max(columns, math.min(StatTileGrid._fit(width), StatTileGrid.maxColumns));
    final stretched = math.max(0.0, (width - spacing * (slots - 1)) / slots);
    final tileWidth = math.min(StatTileGrid.maxTileWidth, stretched);
    return SliverGridRegularTileLayout(
      crossAxisCount: columns,
      mainAxisStride: height + spacing,
      crossAxisStride: tileWidth + spacing,
      childMainAxisExtent: height,
      childCrossAxisExtent: tileWidth,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(_StatTileGridDelegate oldDelegate) =>
      oldDelegate.count != count || oldDelegate.height != height;
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.statKey,
    required this.label,
    required this.value,
    this.breakdown,
    this.breakdownKey,
    this.totalText,
    this.mark,
    this.onTap,
    this.corner,
    this.tapKey,
  });

  final String statKey;
  final String label;
  final String value;
  final ValueBreakdown? breakdown;

  final String? breakdownKey;

  final String? totalText;

  final Widget? mark;

  final VoidCallback? onTap;

  final Widget? corner;

  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle =
        theme.textTheme.titleLarge?.merge(AppTypography.numeric) ?? AppTypography.numeric;
    Widget tile = StyledCard(
      key: Key('tile-$statKey'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatValue(
                  statKey: breakdownKey ?? statKey,
                  title: label,
                  text: value,
                  totalText: totalText,
                  breakdown: breakdown,
                  style: valueStyle,
                ),
                ?mark,
              ],
            ),
          ),
        ],
      ),
    );
    final cornerWidget = corner;
    if (cornerWidget != null) {
      tile = Stack(
        fit: StackFit.passthrough,
        children: [
          tile,
          Positioned(top: 0, right: 0, child: cornerWidget),
        ],
      );
    }
    return tapKey == null ? tile : KeyedSubtree(key: tapKey, child: tile);
  }
}
