import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/infinite_scroll_list.dart';

class _Pager extends StatefulWidget {
  const _Pager({required this.pageSize, required this.total, this.failNext = false});

  final int pageSize;
  final int total;
  final bool failNext;

  @override
  State<_Pager> createState() => _PagerState();
}

class _PagerState extends State<_Pager> {
  late int _count = widget.pageSize;
  late bool _failNext = widget.failNext;
  int loads = 0;

  Future<void> _loadMore() async {
    loads++;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (_failNext) {
      _failNext = false;
      throw StateError('sin red');
    }
    setState(() => _count = (_count + widget.pageSize).clamp(0, widget.total));
  }

  @override
  Widget build(BuildContext context) => InfiniteScrollList(
    listKey: const Key('list'),
    itemCount: _count,
    hasMore: _count < widget.total,
    onLoadMore: _loadMore,
    describeError: (error) => 'Error al cargar',
    itemBuilder: (context, i) => SizedBox(height: 50, child: Text('Fila $i', key: Key('row-$i'))),
  );
}

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('asks for the next page when nearing the end', (tester) async {
    await tester.pumpWidget(_host(const _Pager(pageSize: 30, total: 60)));
    await tester.pumpAndSettle();
    final state = tester.state<_PagerState>(find.byType(_Pager));
    expect(state.loads, 0);
    expect(find.byKey(const Key('infinite-scroll-loading')), findsNothing);

    await tester.drag(find.byKey(const Key('list')), const Offset(0, -900));
    await tester.pump();
    expect(state.loads, 1);

    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('row-59')), 300);
    expect(find.byKey(const Key('row-59')), findsOneWidget);
    expect(state.loads, 1);
  });

  testWidgets('keeps loading if the first page does not fill the screen', (tester) async {
    await tester.pumpWidget(_host(const _Pager(pageSize: 3, total: 9)));
    await tester.pumpAndSettle();

    final state = tester.state<_PagerState>(find.byType(_Pager));
    expect(state.loads, 2);
    expect(find.byKey(const Key('row-8')), findsOneWidget);
  });

  testWidgets('a failure shows the error and "Retry" without retrying by itself', (tester) async {
    await tester.pumpWidget(_host(const _Pager(pageSize: 3, total: 6, failNext: true)));
    await tester.pumpAndSettle();

    final state = tester.state<_PagerState>(find.byType(_Pager));
    expect(state.loads, 1);
    expect(find.text('Error al cargar'), findsOneWidget);
    expect(find.byKey(const Key('infinite-scroll-retry')), findsOneWidget);

    await tester.tap(find.byKey(const Key('infinite-scroll-retry')));
    await tester.pumpAndSettle();
    expect(state.loads, 2);
    expect(find.byKey(const Key('row-5')), findsOneWidget);
    expect(find.byKey(const Key('infinite-scroll-retry')), findsNothing);
  });
}
