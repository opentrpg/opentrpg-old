import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

FakeCatalogRepository _catalog(int subclassLevel) {
  final base = buildCharactersCatalog();
  return FakeCatalogRepository(
    classList: base.classList,
    classDetails: {
      ...base.classDetails,
      'fighter': ClassDetail(
        index: 'fighter',
        name: 'Fighter',
        hitDie: 10,
        subclassLevel: subclassLevel,
        subclasses: const [Subclass(index: 'champion', name: 'Champion')],
        levels: const [ClassLevel(level: 1)],
      ),
    },
    raceList: base.raceList,
    raceDetails: base.raceDetails,
  );
}

void main() {
  group('sheet editor subclass', () {
    for (final (level, shown) in [(3, true), (4, false)]) {
      testWidgets('a fighter 3 whose catalog subclass level is $level shows it: $shown', (
        tester,
      ) async {
        await pumpCharactersApp(
          tester,
          characters: FakeCharactersRepository(characters: [makeCharacterJson()]),
          location: '/characters/ch1/edit',
          catalog: _catalog(level),
        );

        expect(find.byKey(const Key('class-subclass-0')), shown ? findsOneWidget : findsNothing);
      });
    }
  });
}
