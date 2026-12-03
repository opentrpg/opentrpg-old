import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_dnd5e/characters/ui/entity/entity_header_hp.dart';
import 'package:opentrpg_dnd5e/characters/ui/entity/entity_menu.dart';
import 'package:opentrpg_dnd5e/characters/models/dnd5e_character_views.dart';

import 'entity_fixtures.dart';

void main() {
  final translated = {...vehicleJson(), 'originalName': 'Sample Colossus'};

  testWidgets('the entity HP header shows the original name when it differs', (tester) async {
    final c = entityCharacter(vehicle: translated, inside: true);
    await pumpEntityWidget(
      tester,
      EntityHeaderHp(occupancy: c.dnd5e.occupancy!),
      entities: FakeEntityRepository(),
    );
    expect(find.textContaining('Coloso de ejemplo'), findsOneWidget);
    expect(find.textContaining('Sample Colossus'), findsOneWidget);
  });

  testWidgets('the entity HP header shows only the name without a different original', (
    tester,
  ) async {
    final c = entityCharacter(inside: true);
    await pumpEntityWidget(
      tester,
      EntityHeaderHp(occupancy: c.dnd5e.occupancy!),
      entities: FakeEntityRepository(),
    );
    expect(find.text('Coloso de ejemplo'), findsOneWidget);
    expect(find.byKey(const Key('original-name-suffix')), findsNothing);
  });

  testWidgets('the lost dialog shows the original name under its title', (tester) async {
    final c = entityCharacter(vehicle: translated);
    await pumpEntityWidget(
      tester,
      EntityMenu(entity: c.dnd5e.entities.first),
      entities: FakeEntityRepository(),
    );
    await tester.tap(find.byKey(const Key('entity-menu-e1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as lost').last);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Sample Colossus')),
      findsOneWidget,
    );
  });
}
