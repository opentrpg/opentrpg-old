import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/encounter/ui/combatant_row.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';
import 'package:opentrpg_dnd5e/encounter/encounter_models.dart';
import 'package:opentrpg_dnd5e/encounter/ui/hp_kind_button.dart';

import 'encounter_fixtures.dart';
import 'remaining_screens_fixtures.dart' show loadFontsRemainingScreens;
import 'helpers/encounter_fakes.dart';

Combatant _pilot({String vehicle = 'Coloso de ejemplo'}) {
  final base = makeCharacterCombatant(id: 'p1', name: 'Ilsa', initiative: 15);
  return Combatant(
    id: base.id,
    isCreature: false,
    name: base.name,
    characterId: base.characterId,
    initiative: base.initiative,
    attitude: base.attitude,
    armorClass: base.armorClass,
    hitPointsMax: base.hitPointsMax,
    hitPointsCurrent: base.hitPointsCurrent,
    character: base.character,
    entity: CombatantEntity(
      id: 'e1',
      name: vehicle,
      armorClass: 15,
      hitPointsCurrent: 30,
      hitPointsMax: 40,
      hitPointsTemp: 5,
      cover: true,
      coverText: 'Not a valid target from outside.',
    ),
  );
}

void main() {
  setUpAll(loadFontsRemainingScreens);

  test('the combatant reads the entity it is inside and the change can target it', () {
    final combatant = Combatant.fromJson({
      'id': 'p1',
      'kind': 'Character',
      'name': 'Ilsa',
      'entity': {
        'id': 'e1',
        'name': 'Coloso de ejemplo',
        'armorClass': 15,
        'hitPointsCurrent': 30,
        'hitPointsMax': 40,
        'hitPointsTemp': 3,
        'cover': true,
        'coverText': 'Not a valid target from outside.',
        'role': 'pilot',
        'kind': 'vehicle',
      },
    });
    expect(combatant.entity?.name, 'Coloso de ejemplo');
    expect(combatant.entity?.cover, isTrue);
    expect(combatant.entity?.hitPointsTemp, 3);
    expect(combatant.entity?.coverText, 'Not a valid target from outside.');
    expect(const HitPointsChange(combatantId: 'p1', delta: -5, entityId: 'e1').toJson(), {
      'combatantId': 'p1',
      'hitPointsDelta': -5,
      'entityId': 'e1',
    });
  });

  testWidgets('the row shows the vehicle and the damage can go to it', (tester) async {
    final repository = await pumpEncounter(
      tester,
      encounter: FakeEncounterRepository(combatants: [_pilot()]),
    );

    expect(find.text('HP 30 / 40 · AC 15 · '), findsOneWidget);
    expect(find.text('Coloso de ejemplo'), findsWidgets);
    final badge = find.byKey(const Key('combatant-cover-p1'));
    expect(badge, findsOneWidget);
    expect(
      tester.widget<Tooltip>(find.descendant(of: badge, matching: find.byType(Tooltip))).message,
      'Not a valid target from outside.',
    );

    await tester.tap(find.byKey(const Key('combatant-row-p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hp-target-entity')));
    await tester.pumpAndSettle();
    expect(tester.widget<HpKindButton>(find.byKey(const Key('hp-temporary'))).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('hp-change-field')), '-8');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    final change = repository.hitPointCalls.single.single;
    expect(change.delta, -8);
    expect(change.entityId, 'e1');

    await tester.tap(find.byKey(const Key('hp-undo')));
    await tester.pumpAndSettle();
    expect(repository.hitPointCalls.last.single.entityId, 'e1');
    expect(repository.hitPointCalls.last.single.setCurrent, 30);
    expect(repository.hitPointCalls.last.single.setTemporary, 5);
  });

  testWidgets('on a phone the vehicle gets its own line and only its name is cut', (tester) async {
    tester.view.physicalSize = const Size(360, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark(),
          localizationsDelegates: [Dnd5eLocalizations.delegate, ...coreLocalizationsDelegates],
          home: Scaffold(
            body: CombatantRow(
              combatant: _pilot(vehicle: 'Coloso de ejemplo con un nombre larguísimo de prueba'),
              active: false,
              selected: false,
              onSelect: (_) {},
              onEditInitiative: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final hp = find.byKey(const Key('combatant-entity-hp-p1'));
    final name = find.byKey(const Key('combatant-entity-name-p1'));
    RenderParagraph paragraph(Finder f) =>
        tester.renderObject(find.descendant(of: f, matching: find.byType(RichText)));
    expect(find.text('HP 30 / 40 · AC 15 · '), findsOneWidget);
    expect(paragraph(hp).didExceedMaxLines, isFalse);
    expect(paragraph(hp).size.width, paragraph(hp).getMaxIntrinsicWidth(double.infinity));
    expect(paragraph(name).didExceedMaxLines, isTrue);
    expect(tester.getRect(hp).right, lessThanOrEqualTo(tester.getRect(name).left));
    expect(
      tester.getRect(find.byKey(const Key('combatant-cover-p1'))).right,
      lessThanOrEqualTo(360),
    );
    expect(tester.getRect(hp).top, greaterThan(tester.getRect(find.text('Ilsa')).bottom));
    expect(tester.takeException(), isNull);
  });
}
