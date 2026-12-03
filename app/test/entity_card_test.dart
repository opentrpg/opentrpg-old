import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_dnd5e/characters/ui/entity/entity_section.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'entity_fixtures.dart';
import 'helpers/fakes.dart';

Future<FakeEntityRepository> _pump(
  WidgetTester tester, {
  bool inside = false,
  bool online = true,
  bool isDm = false,
  Map<String, dynamic>? vehicle,
}) async {
  final entities = FakeEntityRepository();
  await pumpEntityWidget(
    tester,
    EntitySection(
      character: entityCharacter(inside: inside, vehicle: vehicle),
      canEdit: true,
      isDm: isDm,
    ),
    entities: entities,
    online: online,
  );
  return entities;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the vehicle card shows its vitals, seats, slots and upgrades', (tester) async {
    await _pump(tester, inside: true);

    expect(find.text('Coloso de ejemplo'), findsOneWidget);
    expect(find.text('Vehicle · Large · Speed 35 ft.'), findsOneWidget);
    expect(find.text('AC 15'), findsOneWidget);
    expect(find.text('HP 30 / 40'), findsOneWidget);
    expect(find.text('Pilot takes 1/2 of the damage'), findsOneWidget);
    expect(find.byKey(const Key('entity-occupant-ch1')), findsOneWidget);
    expect(find.text('Cover'), findsOneWidget);
    expect(find.byKey(const Key('entity-leave-ch1')), findsOneWidget);
    expect(find.byKey(const Key('entity-enter-e1-mando')), findsNothing);
    expect(find.byKey(const Key('entity-enter-e1-banco')), findsNothing);
    expect(find.text('Change window open · opens after a long rest'), findsOneWidget);
    expect(
      find.text('Brazo · 2 slots · martial weapons · wielded two-handed · reload: action'),
      findsOneWidget,
    );
    expect(find.text('Mazo de ejemplo'), findsOneWidget);
    expect(find.text('1 empty slot'), findsOneWidget);
    expect(find.text('Acople · level 14 · 1/1 uses · Short rest'), findsOneWidget);
    expect(find.byKey(const Key('entity-heal-e1')), findsNothing);
    expect(find.text('Waits where it is.'), findsOneWidget);
  });

  testWidgets('damage, entering, toggles and the window go to the server', (tester) async {
    final entities = await _pump(tester);

    await tester.enterText(find.byKey(const Key('entity-amount-e1')), '8');
    await _tap(tester, 'entity-damage-e1');
    expect(entities.calls.last.memberName, #damage);
    expect(entities.calls.last.positionalArguments, ['ch1', 'e1', 8]);

    await _tap(tester, 'entity-enter-e1-mando');
    expect(entities.calls.last.memberName, #enterSeat);
    expect(entities.calls.last.positionalArguments, ['ch1', 'e1', 'mando']);
    expect(find.text('Ilsa is inside.'), findsOneWidget);

    await _tap(tester, 'entity-toggle-plegado');
    expect(entities.calls.last.memberName, #toggle);
    expect(entities.calls.last.namedArguments[#on], isTrue);

    await _tap(tester, 'entity-window-close-e1');
    expect(entities.calls.last.memberName, #closeWindow);
  });

  testWidgets('a refused toggle shows the server message', (tester) async {
    final entities = FakeEntityRepository()
      ..error = dioError(409, data: {'detail': 'Someone is inside: it cannot fold.'});
    await pumpEntityWidget(
      tester,
      EntitySection(character: entityCharacter(inside: true), canEdit: true),
      entities: entities,
    );

    await _tap(tester, 'entity-toggle-plegado');
    expect(find.text('Someone is inside: it cannot fold.'), findsOneWidget);
  });

  testWidgets('an inactive vehicle offers the quick repair; a closed window locks slots', (
    tester,
  ) async {
    final entities = await _pump(
      tester,
      vehicle: vehicleJson(status: 'inactive', windowOpen: false),
    );

    expect(find.text('Vehicle · Large · Speed 35 ft. · Inactive'), findsOneWidget);
    expect(find.text('Change window closed · opens after a long rest'), findsOneWidget);
    expect(find.byKey(const Key('entity-window-close-e1')), findsNothing);
    final install = tester.widget<FilledButton>(find.byKey(const Key('entity-install-e1-brazo')));
    expect(install.onPressed, isNull);

    await _tap(tester, 'entity-quick-repair-e1');
    expect(entities.calls.last.memberName, #quickRepair);
  });

  testWidgets('offline every write is disabled', (tester) async {
    await _pump(tester, online: false);
    final damage = tester.widget<FilledButton>(find.byKey(const Key('entity-damage-e1')));
    expect(damage.onPressed, isNull);
    final enter = tester.widget<FilledButton>(find.byKey(const Key('entity-enter-e1-mando')));
    expect(enter.onPressed, isNull);
  });

  test('Spanish loads the vehicle texts', () async {
    final es = await Dnd5eLocalizations.delegate.load(const Locale('es'));
    expect(es.entitySectionTitle, 'Vehículos y formas');
    expect(es.entitySlotEmpty(2), '2 huecos libres');
  });
}
