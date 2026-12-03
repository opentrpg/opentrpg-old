import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

class FixedExtentHeader extends SliverPersistentHeaderDelegate {
  const FixedExtentHeader({
    required this.extent,
    required this.child,
    this.vsync,
    this.snapConfiguration,
  });

  final double extent;
  final Widget child;

  @override
  final TickerProvider? vsync;

  @override
  final FloatingHeaderSnapConfiguration? snapConfiguration;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;

  @override
  bool shouldRebuild(FixedExtentHeader oldDelegate) =>
      oldDelegate.extent != extent ||
      oldDelegate.child != child ||
      oldDelegate.vsync != vsync ||
      oldDelegate.snapConfiguration != snapConfiguration;
}

class MeasuredBox extends StatelessWidget {
  const MeasuredBox({super.key, required this.onSize, required this.child});

  final ValueChanged<Size> onSize;
  final Widget child;

  @override
  Widget build(BuildContext context) => OverflowBox(
    alignment: Alignment.topCenter,
    minHeight: 0,
    maxHeight: double.infinity,
    child: SizeReporter(onSize: onSize, child: child),
  );
}

class SizeReporter extends SingleChildRenderObjectWidget {
  const SizeReporter({super.key, required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderSizeReporter(onSize);

  @override
  void updateRenderObject(BuildContext context, RenderSizeReporter renderObject) {
    renderObject.onSize = onSize;
  }
}

class RenderSizeReporter extends RenderProxyBox {
  RenderSizeReporter(this.onSize);

  ValueChanged<Size> onSize;
  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    if (size != _reported) {
      _reported = size;
      onSize(size);
    }
  }
}
