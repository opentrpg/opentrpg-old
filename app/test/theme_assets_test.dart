import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/home.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_controllers.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/fakes.dart' show dnd5eSystemsOverride;
import 'helpers/theme_helpers.dart';

void main() {
  group('texturas', () {
    test('the grain is deterministic and cached', () {
      final a = GrainPainter(color: Colors.white, seed: 3);
      final b = GrainPainter(color: Colors.black, seed: 3);
      final c = GrainPainter(color: Colors.white, seed: 4);
      expect(identical(a.points, b.points), isTrue);
      expect(a.points, isNot(equals(c.points)));
      expect(a.points.length, (128 * 128 * 0.012).round() * 2);
      expect(a.shouldRepaint(GrainPainter(color: Colors.white, seed: 3)), isFalse);
      expect(a.shouldRepaint(c), isTrue);
    });

    for (final entry in {'claro': AppTheme.light(), 'oscuro': AppTheme.dark()}.entries) {
      testWidgets('GrainBackground paints in the ${entry.key} theme', (tester) async {
        await tester.pumpWidget(
          themed(entry.value, const GrainBackground(child: SizedBox.expand())),
        );
        expect(tester.takeException(), isNull);
        final box = tester.widget<ColoredBox>(
          find.descendant(of: find.byType(GrainBackground), matching: find.byType(ColoredBox)),
        );
        expect(box.color, entry.value.extension<AppTokens>()!.obsidian);
      });
    }
  });

  group('AppIcon', () {
    testWidgets('renders the bundled SVG', (tester) async {
      await tester.pumpWidget(themed(AppTheme.light(), const AppIcon(AppIcons.dice, size: 32)));
      await tester.pumpAndSettle();

      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
      expect(tester.getSize(find.byType(AppIcon)), const Size(32, 32));
    });

    testWidgets('tints with the colour or the IconTheme', (tester) async {
      await tester.pumpWidget(
        themed(
          AppTheme.light(),
          const IconTheme(
            data: IconThemeData(color: Colors.green),
            child: Column(
              children: [
                AppIcon(AppIcons.wizard),
                AppIcon(AppIcons.sword, color: Colors.blue),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final pictures = tester.widgetList<SvgPicture>(find.byType(SvgPicture)).toList();
      expect(pictures[0].colorFilter, const ColorFilter.mode(Colors.green, BlendMode.srcIn));
      expect(pictures[1].colorFilter, const ColorFilter.mode(Colors.blue, BlendMode.srcIn));
    });

    test('the set has every glyph of the contract', () {
      const required = [
        'barbarian', 'bard', 'cleric', 'druid', 'fighter', 'monk', 'paladin', 'ranger', //
        'rogue', 'sorcerer', 'warlock', 'wizard', 'dice', 'heart', 'shield', 'sword', 'bow',
        'staff', 'flame', 'bolt', 'moon', 'campfire', 'sun', 'scroll', 'book', 'quill', 'map',
        'compass', 'crown', 'hood', 'envelope', 'treasure', 'backpack', 'coins', 'calendar',
        'anvil', 'potion', 'skull', 'eye', 'chains', 'sparkles', 'seal', 'rune', 'levelUp',
        'drop', 'splash', 'gear', 'users', 'anchor', 'clock',
        'castle', 'spellbook',
      ];
      expect(AppIcons.values.map((icon) => icon.name), containsAll(required));
      for (final icon in AppIcons.values) {
        expect(icon.file, icon.name);
      }
    });

    testWidgets('every AppIcons value has its own stroke-only 24x24 SVG', (tester) async {
      for (final icon in AppIcons.values) {
        final svg = await rootBundle.loadString(icon.assetPath);
        expect(svg, contains('viewBox="0 0 24 24"'), reason: icon.assetPath);
        expect(svg, contains('fill="none"'), reason: icon.assetPath);
        expect(svg, contains('stroke="currentColor"'), reason: icon.assetPath);
        expect(svg, contains('stroke-width="2"'), reason: icon.assetPath);
        expect(svg, isNot(contains('game-icons')), reason: icon.assetPath);
        expect(svg.length, lessThan(1024), reason: icon.assetPath);
      }
      expect(AppIcons.values.length, greaterThanOrEqualTo(52));
    });

    testWidgets('every icon renders at 20 px without errors', (tester) async {
      await tester.pumpWidget(
        themed(
          AppTheme.dark(),
          Wrap(children: [for (final icon in AppIcons.values) AppIcon(icon, size: 20)]),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(SvgPicture), findsNWidgets(AppIcons.values.length));
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('the attribution file declares the icons as original work', (tester) async {
      final text = await rootBundle.loadString('assets/icons/ATTRIBUTION.md');
      expect(text, contains('original work of this project'));
      expect(text, isNot(contains('game-icons')));
    });
  });

  testWidgets('the attributions screen cites only the SRD and the typefaces', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dnd5eSystemsOverride(),
          attributionProvider.overrideWith(
            (ref) async => const Attribution(
              ruleset: 'SRD 5.1',
              license: 'CC-BY-4.0',
              text: 'Texto SRD de prueba.',
            ),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const AttributionPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Attributions'), findsOneWidget);
    expect(find.text('Texto SRD de prueba.'), findsOneWidget);
    expect(find.byKey(const Key('attributions-icons')), findsNothing);
    expect(find.textContaining('game-icons'), findsNothing);
    expect(find.byKey(const Key('attributions-fonts')), findsOneWidget);
    expect(find.textContaining('Almendra, Cinzel, IM Fell English, Source Sans 3'), findsOneWidget);

    for (final key in [
      'attributions-license-almendra',
      'attributions-license-source-sans',
      'attributions-license-cinzel',
      'attributions-license-im-fell-english',
      'attributions-license-atkinson',
      'attributions-license-lora',
    ]) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('SIL Open Font License', findRichText: true), findsWidgets);
  });
}
