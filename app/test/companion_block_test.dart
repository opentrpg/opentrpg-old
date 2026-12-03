import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/ui/beast_page.dart';
import 'package:opentrpg_dnd5e/characters/domain/change_details.dart';
import 'package:opentrpg_dnd5e/characters/domain/dnd5e_change_request_types.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'companion_fixtures.dart';

void main() {
  testWidgets('the picker only offers the beasts of the filter and saves the chosen one', (
    tester,
  ) async {
    final characters = repoCompanion();
    final catalog = FakeCatalogRepository(
      beastList: const [wolfCompanion, catCompanion, boarCompanion, bearCompanion],
    );
    await pumpCompanion(tester, characters: characters, catalog: catalog);

    expect(find.byKey(const Key('companion-pending')), findsOneWidget);
    expect(
      find.text('Vínculo de ejemplo: choose a beast (CR 1/4 or less, size small or medium).'),
      findsOneWidget,
    );

    await tapCompanion(tester, 'companion-choose');
    expect(catalog.beastCalls.last, (maxCr: 0.25, fly: null, swim: null));
    expect(find.byKey(const Key('companion-beast-wolf')), findsOneWidget);
    expect(find.byKey(const Key('companion-beast-boar')), findsOneWidget);
    expect(find.byKey(const Key('companion-beast-cat')), findsNothing);
    expect(find.byKey(const Key('companion-beast-brown-bear')), findsNothing);

    await tester.tap(find.byKey(const Key('companion-beast-wolf')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('companion-name')), 'Ceniza');
    await tester.tap(find.byKey(const Key('companion-name-save')));
    await tester.pumpAndSettle();

    expect(characters.companionChoices.single, (beastIndex: 'wolf', name: 'Ceniza'));
    expect(find.byKey(const Key('companion-card')), findsOneWidget);
    expect(find.text('Companion: Ceniza'), findsOneWidget);
    expect(find.byKey(const Key('companion-pending')), findsNothing);
  });
  testWidgets('the companion block explains every value and rolls its attacks', (tester) async {
    final characters = repoCompanion(companion: makeCompanionJson());
    await pumpCompanion(tester, characters: characters);

    expect(find.text('Wolf · Medium · CR 1/4 · 40 ft.'), findsOneWidget);
    expect(find.byKey(const Key('companion-hp')), findsOneWidget);

    await tapCompanion(tester, 'stat-companion.armorClass');
    expect(find.text('CA de la bestia'), findsOneWidget);
    expect(find.text('Competencia del personaje'), findsOneWidget);
    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();

    await tapCompanion(tester, 'stat-companion.hitPointsMax');
    expect(find.text('4 × Nivel de explorador (3)'), findsOneWidget);
    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();

    await tapCompanion(tester, 'stat-companion.attack.1');
    expect(find.text('Ataque de la bestia'), findsOneWidget);
    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('companion-attack-0')), findsNothing);
    expect(find.text('Damage 2d4+4'), findsOneWidget);
    await tapCompanion(tester, 'companion-attack-1');
    expect(find.text('20'), findsWidgets);
    expect(find.text('Bite: attack'), findsOneWidget);
  });
  testWidgets('the companion HP is adjusted without approval', (tester) async {
    final characters = repoCompanion(companion: makeCompanionJson());
    await pumpCompanion(tester, characters: characters);

    await tester.enterText(find.byKey(const Key('companion-hp-amount')), '5');
    await tapCompanion(tester, 'companion-hp-minus');
    expect(characters.companionHpCalls.single, (delta: -5, current: null));
    expect(find.text('7 / '), findsOneWidget);

    await tapCompanion(tester, 'companion-hp-plus');
    expect(characters.companionHpCalls.last, (delta: 5, current: null));
    expect(find.text('12 / '), findsOneWidget);
  });
  testWidgets('changing the beast as a player is sent to the DM', (tester) async {
    final characters = repoCompanion(companion: makeCompanionJson());
    await pumpCompanion(tester, characters: characters);

    await tapCompanion(tester, 'companion-menu');
    await tester.tap(find.text('Change beast'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('companion-beast-boar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('companion-name-save')));
    await tester.pumpAndSettle();

    expect(characters.companionChoices.single, (beastIndex: 'boar', name: 'Ceniza'));
    expect(characters.requests.single.type, Dnd5eChangeRequestType.companion);
    expect(find.text('Sent to the DM for approval'), findsOneWidget);
    await tapCompanion(tester, 'companion-menu');
    expect(find.text('Remove companion'), findsNothing);
  });
  testWidgets('the sheet also offers choosing a companion', (tester) async {
    await pumpCompanion(tester, characters: repoCompanion(), tab: 'summary');

    expect(find.text('Animal companion'), findsWidgets);
    expect(find.byKey(const Key('companion-choose')), findsOneWidget);
  });
  test('the detail of a companion request compares beast and name', () {
    final request = makeChangeRequest(
      type: 'Companion',
      payload: {'beastIndex': 'boar', 'beastName': 'Boar', 'name': 'Colmillo'},
      before: {'beastIndex': 'wolf', 'beastName': 'Wolf', 'name': 'Ceniza'},
    );

    final detail = describeChange(request) as SheetChangeDetail;
    expect(detail.fields, [
      (label: 'Beast', before: 'Wolf', after: 'Boar'),
      (label: 'Name', before: 'Ceniza', after: 'Colmillo'),
    ]);
    expect(
      dnd5eChangeRequestTypeLabel(
        lookupDnd5eLocalizations(const Locale('en')),
        request.type.apiValue,
      ),
      'Animal companion',
    );
  });
  testWidgets('the picker opens the detail of a beast without choosing it', (tester) async {
    final characters = repoCompanion();
    await pumpCompanion(tester, characters: characters);

    await tapCompanion(tester, 'companion-choose');
    await tapCompanion(tester, 'detail-beast-wolf');
    expect(find.byType(BeastPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BeastPage), findsNothing);
    expect(find.byKey(const Key('companion-beast-wolf')), findsOneWidget);
    expect(characters.companionChoices, isEmpty);
  });
}
