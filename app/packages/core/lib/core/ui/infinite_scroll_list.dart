import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../network/api_error.dart';
import './app_message.dart';

const double infiniteScrollPrefetchExtent = 300;

class InfiniteScrollList extends StatefulWidget {
  const InfiniteScrollList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.hasMore,
    required this.onLoadMore,
    this.listKey,
    this.padding,
    this.physics,
    this.controller,
    this.prefetchExtent = infiniteScrollPrefetchExtent,
    this.describeError = describeApiError,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool hasMore;
  final Future<void> Function() onLoadMore;

  final Key? listKey;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;

  final ScrollController? controller;
  final double prefetchExtent;
  final String Function(Object error) describeError;

  @override
  State<InfiniteScrollList> createState() => _InfiniteScrollListState();
}

class _InfiniteScrollListState extends State<InfiniteScrollList> {
  ScrollController? _ownController;
  bool _loading = false;
  bool _failed = false;

  int? _viewportLoadAt;

  ScrollController get _controller => widget.controller ?? (_ownController ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(InfiniteScrollList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_onScroll);
      _controller.addListener(_onScroll);
    }
    if (oldWidget.itemCount != widget.itemCount) _failed = false;
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _ownController?.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    if (_controller.position.extentAfter < widget.prefetchExtent) _maybeLoad();
  }

  void _maybeLoad() {
    if (_loading || _failed || !widget.hasMore) return;
    _load();
  }

  Future<void> _load() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      await widget.onLoadMore();
    } catch (error) {
      if (!mounted) return;
      _failed = true;
      if (messenger != null) showAppMessageWith(messenger, widget.describeError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _checkViewport() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final position = _controller.position;
      if (!position.hasContentDimensions) return;
      if (position.extentAfter >= widget.prefetchExtent) return;
      if (_viewportLoadAt == widget.itemCount) return;
      _viewportLoadAt = widget.itemCount;
      _maybeLoad();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hasMore) _checkViewport();
    final footer = widget.hasMore || _loading;
    return ListView.builder(
      key: widget.listKey,
      controller: _controller,
      padding: widget.padding,
      physics: widget.physics,
      itemCount: widget.itemCount + (footer ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < widget.itemCount) return widget.itemBuilder(context, index);
        return Padding(
          key: const Key('infinite-scroll-footer'),
          padding: const EdgeInsets.all(16),
          child: Center(
            child: _loading
                ? const SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(
                      key: Key('infinite-scroll-loading'),
                      strokeWidth: 3,
                    ),
                  )
                : _failed
                ? TextButton.icon(
                    key: const Key('infinite-scroll-retry'),
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.infiniteScrollRetry),
                  )
                : const SizedBox(height: 28),
          ),
        );
      },
    );
  }
}
