import 'package:material_ui/material_ui.dart';

class HorizontalScrollHint extends StatefulWidget {
  const HorizontalScrollHint({super.key, required this.child});

  final Widget child;

  static const fadeWidth = 40.0;

  @override
  State<HorizontalScrollHint> createState() => _HorizontalScrollHintState();
}

class _HorizontalScrollHintState extends State<HorizontalScrollHint> {
  final _controller = ScrollController();
  bool _moreBefore = false;
  bool _moreAfter = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) _update(_controller.position);
    });
  }

  bool _update(ScrollMetrics metrics) {
    final before = metrics.pixels > metrics.minScrollExtent + 1;
    final after = metrics.pixels < metrics.maxScrollExtent - 1;
    if (before != _moreBefore || after != _moreAfter) {
      setState(() {
        _moreBefore = before;
        _moreAfter = after;
      });
    }
    return false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    Widget fade({required bool start}) => IgnorePointer(
      child: Container(
        key: Key(start ? 'scroll-hint-start' : 'scroll-hint-end'),
        width: HorizontalScrollHint.fadeWidth,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: start ? Alignment.centerRight : Alignment.centerLeft,
            end: start ? Alignment.centerLeft : Alignment.centerRight,
            colors: [page.withValues(alpha: 0), page],
          ),
        ),
      ),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => n.depth == 0 && _update(n.metrics),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => n.depth == 0 && _update(n.metrics),
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              child: widget.child,
            ),
            if (_moreBefore) Positioned(left: 0, top: 0, bottom: 0, child: fade(start: true)),
            if (_moreAfter) Positioned(right: 0, top: 0, bottom: 0, child: fade(start: false)),
          ],
        ),
      ),
    );
  }
}
