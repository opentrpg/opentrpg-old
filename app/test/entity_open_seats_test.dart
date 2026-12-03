import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart' show EntityRole, OpenSeat, OpenSeatVehicle;
import 'package:opentrpg_dnd5e/characters/ui/entity/entity_section.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'entity_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

const openVehicles = [
  OpenSeatVehicle(
    entityId: 'e9',
    name: 'Coloso de ejemplo',
    ownerCharacterId: 'ch2',
    ownerCharacterName: 'Ilsa',
    seats: [
      OpenSeat(key: 'mando', sizes: ['Small', 'Medium']),
      OpenSeat(key: 'banco', role: EntityRole.passenger, fromLevel: 5),
    ],
  ),
  OpenSeatVehicle(
    entityId: 'e1',
    name: 'Andador propio',
    ownerCharacterId: 'ch1',
    ownerCharacterName: 'Mara',
    seats: [OpenSeat(key: 'mando')],
  ),
];

CharacterDetail mara({String owner = 'u1'}) =>
    CharacterDetail.fromJson(makeCharacterJson(name: 'Mara', status: 'Active', ownerUserId: owner));

Future<FakeEntityRepository> pumpOpenSeats(
  WidgetTester tester, {
  CharacterDetail? character,
  ThemeData? theme,
}) async {
  final entities = FakeEntityRepository()..seats = openVehicles;
  await pumpEntityWidget(
    tester,
    EntitySectionBlock(character: character ?? mara(), canEdit: true, title: 'VEHICLES AND FORMS'),
    entities: entities,
    theme: theme,
  );
  return entities;
}

void main() {
  testWidgets('an owned character outside a vehicle picks a free seat of another one', (
    tester,
  ) async {
    final entities = await pumpOpenSeats(tester);
    expect(find.text('VEHICLES AND FORMS'), findsOneWidget);

    await tester.tap(find.byKey(const Key('entity-open-seats')));
    await tester.pumpAndSettle();
    expect(find.text('Free seats'), findsOneWidget);
    expect(find.text('Owned by Ilsa'), findsOneWidget);
    expect(find.text('Pilot · Small, Medium'), findsOneWidget);
    expect(find.text('Passenger · from level 5'), findsOneWidget);
    expect(find.text('Andador propio'), findsNothing);

    await tester.tap(find.byKey(const Key('entity-open-seat-e9-banco')));
    await tester.pumpAndSettle();
    expect(entities.names.last, 'enterSeat');
    expect(entities.calls.last.positionalArguments, ['ch1', 'e9', 'banco']);
    expect(find.text('Mara is inside.'), findsOneWidget);
  });

  testWidgets('a refused seat shows the server message', (tester) async {
    final entities = await pumpOpenSeats(tester);
    entities.error = dioError(409, data: {'detail': 'Size Large does not fit this seat.'});

    await tester.tap(find.byKey(const Key('entity-open-seats')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entity-open-seat-e9-mando')));
    await tester.pumpAndSettle();
    expect(find.text('Size Large does not fit this seat.'), findsOneWidget);
  });

  testWidgets('another user\'s character or one already inside gets no picker', (tester) async {
    await pumpOpenSeats(tester, character: mara(owner: 'u2'));
    expect(find.byKey(const Key('entity-open-seats')), findsNothing);
    expect(find.text('VEHICLES AND FORMS'), findsNothing);

    await pumpOpenSeats(tester, character: entityCharacter(inside: true));
    expect(find.byKey(const Key('entity-open-seats')), findsNothing);
  });

  test('Spanish loads the open seat texts', () async {
    final es = await Dnd5eLocalizations.delegate.load(const Locale('es'));
    expect(es.entityOpenSeatsButton, 'Subir a un vehículo');
    expect(es.entityOpenSeatsOwner('Ilsa'), 'De Ilsa');
  });
}
