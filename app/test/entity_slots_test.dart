import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/characters/domain/entity_slot_fit.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/entity/entity_section.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'entity_fixtures.dart';
import 'helpers/item_fakes.dart';

CharacterItem _weapon(
  String id,
  String name,
  String subcategory, {
  List<String> properties = const [],
  String? installedIn,
}) => CharacterItem(
  id: id,
  templateId: 't-$id',
  quantity: 1,
  equipped: false,
  system: {'installedIn': ?installedIn},
  effective: dnd5eEffectiveItem(
    name: name,
    category: 'Weapon',
    subcategory: subcategory,
    properties: properties,
    damage: const ItemDamage(dice: '2d6', type: 'bludgeoning'),
  ),
);

final _items = [
  _weapon('m1', 'Martillo de ejemplo', 'Martial Melee Weapons'),
  _weapon('s1', 'Vara de ejemplo', 'Simple Melee Weapons'),
  _weapon('r1', 'Ballesta de ejemplo', 'Martial Ranged Weapons', properties: ['ammunition']),
  _weapon('i1', 'Mazo de ejemplo', 'Martial Melee Weapons', installedIn: 'Coloso de ejemplo'),
];

void main() {
  test('a slot takes free items of its kinds, categories and range', () {
    const martial = EntitySlot(key: 'brazo', kinds: ['weapon'], categories: ['martial']);
    expect([for (final i in entitySlotCandidates(martial, _items)) i.id], ['m1', 'r1']);
    const ranged = EntitySlot(key: 'torre', kinds: ['weapon'], range: 'ranged');
    expect([for (final i in entitySlotCandidates(ranged, _items)) i.id], ['r1']);
    const melee = EntitySlot(key: 'puño', kinds: ['weapon'], range: 'melee');
    expect([for (final i in entitySlotCandidates(melee, _items)) i.id], ['m1', 's1']);
  });

  testWidgets('the install picker lists only fitting items and installs the chosen one', (
    tester,
  ) async {
    final entities = FakeEntityRepository();
    await pumpEntityWidget(
      tester,
      EntitySection(character: entityCharacter(), canEdit: true),
      entities: entities,
      inventory: FakeInventoryRepository(items: {'ch1': _items}),
    );

    await tester.ensureVisible(find.byKey(const Key('entity-install-e1-brazo')));
    await tester.tap(find.byKey(const Key('entity-install-e1-brazo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entity-install-picker')), findsOneWidget);
    expect(find.byKey(const Key('entity-install-pick-m1')), findsOneWidget);
    expect(find.byKey(const Key('entity-install-pick-r1')), findsOneWidget);
    expect(find.byKey(const Key('entity-install-pick-s1')), findsNothing);
    expect(find.byKey(const Key('entity-install-pick-i1')), findsNothing);

    await tester.tap(find.byKey(const Key('entity-install-pick-m1')));
    await tester.pumpAndSettle();
    expect(entities.calls.last.memberName, #install);
    expect(entities.calls.last.positionalArguments, ['ch1', 'e1', 'brazo', 'm1']);
    expect(find.text('Martillo de ejemplo installed.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('entity-uninstall-w1')));
    await tester.pumpAndSettle();
    expect(entities.calls.last.memberName, #uninstall);
  });

  testWidgets('an enhancement is applied to an installed item', (tester) async {
    final entities = FakeEntityRepository();
    await pumpEntityWidget(
      tester,
      EntitySection(character: entityCharacter(), canEdit: true),
      entities: entities,
    );
    await tester.ensureVisible(find.byKey(const Key('entity-enhance-w1')));
    await tester.tap(find.byKey(const Key('entity-enhance-w1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entity-enhance-pick-acople-ejemplo')));
    await tester.pumpAndSettle();
    expect(entities.calls.last.memberName, #enhance);
    expect(entities.calls.last.positionalArguments.last, 'acople-ejemplo');
  });

  test('an installed item names its vehicle', () {
    expect(installedInOf(_items.last), 'Coloso de ejemplo');
    expect(installedInOf(_items.first), isNull);
  });
}
