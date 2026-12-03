import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/rest_request_sheet.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/short_rest_dialog.dart';

import 'entity_fixtures.dart';

void main() {
  testWidgets('a short rest request can spend hit dice on the vehicle', (tester) async {
    RestRequestAnswer? answer;
    await pumpEntityWidget(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async => answer = await showModalBottomSheet<RestRequestAnswer>(
            context: context,
            isScrollControlled: true,
            builder: (_) => RestRequestSheet(character: entityCharacter()),
          ),
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
      entities: FakeEntityRepository(),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.text('Repair Coloso de ejemplo with hit dice'), findsOneWidget);
    await tester.tap(find.byKey(const Key('hit-dice-fighter-plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('entity-hit-dice-fighter-plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('entity-hit-dice-fighter-plus')));
    await tester.pump();
    final full = tester.widget<IconButton>(find.byKey(const Key('hit-dice-fighter-plus')));
    expect(full.onPressed, isNull);

    await tester.tap(find.byKey(const Key('rest-request-short-confirm')));
    await tester.pumpAndSettle();
    expect(answer?.hitDice, {'fighter': 1});
    expect(answer?.entityHitDice, {
      'entityId': 'e1',
      'dice': {'fighter': 2},
    });
  });

  testWidgets('the direct short rest can spend hit dice on the vehicle too', (tester) async {
    ShortRestAnswer? answer;
    await pumpEntityWidget(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: const Key('open'),
          onPressed: () async => answer = await showDialog<ShortRestAnswer>(
            context: context,
            builder: (_) => ShortRestDialog(character: entityCharacter()),
          ),
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
      entities: FakeEntityRepository(),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();

    expect(find.text('Repair Coloso de ejemplo with hit dice'), findsOneWidget);
    await tester.tap(find.byKey(const Key('hit-dice-fighter-plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('entity-hit-dice-fighter-plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('rest-short-confirm')));
    await tester.pumpAndSettle();
    expect(answer?.hitDice, {'fighter': 1});
    expect(answer?.entityHitDice, {
      'entityId': 'e1',
      'dice': {'fighter': 1},
    });
  });
}
