import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

String _es(GlossaryGroup group, String name, {String? index, bool capitalize = false}) =>
    localizedTerm(group, name, index: index, capitalize: capitalize, language: 'es');

void main() {
  group('consulta', () {
    test('no gaps: an unknown index returns the original', () {
      expect(_es(GlossaryGroup.items, 'Vorpal Blade', index: 'vorpal-blade'), 'Vorpal Blade');
      expect(_es(GlossaryGroup.damageTypes, 'Sonic'), 'Sonic');
      expect(_es(GlossaryGroup.classes, '', index: 'artificer'), 'artificer');
      expect(classLabelOf('artificer', 'Artificer'), 'Artificer');
    });

    test('by index or by name, with label capitalization', () {
      expect(_es(GlossaryGroup.items, 'Longsword'), 'espada larga');
      expect(_es(GlossaryGroup.items, 'Longsword', capitalize: true), 'Espada larga');
      expect(_es(GlossaryGroup.items, 'Crossbow, light'), 'ballesta ligera');
      expect(_es(GlossaryGroup.subraces, 'Hill Dwarf', capitalize: true), 'Enano de las colinas');
      expect(_es(GlossaryGroup.weaponProperties, 'Two-Handed'), 'a dos manos');
      expect(
        _es(GlossaryGroup.conditions, 'Poisoned', index: 'poisoned', capitalize: true),
        'Envenenado',
      );
      expect(classLabelOf('fighter', 'Fighter'), 'Fighter');
    });

    test('localizedNames.es of a pack replaces the name', () {
      final json = {
        'index': 'gloomblade',
        'name': 'Gloomblade',
        'localizedNames': {'es': 'Hoja lúgubre'},
      };
      final localized = localizedNameOf(json, 'es');
      expect(localized, 'Hoja lúgubre');
      expect(localizedNameOf(json), isNull);
      expect(
        localizedTerm(GlossaryGroup.items, 'Gloomblade', index: 'gloomblade', localized: localized),
        'Hoja lúgubre',
      );
      expect(classLabelOf('fighter', 'Fighter', localized: 'Luchador'), 'Luchador');
      expect(
        localizedNameOf({
          'localizedNames': {'en': 'x'},
        }, 'es'),
        isNull,
      );
    });

    test('search by both names, without accents', () {
      List<String> es(String search) =>
          glossaryIndexesMatching(GlossaryGroup.items, search, language: 'es');
      expect(es('espada larga'), ['longsword']);
      expect(es('BASTON'), ['quarterstaff', 'staff', 'wooden-staff']);
      expect(matchesAnyName(['Longsword', 'espada larga'], 'longsword'), isTrue);
      expect(matchesAnyName(['Longsword', 'espada larga'], 'Espada'), isTrue);
      expect(matchesAnyName(['Longsword', 'espada larga'], 'hacha'), isFalse);
    });
  });

  group('monedas', () {
    test('the five SRD coins in Spanish: pc, pp, pe, po and ppt', () {
      expect(glossaryCoins, {'cp': 'pc', 'sp': 'pp', 'ep': 'pe', 'gp': 'po', 'pp': 'ppt'});
      expect(glossaryCoinMetals.values, ['cobre', 'plata', 'electro', 'oro', 'platino']);
      expect(coinLabel('gp', language: 'es'), 'po');
      expect(coinLabel('GP', language: 'es'), 'po');
      expect(coinLabel('pp', language: 'es'), 'ppt');
      expect(coinLabel('zz', language: 'es'), 'zz');
      expect(goldCoinLabel, 'gp');
    });

    test('formats copper with the requested coins, from highest to lowest', () {
      String es(int copper, {Iterable<String>? coins}) => coins == null
          ? formatCoins(copper, language: 'es')
          : formatCoins(copper, coins: coins, language: 'es');
      expect(es(0), '0 pc');
      expect(es(1550), '1 ppt 5 po 5 pp');
      expect(es(1234), '1 ppt 2 po 3 pp 4 pc');
      expect(es(-250), '-2 po 5 pp');
      expect(es(150, coins: coinValuesCp.keys), '1 po 1 pe');
      expect(es(150000, coins: const ['gp', 'sp', 'cp']), '1500 po');
    });
  });
}
