import 'package:flutter/material.dart';

/// Side of the touch area of a dot of a [StepRail]: the 48 dp minimum.
const stepRailCell = 48.0;

/// Width of the fade on an edge of a scrolling [StepRail] with steps beyond it.
const stepRailFade = 32.0;

/// The row of step dots of the creation and level-up wizards. Every dot sits
/// in a cell of at least 48 × 48 dp that is all touch area: when the steps
/// fit, the cells share the width (`Expanded`); when they do not (eleven steps
/// on a 400 dp phone), the row scrolls sideways with 48 dp cells and keeps the
/// current step in view.
class StepRail extends StatefulWidget {
  const StepRail({
    super.key,
    required this.count,
    required this.current,
    required this.dot,
    this.cellKey,
    this.onTap,
    this.enabled,
    this.connector,
    this.padding = const EdgeInsets.fromLTRB(12, 4, 12, 0),
  });

  final int count;
  final int current;

  /// The dot of step [i] (a 32 dp circle).
  final Widget Function(BuildContext context, int i) dot;

  /// Key of the cell of step [i], the widget tests measure and tap.
  final Key Function(int i)? cellKey;

  /// What tapping a step does.
  final ValueChanged<int>? onTap;

  /// Whether step [i] can be tapped (all of them by default).
  final bool Function(int i)? enabled;

  /// Colour of the line that joins step `i - 1` to step [i], or null for no
  /// line.
  final Color? Function(int i)? connector;

  final EdgeInsets padding;

  @override
  State<StepRail> createState() => _StepRailState();
}

class _StepRailState extends State<StepRail> {
  final _scroll = ScrollController();
  double _cell = stepRailCell;
  double _viewport = 0;

  @override
  void didUpdateWidget(StepRail old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current) _reveal(animate: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls so that the current step sits in the middle of the rail.
  void _reveal({bool animate = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      final target = (widget.current * _cell + _cell / 2 - _viewport / 2).clamp(
        0.0,
        position.maxScrollExtent,
      );
      if (animate) {
        _scroll.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  Widget _cellOf(BuildContext context, int i) {
    final onTap = widget.onTap;
    final tappable = onTap != null && (widget.enabled?.call(i) ?? true);
    final before = i > 0 ? widget.connector?.call(i) : null;
    final after = i < widget.count - 1 ? widget.connector?.call(i + 1) : null;
    return SizedBox(
      key: widget.cellKey?.call(i),
      height: stepRailCell,
      child: InkWell(
        onTap: tappable ? () => onTap(i) : null,
        customBorder: const StadiumBorder(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The joining line, in two halves so each cell draws its own.
            Row(
              children: [
                Expanded(child: Container(height: 2, color: before ?? Colors.transparent)),
                const SizedBox(width: 32),
                Expanded(child: Container(height: 2, color: after ?? Colors.transparent)),
              ],
            ),
            widget.dot(context, i),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final fits = widget.count * stepRailCell <= width;
          if (fits) {
            return Row(
              children: [
                for (var i = 0; i < widget.count; i++) Expanded(child: _cellOf(context, i)),
              ],
            );
          }
          final changed = _viewport != width;
          _cell = stepRailCell;
          _viewport = width;
          if (changed) _reveal();
          final page = Theme.of(context).scaffoldBackgroundColor;
          // Steps hidden on either side: a fade at that edge says the rail
          // scrolls (the same cue as the compendium's level table).
          Widget fade({required bool start}) => IgnorePointer(
            child: Container(
              key: Key(start ? 'step-rail-fade-start' : 'step-rail-fade-end'),
              width: stepRailFade,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: start ? Alignment.centerRight : Alignment.centerLeft,
                  end: start ? Alignment.centerLeft : Alignment.centerRight,
                  colors: [page.withValues(alpha: 0), page],
                ),
              ),
            ),
          );
          return Stack(
            children: [
              SingleChildScrollView(
                key: const Key('step-rail-scroll'),
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < widget.count; i++)
                      SizedBox(width: stepRailCell, child: _cellOf(context, i)),
                  ],
                ),
              ),
              Positioned.fill(
                child: ListenableBuilder(
                  listenable: _scroll,
                  builder: (context, _) {
                    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) {
                      // Before the first layout: everything past the width is hidden.
                      return Align(alignment: Alignment.centerRight, child: fade(start: false));
                    }
                    final position = _scroll.position;
                    return Stack(
                      children: [
                        if (position.pixels > position.minScrollExtent + 1)
                          Align(alignment: Alignment.centerLeft, child: fade(start: true)),
                        if (position.pixels < position.maxScrollExtent - 1)
                          Align(alignment: Alignment.centerRight, child: fade(start: false)),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
