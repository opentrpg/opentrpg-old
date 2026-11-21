import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/glitter_burst.dart';
import 'package:opentrpg_core/core/motion/motion_settings.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_rows.dart';
import 'package:opentrpg_dnd5e/ui/action_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dice_test.dart' show SequenceRandom;
import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

/// Opens the combat view of `ch1` (a level 3 human Fighter with 20 / 28 hit
/// points and 3 temporary ones) as its player, at [size] and [scale].
Future<FakeCharactersRepository> _pump(
  WidgetTester tester, {
  Size size = const Size(400, 860),
  double scale = 1,
  ThemeData? theme,
}) async {
  SharedPreferences.setMockInitialValues({'character.ch1.tab': 'combat'});
  final prefs = await SharedPreferences.getInstance();
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final characters = FakeCharactersRepository(
    characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
  );
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    size: size,
    theme: theme,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: characters,
    ),
    overrides: [localPreferencesProvider.overrideWithValue(prefs)],
  );
  return characters;
}

/// Loads the bundled faces of the theme (Atkinson Hyperlegible Next and
/// Cinzel) instead of the square test font.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

/// Whether the text [finder] is laid out in full: not cut to fewer lines nor
/// narrower than its own width.
bool _fullyShown(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true),
  );
  return !paragraph.didExceedMaxLines &&
      paragraph.size.width + 0.5 >= paragraph.getMaxIntrinsicWidth(double.infinity);
}

void main() {
  group('banda de vida', () {
    testWidgets('Daño y Curar llevan etiqueta y cambian los PG', (tester) async {
      final repo = await _pump(tester);
      expect(
        find.descendant(of: find.byKey(const Key('hp-minus')), matching: find.text('Daño')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(const Key('hp-plus')), matching: find.text('Curar')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Cantidad'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('hp-amount')), '5');
      await tester.tap(find.byKey(const Key('hp-minus')));
      await tester.pumpAndSettle();
      // The temporary hit points go first.
      expect(repo.damageCalls, [5]);
      expect(find.text('18 / 28'), findsOneWidget);
      expect(find.text('+ temp'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('hp-amount')), '4');
      await tester.tap(find.byKey(const Key('hp-plus')));
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.hitPointsCurrent, 22);
      expect(find.text('22 / 28'), findsOneWidget);
    });

    testWidgets('los temporales van en la línea de los PG y la barra ocupa todo el ancho', (
      tester,
    ) async {
      await _pump(tester);
      Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
      expect(find.text('+3 temp'), findsOneWidget);
      expect(find.text('PG temporales: 3'), findsNothing);
      final hp = rect('combat-hp');
      final temp = rect('temp-hp');
      expect(temp.left >= hp.right, isTrue);
      expect((hp.center.dy - temp.center.dy).abs(), lessThan(8));
      // The bar spans the band under the figures, filled with resin as far
      // as the hit points go (20 of 28).
      final band = rect('combat-status');
      final bar = rect('hp-bar');
      expect(bar.top >= hp.bottom, isTrue);
      expect(bar.width, greaterThan(band.width - 40));
      expect(rect('hp-bar-fill').width / bar.width, closeTo(20 / 28, 0.01));
      expect(
        find.descendant(of: find.byKey(const Key('hp-bar')), matching: find.byType(ResinSurface)),
        findsOneWidget,
      );
      expect(rect('hp-minus').top >= bar.bottom, isTrue);
      // Then the states with "+ Estado".
      expect(find.text('Sin estados'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const Key('states-add')), matching: find.text('Estado')),
        findsOneWidget,
      );
    });

    testWidgets('sin temporales se ve un "+ temp" discreto que los añade', (tester) async {
      SharedPreferences.setMockInitialValues({'character.ch1.tab': 'combat'});
      final prefs = await SharedPreferences.getInstance();
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(status: 'Active', temporaryHitPoints: 0, combat: makeCombatJson()),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        size: const Size(400, 860),
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
          characters: repo,
        ),
        overrides: [localPreferencesProvider.overrideWithValue(prefs)],
      );
      expect(find.text('+0 temp'), findsNothing);
      final add = find.byKey(const Key('temp-hp-add'));
      final text = tester.widget<Text>(add);
      expect(text.data, '+ temp');
      final theme = Theme.of(tester.element(add));
      expect(text.style?.color, theme.extension<AppTokens>()!.boneMuted);
      expect(text.style?.fontSize, theme.textTheme.labelLarge?.fontSize);
      expect(find.bySemanticsLabel('Añadir PG temporales'), findsOneWidget);
      expect(find.byTooltip('Añadir PG temporales'), findsOneWidget);

      await tester.tap(find.byKey(const Key('temp-hp')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('number-field')), '4');
      await tester.tap(find.byKey(const Key('number-confirm')));
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.temporaryHitPoints, 4);
      expect(find.text('+4 temp'), findsOneWidget);
    });

    testWidgets('a 1.3x en 400 dp nada se desborda ni se corta', (tester) async {
      // The real faces: the test font draws every glyph as a wide square.
      await tester.runAsync(_loadFonts);
      await _pump(tester, scale: 1.3, theme: AppTheme.dark());
      expect(tester.takeException(), isNull);
      for (final label in ['Daño', 'Curar', 'Estado', 'Sin estados', '+3 temp', '20 / 28']) {
        final text = find.descendant(
          of: find.byKey(const Key('combat-status')),
          matching: find.text(label),
        );
        expect(_fullyShown(tester, text), isTrue, reason: label);
      }
      // The tabs scroll sideways instead of cutting their text.
      for (final section in ['actions', 'spells', 'resources', 'status', 'more']) {
        final tab = find.descendant(
          of: find.byKey(Key('combat-tab-$section')),
          matching: find.byType(Text),
        );
        expect(_fullyShown(tester, tab), isTrue, reason: section);
      }
      for (final key in ['hp-minus', 'hp-plus', 'states-add', 'temp-hp']) {
        expect(tester.getSize(find.byKey(Key(key))).height, greaterThanOrEqualTo(48), reason: key);
      }
    });
  });

  group('tarjetas y cabecera', () {
    testWidgets('a 1.3x en 400 dp el chip "Acción adicional" se ve completo', (tester) async {
      await tester.runAsync(_loadFonts);
      await _pump(tester, scale: 1.3, theme: AppTheme.dark());
      final chip = find.byKey(const Key('action-kind-bonusAction')).first;
      await tester.scrollUntilVisible(chip, 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final label = find.descendant(of: chip, matching: find.text('Acción adicional'));
      expect(label, findsOneWidget);
      expect(_fullyShown(tester, label), isTrue);
    });

    testWidgets('con letra grande o poco ancho la acción baja a la fila de botones', (
      tester,
    ) async {
      Future<void> pumpRow(double scale, double width) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: width,
                  child: CombatActionRow(
                    title: 'Segundo aliento',
                    actionKind: ActionKind.bonusAction,
                    action: FilledButton.tonal(
                      key: const Key('row-action'),
                      onPressed: () {},
                      child: const Text('Usar'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
      await pumpRow(1, 340);
      expect(
        (rect('row-action').center.dy - rect('action-kind-bonusAction').center.dy).abs(),
        lessThan(24),
      );
      await pumpRow(1.3, 340);
      expect(rect('row-action').top, greaterThan(rect('action-kind-bonusAction').bottom));
      await pumpRow(1, 180);
      expect(rect('row-action').top, greaterThan(rect('action-kind-bonusAction').bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('la tarjeta de ataque tiene un único botón relleno', (tester) async {
      await _pump(tester);
      final card = find.byKey(const Key('attack-0'));
      final buttons = find.descendant(of: card, matching: find.byType(FilledButton));
      expect(buttons, findsNWidgets(2));
      final primary = Theme.of(tester.element(card)).colorScheme.primary;
      Color fill(Finder button) => tester
          .widget<Material>(find.descendant(of: button, matching: find.byType(Material)).first)
          .color!;
      final filled = [
        for (var i = 0; i < 2; i++)
          if (fill(buttons.at(i)) == primary) i,
      ];
      expect(filled, hasLength(1));
      expect(
        find.descendant(of: buttons.at(filled.single), matching: find.text('Tirar ataque')),
        findsOneWidget,
      );
      // The variants are outlined toggles.
      expect(find.byKey(const Key('attack-versatile-0')), findsOneWidget);
      expect(tester.widget<FilterChip>(find.byKey(const Key('attack-crit-0'))).selected, isFalse);
    });

    testWidgets('la tarjeta de un arma versátil no pasa de 260 dp a 1.0 en 400 dp', (tester) async {
      await tester.runAsync(_loadFonts);
      await _pump(tester, theme: AppTheme.dark());
      final card = find.byKey(const Key('attack-0'));
      await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      final group = find.descendant(
        of: find.byKey(const Key('combat-attacks')),
        matching: find.byType(RuneCard),
      );
      expect(tester.getSize(group.first).height, lessThanOrEqualTo(260));
      // [Dos manos] [Crítico] [Tirar daño] on one line, aligned to the end.
      final tops = {
        for (final k in ['attack-versatile-0', 'attack-crit-0', 'attack-damage-0'])
          tester.getRect(find.byKey(Key(k))).top,
      };
      expect(tops, hasLength(1));
      expect(
        tester.getRect(find.byKey(const Key('attack-damage-0'))).right,
        closeTo(tester.getRect(card).right, 0.5),
      );
    });

    testWidgets('el subtítulo usa los nombres en español de la clase y la raza', (tester) async {
      await _pump(tester);
      expect(find.text('Guerrero (nivel 3)'), findsOneWidget);
      final subtitle = tester.widget<Text>(find.byKey(const Key('character-compact-subtitle')));
      expect(subtitle.data, 'Guerrero 3 · Humano');
      expect(find.textContaining('Fighter'), findsNothing);
      expect(find.text('Human'), findsNothing);
    });

    testWidgets('Detalle no repite el nombre y el retrato lleva un aro de resina', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('tab-detail')));
      await tester.pumpAndSettle();
      // Only the app bar shows the name.
      expect(find.text('Thorin'), findsOneWidget);
      expect(find.byKey(const Key('character-avatar-ring')), findsOneWidget);
      expect(find.byKey(const Key('character-status')), findsOneWidget);
      expect(find.byKey(const Key('character-edit')), findsOneWidget);
    });

    testWidgets('el botón de dados es un dado de resina sin sombra', (tester) async {
      await _pump(tester);
      final fab = find.byKey(const Key('dice-fab'));
      expect(find.descendant(of: fab, matching: find.byType(ResinSurface)), findsOneWidget);
      expect(tester.widget<FloatingActionButton>(fab).elevation, 0);
    });
  });

  group('destello del 20 natural', () {
    Future<void> pumpResult(WidgetTester tester, int face, {required bool reduced}) async {
      final result = DiceExpression.parse('1d20+5').roll(SequenceRandom.always(face));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: MotionScope(
            reduced: reduced,
            child: Scaffold(
              body: DiceResultView(result: result, kind: RollKind.attack),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    final glitter = find.byKey(const Key('dice-natural-20-glitter'));

    testWidgets('un 20 natural destella una vez en menos de 600 ms', (tester) async {
      await pumpResult(tester, 20, reduced: false);
      expect(glitter, findsOneWidget);
      final state = tester.state<GlitterBurstState>(glitter);
      expect(state.animating, isTrue);
      expect(GlitterBurst.duration, lessThan(const Duration(milliseconds: 600)));
      await tester.pump(const Duration(milliseconds: 600));
      expect(state.animating, isFalse);
      // It does not play again on a rebuild.
      await tester.pump(const Duration(milliseconds: 100));
      expect(state.animating, isFalse);
    });

    testWidgets('con movimiento reducido aparece estático', (tester) async {
      await pumpResult(tester, 20, reduced: true);
      final state = tester.state<GlitterBurstState>(glitter);
      expect(state.animating, isFalse);
      expect(state.still, isTrue);
    });

    for (final reduced in [false, true]) {
      testWidgets(
        'los destellos no pisan la etiqueta, en la fuente de texto${reduced ? ' (reducido)' : ''}',
        (tester) async {
          await pumpResult(tester, 20, reduced: reduced);
          await tester.pump(const Duration(milliseconds: 200));
          // The flakes are clipped to the box of the figure, which stays
          // clear of the label below.
          final clip = find.byKey(const Key('dice-natural-20-clip'));
          expect(find.descendant(of: clip, matching: glitter), findsOneWidget);
          final label = find.byKey(const Key('dice-natural'));
          expect(tester.getRect(clip).overlaps(tester.getRect(label)), isFalse);
          final style = tester.widget<Text>(label).style!;
          final theme = AppTheme.dark().textTheme;
          expect(style.fontFamily, isNot('Cinzel'));
          expect(style.fontFamily, theme.labelLarge!.fontFamily);
          expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
        },
      );
    }

    testWidgets('otra tirada no destella', (tester) async {
      await pumpResult(tester, 19, reduced: false);
      expect(glitter, findsNothing);
    });
  });

  group('descripciones largas', () {
    testWidgets(
      'un rasgo de 2.000 caracteres no agranda la tarjeta y "Ver más" lo muestra entero',
      (tester) async {
        // Fictitious text, repeated until it reaches 2,000 characters.
        final long = List.filled(
          60,
          'Frase ficticia de ejemplo para el rasgo.',
        ).join(' ').substring(0, 2000);
        tester.view.physicalSize = const Size(400, 860);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  CombatGroup(
                    key: const Key('long-group'),
                    title: 'Rasgos',
                    children: [
                      CombatActionRow(
                        title: 'Rasgo de ejemplo',
                        cost: '1 / 1',
                        subtitle: long,
                        subtitleKey: const Key('long-feature'),
                        action: FilledButton.tonal(
                          key: const Key('long-use'),
                          onPressed: () {},
                          child: const Text('Usar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        final card = find.descendant(
          of: find.byKey(const Key('long-group')),
          matching: find.byType(RuneCard),
        );
        expect(tester.getSize(card).height, lessThan(260));
        final text = tester.widget<Text>(find.byKey(const Key('long-feature')));
        expect(text.maxLines, 3);
        expect(text.overflow, TextOverflow.ellipsis);
        // The button and the uses stay in view.
        expect(tester.getRect(find.byKey(const Key('long-use'))).bottom, lessThan(860));
        expect(find.text('1 / 1'), findsOneWidget);

        final more = find.byKey(const Key('long-feature-more'));
        expect(tester.getSize(more).height, greaterThanOrEqualTo(48));
        await tester.tap(more);
        await tester.pumpAndSettle();
        final sheet = find.byKey(const Key('rules-text-sheet'));
        expect(sheet, findsOneWidget);
        expect(find.descendant(of: sheet, matching: find.text('Rasgo de ejemplo')), findsOneWidget);
        expect(find.descendant(of: sheet, matching: find.byType(SelectableText)), findsOneWidget);
        expect(tester.widget<SelectableText>(find.byType(SelectableText)).data, long);
      },
    );

    testWidgets('una descripción corta no ofrece "Ver más"', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CombatActionRow(
              title: 'Rasgo breve',
              subtitle: 'Una línea.',
              subtitleKey: Key('short-feature'),
            ),
          ),
        ),
      );
      expect(find.text('Una línea.'), findsOneWidget);
      expect(find.byKey(const Key('short-feature-more')), findsNothing);
    });
  });
}
