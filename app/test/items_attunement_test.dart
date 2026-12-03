import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/items/ui/attunement_dialog.dart' show isAttunementLimit;

import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  group('inventory', () {
    group('attunement: limit of 3 items', () {
      FakeInventoryRepository threeAttuned() => FakeInventoryRepository(
        items: {
          'ch1': [
            for (final id in ['a', 'b', 'c'])
              makeCharacterItem(
                id: id,
                templateId: 't-$id',
                attuned: true,
                effective: makeEffective(
                  name: 'Amuleto $id',
                  category: 'MagicItem',
                  damageDice: null,
                  requiresAttunement: true,
                ),
              ),
            makeCharacterItem(
              id: 'ring',
              templateId: 't-ring',
              effective: makeEffective(
                name: 'Anillo',
                category: 'MagicItem',
                damageDice: null,
                requiresAttunement: true,
              ),
            ),
          ],
        },
      );

      testWidgets(
        'a 409 attunement-limit opens "Choose which to drop" and retries with replaceAttunedItemId',
        (tester) async {
          final inventory = threeAttuned();
          await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
          await openInventoryItems(tester);
          expect(find.text('Sintonizados 3/3'), findsOneWidget);

          await menuItems(tester, 'ring', 'Sintonizar');

          expect(inventory.patches.first.patch.attuned, isTrue);
          expect(inventory.patches.first.patch.replaceAttunedItemId, isNull);
          expect(find.byKey(const Key('attunement-dialog')), findsOneWidget);
          expect(find.text('Choose which to drop'), findsOneWidget);
          for (final id in ['a', 'b', 'c']) {
            expect(find.byKey(Key('attunement-drop-$id')), findsOneWidget);
          }
          expect(find.byKey(const Key('attunement-drop-ring')), findsNothing);

          await tapItems(tester, find.byKey(const Key('attunement-drop-b')));

          final retry = inventory.patches.last.patch;
          expect(retry.attuned, isTrue);
          expect(retry.replaceAttunedItemId, 'b');
          expect(retry.toJson(), {'attuned': true, 'replaceAttunedItemId': 'b'});
          expect(find.byKey(const Key('attunement-dialog')), findsNothing);
          expect(find.text('Sintonizados 3/3'), findsOneWidget);
          expect(find.textContaining('Anillo attuned; you dropped Amuleto b.'), findsOneWidget);
        },
      );

      testWidgets('canceling the dialog changes nothing', (tester) async {
        final inventory = threeAttuned();
        await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
        await openInventoryItems(tester);

        await menuItems(tester, 'ring', 'Sintonizar');
        await tapItems(tester, find.byKey(const Key('attunement-cancel')));

        expect(inventory.patches, hasLength(1));
        expect(find.byKey(const Key('attunement-dialog')), findsNothing);
        expect(find.text('Sintonizados 3/3'), findsOneWidget);
      });

      testWidgets('other server errors do not open the dialog', (tester) async {
        final inventory = FakeInventoryRepository(
          items: {
            'ch1': [
              makeCharacterItem(
                id: 'ring',
                templateId: 't-ring',
                effective: makeEffective(
                  name: 'Anillo',
                  category: 'MagicItem',
                  damageDice: null,
                  requiresAttunement: true,
                ),
              ),
            ],
          },
        );
        await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
        await openInventoryItems(tester);
        inventory.error = dioError(null);
        await menuItems(tester, 'ring', 'Sintonizar');
        expect(find.byKey(const Key('attunement-dialog')), findsNothing);
        expect(find.textContaining('Could not connect'), findsOneWidget);
      });

      test('the code is read from the ProblemDetails', () {
        expect(isAttunementLimit(dioError(409, data: {'code': 'attunement-limit'})), isTrue);
        expect(isAttunementLimit(dioError(409, data: {'code': 'other'})), isFalse);
        expect(isAttunementLimit(dioError(409)), isFalse);
      });
    });
    testWidgets('removing with 202 shows the approval message', (tester) async {
      final inventory = FakeInventoryRepository(
        requiresApproval: true,
        items: {
          'ch1': [makeCharacterItem(id: 'a')],
        },
      );
      await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
      await openInventoryItems(tester);

      await menuItems(tester, 'a', 'Quitar');
      await tapItems(tester, find.byKey(const Key('confirm-action')));
      expect(inventory.removed.single.itemId, 'a');
      expect(find.text('Enviado al DM para aprobación'), findsOneWidget);
      expect(find.byKey(const Key('inv-item-a')), findsOneWidget);
    });
  });
}
