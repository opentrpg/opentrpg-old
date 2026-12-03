import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show diceDockHeight, fabClearance;

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/item_fakes.dart';

const _size = Size(400, 860);

final _fab = find.byKey(const Key('dice-fab'));

Rect _globalRect(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

Rect _visibleRect(Element element) {
  var rect = _globalRect(element.renderObject! as RenderBox);
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget is Scrollable) {
      rect = rect.intersect(_globalRect(ancestor.renderObject! as RenderBox));
    }
    return true;
  });
  return rect;
}

List<String> _controlsUnderFab(WidgetTester tester) {
  final fab = tester.getRect(_fab);
  final fabElements = _fab.evaluate().toSet();
  final found = <String>[];
  for (final element
      in find
          .byWidgetPredicate((w) => w is InkResponse && (w.onTap != null || w.onLongPress != null))
          .evaluate()) {
    var inFab = false;
    element.visitAncestorElements((a) {
      inFab = fabElements.contains(a);
      return !inFab;
    });
    if (inFab || fabElements.contains(element)) continue;
    final rect = _visibleRect(element);
    if (rect.width <= 0 || rect.height <= 0) continue;
    if (rect.overlaps(fab)) {
      String? label;
      element.visitAncestorElements((a) {
        final key = a.widget.key;
        if (key is ValueKey<String>) label = key.value;
        return label == null;
      });
      found.add('${label ?? element.widget.runtimeType} $rect');
    }
  }
  return found;
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  final lists = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (var i = 0; i < 4; i++) {
    await tester.drag(lists.last, const Offset(0, -3000));
    await tester.pumpAndSettle();
  }
}

Future<void> _pumpSheet(WidgetTester tester, double scale) async {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final inventory = FakeInventoryRepository(
    items: {
      'ch1': [
        for (var i = 0; i < 14; i++)
          makeCharacterItem(
            id: 'it$i',
            equipped: i < 4,
            effective: makeEffective(name: 'Objeto de ejemplo $i'),
          ),
      ],
    },
    money: {'ch1': 8735},
  );
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    size: _size,
    fakes: AppFakes(
      characters: FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
      ),
      inventory: inventory,
    ),
  );
  await tester.tap(find.byKey(const Key('tab-combat')));
  await tester.pumpAndSettle();
}

void main() {
  for (final scale in [1.0, 1.3]) {
    group('a $scale', () {
      testWidgets('in Combat, at rest and at the end, the die covers no control', (tester) async {
        await _pumpSheet(tester, scale);
        expect(find.byKey(const Key('combat-view')), findsOneWidget);
        expect(_controlsUnderFab(tester), isEmpty, reason: 'at rest');
        await _scrollToEnd(tester);
        expect(_controlsUnderFab(tester), isEmpty, reason: 'at the end');
        expect(tester.takeException(), isNull);
      });

      testWidgets('in Inventory, at rest and at the end, the die covers no control', (
        tester,
      ) async {
        await _pumpSheet(tester, scale);
        await openDetailTab(tester, 'tab-inventory');
        expect(find.byKey(const Key('inventory-money')), findsOneWidget);
        expect(_controlsUnderFab(tester), isEmpty, reason: 'at rest');
        await _scrollToEnd(tester);
        expect(_controlsUnderFab(tester), isEmpty, reason: 'at the end');
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('the die sits in its strip below the content, $diceDockHeight dp tall', (
    tester,
  ) async {
    await _pumpSheet(tester, 1.0);
    final dock = tester.getRect(find.byKey(const Key('dice-dock')));
    expect(dock.height, diceDockHeight);
    expect(dock.bottom, _size.height);
    final fab = tester.getRect(_fab);
    expect(fab.top, greaterThanOrEqualTo(dock.top));
    expect(fab.right, _size.width - 16);
    final list = find.descendant(
      of: find.byKey(const Key('combat-view')),
      matching: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    expect(tester.getRect(list.last).bottom, lessThanOrEqualTo(dock.top));
  });

  testWidgets('in landscape the die floats over the list, which leaves room for it', (
    tester,
  ) async {
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      size: const Size(860, 400),
      fakes: AppFakes(
        characters: FakeCharactersRepository(
          characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('tab-combat')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dice-dock')), findsNothing);
    expect(_fab, findsOneWidget);
    final list = tester.widget<CustomScrollView>(find.byKey(const Key('combat-section-actions')));
    final padding = list.slivers.whereType<SliverPadding>().single.padding;
    expect(padding.resolve(TextDirection.ltr).bottom, greaterThanOrEqualTo(fabClearance));
  });
}
