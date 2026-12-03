import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'item_enhancements_fixtures.dart';

void main() {
  testWidgets('the enhanced item shows its enhancements and the source of the bonus', (
    tester,
  ) async {
    await openEnhancements(tester, enhancementRepo());

    expect(find.byKey(const Key('enhanced-item-it9')), findsOneWidget);
    expect(find.text('Hacha de ejemplo'), findsOneWidget);
    expect(find.textContaining('Damage 1d10'), findsOneWidget);
    await tapEnhancement(tester, find.byKey(const Key('stat-enhancement.it9.attack')));
    expect(find.text('Afilado (Hacha de ejemplo)'), findsOneWidget);
  });
  testWidgets('enhancing an item offers only weapons and armor and respects the requirements', (
    tester,
  ) async {
    final characters = enhancementRepo();
    await openEnhancements(tester, characters);

    await tapEnhancement(tester, find.byKey(const Key('item-enhance')));
    expect(find.byKey(const Key('enhance-item-it1')), findsOneWidget);
    expect(find.byKey(const Key('enhance-item-it2')), findsNothing);
    await tapEnhancement(tester, find.byKey(const Key('enhance-item-it1')));

    expect(find.byKey(const Key('enhancement-option-forja-ejemplo-reforzado')), findsNothing);
    final locked = tester.widget<CheckboxListTile>(
      find.byKey(const Key('enhancement-option-forja-ejemplo-ardiente')),
    );
    expect(locked.onChanged, isNull);
    await tapEnhancement(tester, find.byKey(const Key('enhancement-option-forja-ejemplo-afilado')));
    expect(find.text('1 of 1'), findsOneWidget);
    await tapEnhancement(tester, find.byKey(const Key('enhancement-save')));

    expect(characters.enhancementCalls.single.itemId, 'it1');
    expect(characters.enhancementCalls.single.options, ['forja-ejemplo-afilado']);
    expect(find.text('Enhancements of Longsword saved.'), findsOneWidget);
    expect(find.byKey(const Key('enhanced-item-it1')), findsOneWidget);
  });
  testWidgets('removing every enhancement of an item', (tester) async {
    final characters = enhancementRepo();
    await openEnhancements(tester, characters);

    await tapEnhancement(tester, find.byKey(const Key('enhanced-item-it9-edit')));
    await tapEnhancement(tester, find.byKey(const Key('enhancement-option-forja-ejemplo-afilado')));
    await tapEnhancement(tester, find.byKey(const Key('enhancement-save')));

    expect(characters.enhancementCalls.single.itemId, 'it9');
    expect(characters.enhancementCalls.single.options, isEmpty);
    expect(find.byKey(const Key('enhanced-item-it9')), findsNothing);
  });
  testWidgets('without the feature nothing can be enhanced; the grafts show their slot', (
    tester,
  ) async {
    await openEnhancements(tester, enhancementRepo(feature: false));

    expect(find.byKey(const Key('item-enhance')), findsNothing);
    expect(find.byKey(const Key('enhanced-item-it9-edit')), findsNothing);
    expect(find.byKey(const Key('graft-g1')), findsOneWidget);
    expect(find.text('Brazo de hierro · brazos · equipped'), findsOneWidget);
    expect(find.text('Brazo de cobre · brazos'), findsOneWidget);
  });
}
