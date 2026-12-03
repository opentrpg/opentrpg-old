import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/entity/entity_section.dart';

import 'entity_fixtures.dart';
import 'helpers/character_fakes.dart';

const _none = {'canRepair': false, 'canSeat': false, 'canInstall': false, 'canToggle': false};

const _passenger = {
  'characterId': 'ch7',
  'name': 'Bruno',
  'seatKey': 'mando',
  'role': 'pilot',
  'coverFromOutside': true,
};

Future<FakeEntityRepository> _pump(WidgetTester tester, CharacterDetail character) async {
  final entities = FakeEntityRepository();
  await pumpEntityWidget(
    tester,
    EntitySection(character: character, canEdit: true),
    entities: entities,
  );
  return entities;
}

Map<String, dynamic> _grant(String key, List<Map<String, String>> forms) => {
  'key': key,
  'kind': 'form',
  'name': 'Forma de ejemplo',
  'sourceIndex': 'muda-ejemplo',
  'created': false,
  'forms': forms,
};

CharacterDetail _shifter() => CharacterDetail.fromJson({
  ...makeCharacterJson(name: 'Ilsa', status: 'Active'),
  'entityGrants': [
    _grant('forma-ejemplo', [
      {'index': 'wolf', 'name': 'Wolf'},
      {'index': 'panther', 'name': 'Panther'},
    ]),
    _grant('gato-ejemplo', [
      {'index': 'cat', 'name': 'Cat'},
    ]),
  ],
});

T _widget<T extends Widget>(WidgetTester tester, String key) =>
    tester.widget<T>(find.byKey(Key(key)));

void main() {
  testWidgets('without permissions the card keeps the controls locked', (tester) async {
    final vehicle = vehicleJson(pilots: [_passenger], permissions: _none);
    await _pump(tester, entityCharacter(vehicle: vehicle));

    expect(find.byKey(const Key('entity-menu-e1')), findsNothing);
    expect(find.byKey(const Key('entity-repair-e1')), findsNothing);
    expect(_widget<TextButton>(tester, 'entity-unseat-ch7').onPressed, isNull);
    expect(find.byKey(const Key('entity-seat-other-e1-mando')), findsNothing);
    expect(_widget<FilledButton>(tester, 'entity-install-e1-brazo').onPressed, isNull);
    expect(_widget<TextButton>(tester, 'entity-window-close-e1').onPressed, isNull);
    expect(_widget<SwitchListTile>(tester, 'entity-toggle-plegado').onChanged, isNull);
    expect(_widget<SegmentedButton<String>>(tester, 'entity-order-e1').onSelectionChanged, isNull);
  });

  testWidgets('the flags open the controls, installing even with the window closed', (
    tester,
  ) async {
    final vehicle = vehicleJson(
      windowOpen: false,
      pilots: [_passenger],
      permissions: {'canRepair': true, 'canSeat': true, 'canInstall': true, 'canToggle': true},
    );
    final entities = await _pump(tester, entityCharacter(vehicle: vehicle));

    expect(find.byKey(const Key('entity-menu-e1')), findsOneWidget);
    expect(find.byKey(const Key('entity-repair-e1')), findsOneWidget);
    expect(_widget<SwitchListTile>(tester, 'entity-toggle-plegado').onChanged, isNotNull);
    expect(_widget<FilledButton>(tester, 'entity-install-e1-brazo').onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('entity-unseat-ch7')));
    await tester.pumpAndSettle();
    expect(entities.calls.last.positionalArguments, ['ch1', 'e1', 'ch7']);
  });

  testWidgets('a form grant with several creatures asks which one to take', (tester) async {
    final entities = await _pump(tester, _shifter());

    await tester.tap(find.byKey(const Key('entity-grant-action-forma-ejemplo')));
    await tester.pumpAndSettle();
    expect(find.text('Forma de ejemplo: choose a form'), findsOneWidget);
    await tester.tap(find.byKey(const Key('entity-form-pick-panther')));
    await tester.pumpAndSettle();
    expect(entities.calls.last.memberName, #enterForm);
    expect(entities.calls.last.positionalArguments, ['ch1', 'forma-ejemplo']);
    expect(entities.calls.last.namedArguments[#formIndex], 'panther');

    await tester.tap(find.byKey(const Key('entity-grant-action-gato-ejemplo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entity-form-picker')), findsNothing);
    expect(entities.calls.last.namedArguments[#formIndex], 'cat');
  });
}
