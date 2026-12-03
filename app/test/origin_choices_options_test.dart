import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/ui/item_detail_page.dart';

import 'helpers/character_fakes.dart';
import 'origin_choices_fixtures.dart';

void main() {
  group('race and background choices in creation', () {
    testWidgets('the draconic ancestry shows the resistance it grants', (tester) async {
      await originToBackground(
        tester,
        choices: [
          makeOriginChoiceJson(
            key: 'race.trait.draconic-ancestry',
            name: 'Linaje dracónico',
            kind: 'TraitOption',
            options: [
              {
                'index': 'red',
                'name': 'Rojo',
                'eligible': true,
                'description': ['Dragón rojo.'],
                'damageType': 'fire',
              },
            ],
          ),
        ],
      );
      await originNext(tester);
      expect(find.textContaining('Damage resistance: fuego.'), findsOneWidget);
    });

    testWidgets('a race cantrip shows its description and the info button', (tester) async {
      await originToBackground(
        tester,
        choices: [
          makeOriginChoiceJson(
            key: 'race.subrace.cantrip',
            name: 'Truco (subraza)',
            kind: 'Cantrip',
            options: [
              {
                'index': 'light',
                'name': 'Light',
                'eligible': true,
                'description': ['You touch one object that is no larger than 10 feet.'],
                'spellLevel': 0,
              },
              {
                'index': 'mage-hand',
                'name': 'Mage Hand',
                'eligible': true,
                'description': ['A spectral, floating hand appears.'],
              },
            ],
          ),
        ],
      );
      await originNext(tester);
      expect(find.textContaining('You touch one object'), findsOneWidget);
      expect(find.byKey(const Key('detail-spell-light')), findsOneWidget);
      expect(find.byKey(const Key('detail-spell-mage-hand')), findsOneWidget);
    });

    testWidgets('an option that is a catalog item opens its detail', (tester) async {
      await originToBackground(
        tester,
        choices: [
          makeOriginChoiceJson(
            key: 'race.weapons',
            name: 'Arma (raza)',
            kind: 'Weapon',
            options: [
              {
                'index': 'longsword',
                'name': 'Longsword',
                'eligible': true,
                'description': <String>[],
                'itemId': 'longsword',
              },
              {
                'index': 'any-martial',
                'name': 'Cualquier arma marcial',
                'eligible': true,
                'description': <String>[],
              },
            ],
          ),
        ],
      );
      await originNext(tester);
      expect(find.byKey(const Key('detail-item-longsword')), findsOneWidget);
      expect(find.byKey(const Key('detail-item-any-martial')), findsNothing);

      await originTap(tester, find.byKey(const Key('detail-item-longsword')));
      expect(find.byType(ItemDetailPage), findsOneWidget);
      expect(find.text('Longsword'), findsWidgets);
    });

    testWidgets('a tools choice shows the note once and the detail of each one', (tester) async {
      const note = 'Eliges competencia con 1 de estas herramientas.';
      await originToBackground(
        tester,
        choices: [
          makeOriginChoiceJson(
            key: 'background.tools',
            name: 'Herramientas (trasfondo)',
            kind: 'Tool',
            source: 'background',
            note: note,
            options: [
              {
                'index': 'smiths-tools',
                'name': "Smith's Tools",
                'eligible': true,
                'description': ['Para forjar y reparar metal.'],
                'itemId': 'longsword',
              },
              {
                'index': 'brewers-supplies',
                'name': "Brewer's Supplies",
                'eligible': true,
                'description': ['Para fermentar bebidas.'],
                'itemId': 'longsword',
              },
            ],
          ),
        ],
      );
      await originNext(tester);

      expect(find.text(note), findsOneWidget, reason: 'the note goes once in the header');
      expect(find.text("Smith's Tools"), findsOneWidget);
      expect(find.textContaining('Para forjar y reparar metal.'), findsOneWidget);
      expect(find.textContaining('Para fermentar bebidas.'), findsOneWidget);
      expect(find.byKey(const Key('detail-item-smiths-tools')), findsOneWidget);
      expect(find.byKey(const Key('detail-item-brewers-supplies')), findsOneWidget);

      await originTap(tester, find.byKey(const Key('detail-item-smiths-tools')));
      expect(find.byType(ItemDetailPage), findsOneWidget);
    });
  });
}
