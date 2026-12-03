import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/session/hit_point_modes.dart';

import 'translated_content_class_fixtures.dart';
import 'translated_content_magic_fixtures.dart';
import 'translated_content_origin_fixtures.dart';
import 'translated_content_reference_fixtures.dart';

void main() {
  test('classes, subclasses, features and sources read language and original', () {
    final warden = ClassDetail.fromJson(lumenWardenJson);
    expect(
      (warden.name, warden.displayName, warden.language),
      ('Guardián de luz', 'Guardián de luz', 'es'),
    );
    expect(warden.originalName, 'Light Warden');
    expect(warden.original?.paragraphs('description'), ['Wardens keep the lamps lit.']);
    final dawn = warden.subclasses.single;
    expect(
      (dawn.displayName, dawn.originalName, dawn.language),
      ('Juramento del alba', 'Dawn Oath', 'es'),
    );
    final vigil = Feature.fromJson(lumenVigilJson);
    expect((vigil.name, vigil.original?.name, vigil.language), ('Vigilia', 'Vigil', 'es'));
    final source = CatalogSource.fromJson(lumenSourceJson);
    expect(
      (source.name, source.originalName, source.language),
      ('Muestra Lumen', 'Lumen Sample', 'es'),
    );
    final fighter = ClassSummary.fromJson(untranslatedFighterJson);
    expect((fighter.language, fighter.original, fighter.originalName), ('en', null, 'Fighter'));
  });

  test('races, subraces, traits, backgrounds and creation rules read the original', () {
    final moss = RaceDetail.fromJson(lumenMosslingJson);
    expect(
      (moss.displayName, moss.originalName, moss.age),
      ('Musguito', 'Mossling', 'Viven mucho.'),
    );
    expect(moss.original?.text('age'), 'They live long.');
    final trait = moss.traits.single;
    expect(
      (trait.name, trait.original?.name, trait.language),
      ('Piel de musgo', 'Moss Skin', 'es'),
    );
    final deep = moss.subraces.single;
    expect((deep.displayName, deep.originalName), ('Musguito hondo', 'Deep Mossling'));
    final keeper = Background.fromJson(lumenKeeperJson);
    expect((keeper.name, keeper.originalName), ('Farolero', 'Lamp Keeper'));
    expect(keeper.original?.text('featureName'), 'Night Shift');
    final array = AbilityScoreMethod.fromJson(lumenArrayJson);
    expect(
      (array.displayName, array.originalName, array.language),
      ('Serie de lámpara', 'Lamp array', 'es'),
    );
    final average = HitPointMode.tryParse(lumenAverageJson)!;
    expect((average.displayName, average.originalName), ('Media de lámpara', 'Lamp average'));
    expect(average.copyWith(allowed: false).original?.name, 'Lamp average');
  });

  test('spells and items read the original', () {
    final spark = SpellDetail.fromJson(lumenSparkJson);
    expect((spark.name, spark.originalName, spark.language), ('Chispa', 'Spark', 'es'));
    expect(spark.original?.paragraphs('description'), ['A spark flies.']);
    expect(SpellSummary.fromJson(lumenSparkSummaryJson).originalName, 'Spark');
    final lamp = ItemDetail.fromJson(lumenLampJson);
    expect(
      (lamp.displayName, lamp.originalName, lamp.language),
      ('Lámpara del guardián', 'Warden Lamp', 'es'),
    );
    expect(lamp.original?.text('subcategory'), 'Lamp');
    final summary = ItemSummary.fromJson(lumenLampSummaryJson);
    expect((summary.displayName, summary.originalName), ('Lámpara del guardián', 'Warden Lamp'));
  });

  test('conditions, rules, creatures, tables and reference entries read the original', () {
    final dazzled = Condition.fromJson(lumenDazzledJson);
    expect((dazzled.displayName, dazzled.originalName), ('Deslumbrado', 'Dazzled'));
    expect(dazzled.original?.paragraphs('description'), ['You see spots.']);
    final rule = Rule.fromJson(lumenLampsRuleJson);
    expect((rule.title, rule.originalTitle), ('Lámparas', 'Lamps'));
    expect(rule.tags, ['luz', 'aceite']);
    expect(rule.original?.paragraphs('tags'), ['light', 'oil']);
    final moth = Beast.fromJson(lumenMothJson);
    expect(
      (moth.name, moth.originalName, moth.subtype),
      ('Polilla de lámpara', 'Lamp Moth', 'insecto'),
    );
    expect(moth.original?.paragraphs('description'), ['It loves light.']);
    final flicker = RollTable.fromJson(lumenFlickerJson);
    expect((flicker.name, flicker.original?.name, flicker.language), ('Parpadeo', 'Flicker', 'es'));
    final glimmer = ReferenceEntry.fromJson(lumenGlimmerJson);
    expect((glimmer.name, glimmer.original?.name), ('Destello', 'Glimmer'));
  });

  test('a pack written in Spanish keeps Spanish as its original', () {
    final veiled = Condition.fromJson(sombraVeiledJson);
    expect((veiled.displayName, veiled.language), ('Veiled', 'en'));
    expect((veiled.originalName, veiled.original?.language), ('Velado', 'es'));
  });
}
