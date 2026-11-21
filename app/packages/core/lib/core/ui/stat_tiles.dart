import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'breakdown.dart';
import '../theme/components.dart';
import '../theme/typography.dart';
import 'stat_value.dart';

/// Grid of equal tiles with a fixed height ([tileHeight]) and at most
/// [maxTileWidth] wide, so they stay small on a wide desktop panel.
///
/// It uses at least 3 columns (the phone) and, when there is room for more,
/// balances the rows: six tiles go in one row of 6 or two rows of 3, never
/// 5 + 1; nine in 5 + 4 or 3 × 3, never 6 + 3. A last row of 1 or 2 tiles
/// under fuller ones is avoided even with fewer columns (10 on the phone go
/// in 2 columns). It never scrolls on its own; every child gets the same box.
class StatTileGrid extends StatelessWidget {
  const StatTileGrid({super.key, required this.children});

  final List<Widget> children;

  /// Narrowest tile that still counts as room for another column.
  static const minTileWidth = 120.0;

  /// Widest a tile gets; the grid leaves the rest of the row empty.
  static const maxTileWidth = 180.0;

  /// Most tiles in a row: a full row of the sheet (the six abilities).
  static const maxColumns = 6;

  /// Tile height at a text scale of 1.0; it grows with larger text.
  static const tileHeight = 104.0;

  static const _spacing = 8.0;

  /// Columns for [count] tiles in [width]: at least 3 (or [count] when it
  /// is smaller), as many as fit at [minTileWidth] up to [maxColumns], spread
  /// over even rows. When even rows still leave a last row of 1 or 2 tiles,
  /// the most columns (down to 2) that leave none.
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

  /// Whether [count] tiles in [columns] leave a last row of 1 or 2 tiles
  /// under fuller ones.
  static bool strandsShortRow(int count, int columns) {
    final rest = count % columns;
    return count > columns && rest > 0 && rest <= 2;
  }

  /// Columns of [minTileWidth] that fit in [width].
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
    // Every grid of the same width gets the same tile, as wide as a full
    // row allows: five tiles under six line up with the first five. Only
    // fewer columns than the phone's 3 (to avoid a short row) widen it.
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

/// A stat tile for a [StatTileGrid]: the label on top and the value below,
/// which opens its [breakdown] on tap when there is one.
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

  /// The tile is keyed `tile-<statKey>`.
  final String statKey;
  final String label;
  final String value;
  final ValueBreakdown? breakdown;

  /// Key of the [StatValue] (`stat-<breakdownKey>`); [statKey] when null.
  final String? breakdownKey;

  /// Total line of the breakdown sheet when it differs from [value].
  final String? totalText;

  /// Shown right of the value, usually an `OverrideMark`.
  final Widget? mark;

  /// Tap on the tile outside the value's breakdown.
  final VoidCallback? onTap;

  /// Small widget at the top right corner; it never changes the tile's size.
  final Widget? corner;

  /// Key of a subtree wrapping the whole tile, for callers that tap it.
  final Key? tapKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle =
        theme.textTheme.titleLarge?.merge(AppTypography.numeric) ?? AppTypography.numeric;
    Widget tile = StoneCard(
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
        // Passes the grid's tight box through: the corner never resizes the tile.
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
