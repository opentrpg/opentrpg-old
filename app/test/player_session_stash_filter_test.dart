import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/party_fakes.dart';
import 'player_session_fixtures.dart';

final _loot = [
  makeStashItem(id: 'a', name: 'Espada corta'),
  makeStashItem(id: 'b', name: 'Daga'),
  makeStashItem(id: 'c', name: 'Poción de curación', category: 'Consumable'),
  makeStashItem(id: 'd', name: 'Aceite', category: 'Consumable'),
  makeStashItem(id: 'e', name: 'Gema', category: 'Other', notes: 'Rubí tallado'),
  makeStashItem(id: 'f', name: 'Cuerda', category: 'Other'),
];

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the party loot is searched and filtered by category', (tester) async {
    await pumpPlayerSession(tester, stash: FakeStashRepository(items: _loot));
    await openDetailView(tester);
    await _scrollTo(tester, find.byKey(const Key('stash-search')));

    expect(find.text('All 6'), findsOneWidget);
    expect(find.byKey(const Key('stash-filter-category-Consumable')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('stash-search')), 'RUBI');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stash-item-e')), findsOneWidget);
    expect(find.byKey(const Key('stash-item-a')), findsNothing);
    expect(find.text('All 1'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('stash-search')), '');
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byKey(const Key('stash-filter-category-Consumable')));
    expect(find.byKey(const Key('stash-item-c')), findsOneWidget);
    expect(find.byKey(const Key('stash-item-d')), findsOneWidget);
    expect(find.byKey(const Key('stash-item-a')), findsNothing);
  });

  testWidgets('a short loot list has no search field', (tester) async {
    await pumpPlayerSession(tester, stash: FakeStashRepository(items: _loot.take(2).toList()));
    await openDetailView(tester);
    expect(find.byKey(const Key('stash-item-a')), findsOneWidget);
    expect(find.byKey(const Key('stash-search')), findsNothing);
  });
}
