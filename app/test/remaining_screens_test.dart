// Phase 43: the screens the redesign had not reviewed (shop, character wizard,
// compendium details, empty states, long bar titles, session badges and the
// inventory chips), at 400 dp with the bundled fonts, at 1.0 and 1.3x.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart'
    show ClassDetail, ClassLevel, Feature, ItemDetail, SpellDetail;
import 'package:opentrpg_dnd5e/catalog/domain/catalog_format.dart' show formatShortfallCp;
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/session_fakes.dart';

/// Loads the bundled faces instead of the square test font, so the widths
/// are the real ones.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

const _phone = Size(400, 860);
const _scales = [1.0, 1.3];

void _scale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

RenderParagraph _paragraph(WidgetTester tester, Finder finder) => tester.renderObject(
  find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first,
);

/// Filled buttons painted in the primary resin (tonal ones are not counted).
int _primaryFilled(WidgetTester tester) {
  var count = 0;
  for (final element in find.byType(FilledButton).evaluate()) {
    final primary = Theme.of(element).colorScheme.primary;
    final material = tester.widget<Material>(
      find.descendant(of: find.byWidget(element.widget), matching: find.byType(Material)).first,
    );
    if (material.color == primary) count++;
  }
  return count;
}

ShopItem _shopItem(String id, String name, String category, int price, {int? stock = 1}) =>
    ShopItem(
      id: id,
      templateId: 't-$id',
      priceCp: price,
      stock: stock,
      effective: dnd5eEffectiveItem(name: name, category: category),
    );

AppFakes _shopFakes({int money = 8735, List<Map<String, dynamic>>? characters}) {
  final inventory = FakeInventoryRepository(money: {'ch1': money, 'ch2': 100});
  return AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
    characters: FakeCharactersRepository(
      characters: characters ?? [makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active')],
    ),
    inventory: inventory,
    shops: FakeShopsRepository(
      inventory: inventory,
      shops: [
        Shop(
          id: 's1',
          name: 'La Forja de Brumahonda',
          description: 'Armas, armaduras y algún que otro capricho arcano.',
          isOpen: true,
          buybackPercent: 50,
          items: [
            _shopItem('longsword', 'Longsword', 'Weapon', 1500, stock: 4),
            _shopItem('rope', 'Rope, hempen (50 feet)', 'AdventuringGear', 100, stock: null),
            _shopItem('potion', 'Potion of Healing', 'Consumable', 5000, stock: 6),
            _shopItem('cloak', 'Cloak of Protection', 'MagicItem', 35000),
          ],
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  group('tienda', () {
    test('lo que falta se redondea hacia arriba a la unidad del precio', () {
      // 350 po with 87 po 3 pp 5 pc: 262 po 6 pp 5 pc → 263 po.
      expect(formatShortfallCp(26265, 35000), '263 po');
      // 2 po 5 pp: down to silver.
      expect(formatShortfallCp(137, 250), '1 po 4 pp');
      // 7 pc: exact.
      expect(formatShortfallCp(3, 7), '3 pc');
      // A price in gold never shows platinum.
      expect(formatShortfallCp(150000, 200000), '1500 po');
    });

    for (final scale in _scales) {
      testWidgets('a ${scale}x: el dinero arriba, comprar tonal y lo caro atenuado', (
        tester,
      ) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/campaigns/c1/shops/s1',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: _shopFakes(),
        );

        // Mundane gear in Spanish; a magic item keeps its SRD name.
        expect(find.text('Cuerda de cáñamo (50 pies)'), findsOneWidget);
        expect(find.text('Espada larga'), findsOneWidget);
        expect(find.text('Cloak of Protection'), findsOneWidget);

        // The header with the buyer's money, before any purchase.
        expect(find.text('Tienes 8 ppt 7 po 3 pp 5 pc'), findsOneWidget);
        final header = tester.getRect(find.byKey(const Key('shop-money-header')));
        // It stays put when the list scrolls.
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byKey(const Key('shop-money-header'))), header);

        // No row has a primary filled button: "Comprar" is tonal.
        expect(find.byKey(const Key('shop-buy-longsword')), findsOneWidget);
        expect(_primaryFilled(tester), lessThanOrEqualTo(1));
        expect(_primaryFilled(tester), 0);

        // The price goes in tabular figures.
        final info = tester.widget<Text>(find.byKey(const Key('shop-item-info-longsword')));
        final price = (info.textSpan! as TextSpan).children!.first as TextSpan;
        expect(price.text, '15 po');
        expect(price.style!.fontFeatures, contains(const FontFeature.tabularFigures()));

        // What the buyer cannot pay for is dimmed, with the reason, and kept.
        expect(find.byKey(const Key('shop-item-cloak')), findsOneWidget);
        // What is missing, in the unit of the price and rounded up (262 po
        // 6 pp 5 pc → 263 po), in tabular figures and in bone-muted.
        final short = find.byKey(const Key('shop-item-short-cloak'));
        expect(tester.widget<Text>(short).textSpan!.toPlainText(), 'Te faltan 263\u00A0po');
        final shortText = tester.widget<Text>(short);
        final amount = (shortText.textSpan! as TextSpan).children![1] as TextSpan;
        expect(amount.style!.fontFeatures, contains(const FontFeature.tabularFigures()));
        final shortContext = tester.element(short);
        expect(shortText.style!.color, shortContext.tokens.boneMuted);
        expect(
          shortText.style!.fontSize,
          Theme.of(shortContext).textTheme.bodySmall!.fontSize,
        );
        expect(
          find.ancestor(
            of: find.byKey(const Key('shop-item-info-cloak')),
            matching: find.byType(Opacity),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('shop-item-short-potion')), findsNothing);
        expect(
          find.ancestor(
            of: find.byKey(const Key('shop-item-info-potion')),
            matching: find.byType(Opacity),
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('con dos personajes dice con cuál compras', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/shops/s1',
        size: _phone,
        fakes: _shopFakes(
          characters: [
            makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active'),
            makeCharacterJson(id: 'ch2', name: 'Isolda', status: 'Active'),
          ],
        ),
      );
      expect(find.text('Tienes 8 ppt 7 po 3 pp 5 pc'), findsOneWidget);
      expect(find.text('Compras con '), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('shop-buyer')),
          matching: find.text('Brenna Alzafuego'),
        ),
        findsOneWidget,
      );
      // The picker is a control of 48 dp, and nothing overflows at 1.0x.
      expect(tester.getSize(find.byKey(const Key('shop-buyer'))).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  });

  group('detalle del compendio', () {
    const fireball = SpellDetail(
      index: 'fireball',
      name: 'Fireball',
      level: 3,
      school: 'Evocation',
      castingTime: '1 action',
      range: '150 feet',
      components: ['V', 'S', 'M'],
      material: 'A tiny ball of bat guano and sulfur',
      duration: 'Instantaneous',
      classes: ['Sorcerer', 'Wizard'],
      dcAbility: 'dex',
      description: ['A bright streak flashes from your pointing finger.'],
    );
    final wizard = ClassDetail(
      index: 'wizard',
      name: 'Wizard',
      hitDie: 6,
      isSpellcaster: true,
      spellcastingAbility: 'int',
      savingThrows: const ['int', 'wis'],
      proficiencies: const [
        'Daggers',
        'Darts',
        'Slings',
        'Quarterstaffs',
        'Crossbows, light',
        'Shields',
        'Silver Gauntlets',
      ],
      levels: [
        for (var level = 1; level <= 5; level++)
          ClassLevel(
            level: level,
            profBonus: level < 5 ? 2 : 3,
            cantripsKnown: 3,
            spellSlots: [2, level > 2 ? 2 : 0, level > 4 ? 2 : 0, 0, 0, 0, 0, 0, 0],
            features: [
              if (level == 1)
                const Feature(index: 'arcane-recovery', name: 'Arcane Recovery', level: 1),
            ],
          ),
      ],
    );
    const cloak = ItemDetail(
      id: 'cloak-of-protection',
      index: 'cloak-of-protection',
      name: 'Cloak of Protection',
      category: 'MagicItem',
      subcategory: 'Wondrous Item',
      rarity: 'Uncommon',
      requiresAttunement: true,
      weightLb: 1,
      description: ['You gain a +1 bonus to AC and saving throws while you wear this cloak.'],
    );
    AppFakes compendium() => AppFakes(
      catalog: FakeCatalogRepository(
        spellDetails: const {'fireball': fireball},
        classDetails: {'wizard': wizard},
        classList: [wizard],
        itemDetails: const {'cloak-of-protection': cloak},
      ),
    );

    String factValue(WidgetTester tester, String label) => tester
        .widgetList<Text>(
          find.descendant(of: find.byKey(Key('fact-$label')), matching: find.byType(Text)),
        )
        .last
        .data!;

    for (final scale in _scales) {
      testWidgets('a ${scale}x el hechizo da sus datos en rejilla y en español', (tester) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/compendium/spells/fireball',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: compendium(),
        );
        expect(find.byKey(const Key('fact-grid')), findsOneWidget);
        expect(factValue(tester, 'Tiempo de lanzamiento'), '1 acción');
        expect(factValue(tester, 'Alcance'), '150 pies');
        expect(factValue(tester, 'Duración'), 'Instantánea');
        // Two cells per row: the casting time and the range share a row.
        expect(
          tester.getTopLeft(find.byKey(const Key('fact-Alcance'))).dy,
          tester.getTopLeft(find.byKey(const Key('fact-Tiempo de lanzamiento'))).dy,
        );
        // A value takes two lines of its cell at most; a longer one takes the
        // whole row.
        final cell = tester.getSize(find.byKey(const Key('fact-Alcance'))).width;
        for (final label in ['Tiempo de lanzamiento', 'Duración', 'Salvación', 'Componentes']) {
          final fact = find.byKey(Key('fact-$label'));
          final value = _paragraph(
            tester,
            find.descendant(of: fact, matching: find.byType(Text)).last,
          );
          final line = value.getFullHeightForCaret(const TextPosition(offset: 0));
          if (tester.getSize(fact).width <= cell + 1) {
            expect(value.size.height, lessThan(line * 2.5), reason: '$label: más de dos líneas');
          }
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('a ${scale}x la tabla de niveles se desplaza y lo indica', (tester) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/compendium/classes/wizard',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: compendium(),
        );
        // The proficiencies in Spanish; an unknown one, as given.
        expect(
          factValue(tester, 'Competencias'),
          'Dagas, dardos, hondas, bastones, ballestas ligeras, escudos, Silver Gauntlets',
        );
        final table = find.byKey(const Key('class-level-table'));
        await tester.ensureVisible(table);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('scroll-hint-end')), findsOneWidget);
        expect(find.byKey(const Key('scroll-hint-start')), findsNothing);

        final scrollable = find.descendant(
          of: table,
          matching: find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
          ),
        );
        final position = tester.state<ScrollableState>(scrollable).position;
        expect(position.maxScrollExtent, greaterThan(0));
        await tester.drag(table, const Offset(-2000, 0));
        await tester.pumpAndSettle();
        expect(position.pixels, position.maxScrollExtent);
        expect(find.byKey(const Key('scroll-hint-start')), findsOneWidget);
        expect(find.byKey(const Key('scroll-hint-end')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a ${scale}x el objeto traduce su tipo y no muestra lo que no tiene', (
        tester,
      ) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/compendium/items/cloak-of-protection',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: compendium(),
        );
        expect(find.text('Objeto maravilloso'), findsOneWidget);
        expect(find.textContaining('Wondrous'), findsNothing);
        expect(factValue(tester, 'Rareza'), 'Poco común');
        expect(factValue(tester, 'Peso'), '1 lb');
        // No price: no "Coste: —".
        expect(find.byKey(const Key('fact-Coste')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('estados vacíos', () {
    for (final scale in _scales) {
      testWidgets('a ${scale}x Inicio sin campañas explica qué hacer y ofrece las acciones', (
        tester,
      ) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: AppFakes(campaigns: FakeCampaignsRepository(campaigns: [])),
        );
        final empty = find.byKey(const Key('campaigns-empty'));
        expect(empty, findsOneWidget);
        expect(find.text('Aún no tienes campañas'), findsOneWidget);
        expect(find.textContaining('Si tu DM te invita, la verás aquí.'), findsOneWidget);
        expect(
          find.descendant(of: empty, matching: find.byKey(const Key('campaigns-new'))),
          findsOneWidget,
        );
        expect(
          find.descendant(of: empty, matching: find.byKey(const Key('campaigns-empty-import'))),
          findsOneWidget,
        );
        expect(find.text('Importar campaña'), findsOneWidget);
        // The actions are in the empty state: no floating button repeats them.
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(_primaryFilled(tester), 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a ${scale}x el inventario vacío dice cómo llenarlo y lleva la acción', (
        tester,
      ) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/characters/ch1',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: _shopFakes(),
        );
        await openDetailTab(tester, 'tab-inventory');
        final empty = find.byKey(const Key('inventory-empty'));
        expect(empty, findsOneWidget);
        expect(find.text('La mochila está vacía'), findsOneWidget);
        expect(
          find.descendant(of: empty, matching: find.byKey(const Key('inventory-add'))),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('títulos largos de la barra', () {
    /// The title paragraph fits: at most two lines, nothing cut, inside the bar.
    void expectWholeTitle(WidgetTester tester, Key key) {
      final title = _paragraph(tester, find.byKey(key));
      if (tester.widget<Text>(find.byKey(key)).maxLines == 2) {
        expect(title.didExceedMaxLines, isFalse, reason: 'el título se recorta');
      } else {
        // On one line it has to fit whole.
        expect(
          title.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(title.size.width + 1),
          reason: 'el título se recorta en una línea',
        );
      }
      final line = title.getFullHeightForCaret(const TextPosition(offset: 0));
      expect(title.size.height, lessThan(line * 2.5), reason: 'más de dos líneas');
      expect(
        tester.getRect(find.byKey(key)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
      );
    }

    for (final scale in _scales) {
      testWidgets('a ${scale}x "Subir de nivel · <nombre>" pasa a dos líneas', (tester) async {
        _scale(tester, scale);
        final characters = FakeCharactersRepository(
          characters: [
            makeCharacterJson(
              name: 'Brenna Alzafuego',
              status: 'Active',
              pendingLevelUpTo: 3,
              classes: [
                {'classIndex': 'fighter', 'className': 'Fighter', 'level': 2},
              ],
            )..['choices'] = const <Object>[],
          ],
        );
        characters.levelUpPlans[''] = {
          'characterId': 'ch1',
          'currentLevel': 2,
          'targetLevel': 3,
          'classIndex': 'fighter',
          'classLevel': 3,
          'hitDie': 10,
          'conModifier': 2,
          'classes': [
            {
              'classIndex': 'fighter',
              'name': 'Fighter',
              'allowed': true,
              'reason': null,
              'hitDie': 10,
              'isNew': false,
              'currentLevel': 2,
              'subclassIndex': null,
            },
          ],
          'automaticFeatures': <Object>[],
          'choices': <Object>[],
          'spellcasting': null,
        };
        await pumpRealApp(
          tester,
          location: '/characters/ch1/level-up',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: AppFakes(
            campaigns: FakeCampaignsRepository(
              campaigns: [makeCampaign(myRole: CampaignRole.player)],
            ),
            characters: characters,
          ),
        );
        expect(find.text('Subir de nivel · Brenna Alzafuego'), findsOneWidget);
        expectWholeTitle(tester, const Key('levelup-title'));
        expect(tester.takeException(), isNull);
      });

      testWidgets('a ${scale}x el nombre de la tienda pasa a dos líneas', (tester) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/campaigns/c1/shops/s1',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: _shopFakes(),
        );
        expect(find.text('La Forja de Brumahonda'), findsOneWidget);
        expectWholeTitle(tester, const Key('shop-title'));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('sesiones', () {
    for (final dark in [true, false]) {
      testWidgets(
        'la insignia "Hecha" es neutra, sin dorado ni marrón (${dark ? 'oscuro' : 'claro'})',
        (tester) async {
          final theme = dark ? AppTheme.dark() : AppTheme.light();
          await pumpRealApp(
            tester,
            location: '/campaigns/c1/general/sessions',
            size: _phone,
            theme: theme,
            fakes: AppFakes(
              campaigns: FakeCampaignsRepository(
                campaigns: [makeCampaign(myRole: CampaignRole.player)],
              ),
              sessions: FakeSessionsRepository(
                sessions: [
                  makeSession(
                    id: 's10',
                    number: 10,
                    title: 'Las campanas bajo el agua',
                    status: SessionStatus.done,
                    startsAt: DateTime.utc(2026, 9, 19, 16),
                  ),
                ],
              ),
            ),
          );
          final badge = find.byKey(const Key('session-status-done')).first;
          await tester.ensureVisible(badge);
          await tester.pumpAndSettle();
          final tokens = tester.element(badge).tokens;
          final decoration = tester.widget<Container>(badge).decoration! as BoxDecoration;
          expect(decoration.color, tokens.stoneRaised);
          expect(
            decoration.color,
            isNot(Theme.of(tester.element(badge)).colorScheme.secondaryContainer),
          );
          final label = tester.widget<Text>(
            find.descendant(of: badge, matching: find.text('Hecha')),
          );
          expect(label.style!.color, tokens.boneMuted);
          expect(label.style!.color, isNot(tokens.oldGold));
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('inventario', () {
    for (final scale in _scales) {
      testWidgets('a ${scale}x "Sintonizado" no baja de línea solo', (tester) async {
        _scale(tester, scale);
        final inventory = FakeInventoryRepository(
          items: {
            'ch1': [
              makeCharacterItem(
                id: 'cloak',
                templateId: 't-cloak',
                equipped: true,
                attuned: true,
                effective: dnd5eEffectiveItem(
                  name: 'Cloak of Protection',
                  category: 'MagicItem',
                  rarity: 'Uncommon',
                  requiresAttunement: true,
                ),
              ),
            ],
          },
          money: {'ch1': 8735},
        );
        await pumpRealApp(
          tester,
          location: '/characters/ch1',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: AppFakes(
            campaigns: FakeCampaignsRepository(
              campaigns: [makeCampaign(myRole: CampaignRole.player)],
            ),
            characters: FakeCharactersRepository(
              characters: [makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active')],
            ),
            inventory: inventory,
          ),
        );
        await openDetailTab(tester, 'tab-inventory');
        final row = find.byKey(const Key('inv-item-cloak'));
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        final equipped = tester.getRect(find.descendant(of: row, matching: find.text('Equipado')));
        final attuned = tester.getRect(
          find.descendant(of: row, matching: find.text('Sintonizado')),
        );
        // Both chips share a line: "Sintonizado" never drops alone.
        expect(attuned.center.dy, closeTo(equipped.center.dy, 1));
        expect(attuned.left, greaterThan(equipped.right));
        // The quantity is a figure: Atkinson with tabular figures, not Cinzel.
        final qty = tester.widget<Text>(find.byKey(const Key('inv-qty-cloak')));
        expect(qty.data, '×1');
        final style = _paragraph(tester, find.byKey(const Key('inv-qty-cloak'))).text.style!;
        expect(style.fontFamily, isNot(contains('Cinzel')));
        expect(style.fontFamily, contains('Atkinson'));
        expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
