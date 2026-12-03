import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/features/compendium/ui/compendium_page.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/ui/beast_page.dart';
import 'package:opentrpg_dnd5e/dnd5e_routes.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/catalog_fakes.dart';
import 'helpers/fakes.dart' show dnd5eSystemsOverride;
import 'helpers/motion.dart';

const _wolf = Beast(
  index: 'wolf',
  name: 'Wolf',
  size: 'Medium',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 13,
  hitPoints: 11,
  speeds: {'walk': 40},
  armorClassType: 'natural',
  hitDice: '2d8',
  hitPointsRoll: '2d8+2',
  abilities: {'str': 12, 'dex': 15, 'con': 12, 'int': 3, 'wis': 12, 'cha': 6},
  skills: {'perception': 3, 'stealth': 4},
  passivePerception: 13,
  traits: [BeastTrait(name: 'Pack Tactics', description: 'Advantage with allies nearby.')],
  actions: [
    BeastAction(
      name: 'Bite',
      description: 'Melee Weapon Attack: +4 to hit.',
      attackBonus: 4,
      damage: [BeastDamage(dice: '2d4+2', type: 'Piercing')],
      save: BeastSave(dc: 11, ability: 'str'),
    ),
  ],
);

const _crocodile = Beast(
  index: 'crocodile',
  name: 'Crocodile',
  challengeRating: 0.5,
  challengeRatingText: '1/2',
  speeds: {'walk': 20, 'swim': 20},
);

const _eagle = Beast(
  index: 'giant-eagle',
  name: 'Giant Eagle',
  challengeRating: 1,
  challengeRatingText: '1',
  speeds: {'walk': 10, 'fly': 80},
);

const _bear = Beast(
  index: 'brown-bear',
  name: 'Brown Bear',
  challengeRating: 1,
  challengeRatingText: '1',
  speeds: {'walk': 40, 'climb': 30},
);

FakeCatalogRepository _catalog() =>
    FakeCatalogRepository(beastList: const [_wolf, _crocodile, _bear, _eagle]);

Future<void> _pump(WidgetTester tester, Widget home, FakeCatalogRepository catalog) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: Dnd5eRoutes.beastDetail,
        builder: (_, state) => BeastPage(index: state.pathParameters['index']!),
      ),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        catalogRepositoryProvider.overrideWithValue(catalog),
        diceRandomProvider.overrideWithValue(SequenceRandom.always(5)),
        localPreferencesProvider.overrideWithValue(prefs),
        dnd5eSystemsOverride(),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: coreLocalizationsDelegates,
        builder: reducedMotionBuilder,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('beasts', () {
    tearDown(() => debugGlossaryLanguageOverride = null);
    testWidgets('in Spanish the compendium finds "lobo" and shows the SRD name dimmed', (
      tester,
    ) async {
      debugGlossaryLanguageOverride = 'es';
      await _pump(tester, const CompendiumPage(), _catalog());
      await tester.tap(find.byKey(const Key('tab-beasts')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('compendium-search')), 'lobo');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('beast-wolf')), findsOneWidget);
      expect(find.byKey(const Key('beast-brown-bear')), findsNothing);
      expect(find.text('Lobo', findRichText: true), findsOneWidget);
      expect(find.textContaining('Wolf', findRichText: true), findsWidgets);
    });

    testWidgets('the compendium lists the beasts and opens their sheet', (tester) async {
      await _pump(tester, const CompendiumPage(), _catalog());
      await tester.tap(find.byKey(const Key('tab-beasts')));
      await tester.pumpAndSettle();

      expect(find.text('Wolf'), findsOneWidget);
      expect(find.text('CR 1/4 · AC 13 · 11 HP · 40 ft'), findsOneWidget);
      expect(find.text('Giant Eagle'), findsOneWidget);

      await tester.tap(find.text('Wolf'));
      await tester.pumpAndSettle();
      expect(find.text('Armor class: 13 (natural armor)', findRichText: true), findsOneWidget);
      expect(find.text('Hit points: 11 (2d8+2)', findRichText: true), findsOneWidget);
      expect(find.text('Skills: Perception +3, Stealth +4', findRichText: true), findsOneWidget);
      expect(find.text('Pack Tactics'), findsOneWidget);
      expect(find.text('DC 11 Strength'), findsOneWidget);
    });

    testWidgets('the actions roll the attack and the damage', (tester) async {
      await _pump(tester, const BeastPage(index: 'wolf'), _catalog());

      await tester.tap(find.byKey(const Key('beast-attack-0')));
      await tester.pumpAndSettle();
      expect(find.text('9'), findsOneWidget);
      expect(find.text('Bite: attack'), findsOneWidget);
      await tester.tapAt(const Offset(400, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('beast-damage-0')));
      await tester.pumpAndSettle();
      expect(find.text('Bite: damage · Piercing'), findsOneWidget);
    });
  });
}
