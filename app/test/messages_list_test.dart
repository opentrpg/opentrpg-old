import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/session/ui/player/messages_list.dart';

import 'helpers/party_fakes_messages.dart';

final _messages = [
  for (var i = 0; i < 4; i++)
    makeMessage(
      id: 't$i',
      body: i == 0 ? 'Oyes una canción lejana.' : 'Nota $i para Thorin',
      read: i != 3,
      sentAt: DateTime.utc(2026, 10, 1 + i),
    ),
  for (var i = 0; i < 3; i++)
    makeMessage(
      id: 'm$i',
      characterId: 'ch2',
      characterName: 'Mirela',
      body: 'Nota $i para Mirela',
      read: i != 0,
      sentAt: DateTime.utc(2026, 10, 10 + i),
    ),
];

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: MessagesList(
            messages: _messages,
            subtitleOf: (m) => m.characterName,
            onOpen: (_) {},
          ),
        ),
      ),
    ),
  );
}

List<String> _order(WidgetTester tester) => [
  for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
    (tile.key! as ValueKey<String>).value.substring('message-'.length),
];

void main() {
  testWidgets('unread messages come first, newest first, then the read ones', (tester) async {
    await _pump(tester);
    expect(_order(tester), ['m0', 't3', 'm2', 'm1', 't2', 't1', 't0']);
    expect(find.text('Unread · 2'), findsOneWidget);
    expect(find.byKey(const Key('messages-read-header')), findsOneWidget);
  });

  testWidgets('chips count per character and unread, and the search folds accents', (tester) async {
    await _pump(tester);
    expect(find.text('All 7'), findsOneWidget);
    expect(find.text('Unread 2'), findsOneWidget);
    expect(find.text('Mirela 3'), findsOneWidget);
    expect(find.text('Thorin 4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('messages-filter-character-ch2')));
    await tester.pump();
    expect(_order(tester), ['m0', 'm2', 'm1']);

    await tester.tap(find.byKey(const Key('messages-filter-all')));
    await tester.enterText(find.byKey(const Key('messages-search')), 'CANCION');
    await tester.pump();
    expect(_order(tester), ['t0']);
    expect(find.text('Mirela 0'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('messages-search')), 'nada');
    await tester.pump();
    expect(find.byKey(const Key('messages-no-match')), findsOneWidget);
  });
}
