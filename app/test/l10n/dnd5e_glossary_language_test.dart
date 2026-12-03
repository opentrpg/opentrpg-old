import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

void main() {
  test('the device language of tests is English', () {
    expect(glossaryLanguage(), 'en');
  });

  test('localizedTerm: Spanish term in es, SRD name otherwise', () {
    expect(localizedTerm(GlossaryGroup.items, 'Longsword', language: 'es'), 'espada larga');
    expect(localizedTerm(GlossaryGroup.items, 'Longsword'), 'Longsword');
    expect(localizedTerm(GlossaryGroup.items, 'Longsword', language: 'fr'), 'Longsword');
    expect(localizedTerm(GlossaryGroup.items, 'Longsword', capitalize: true), 'Longsword');
  });

  test('featureLabel, featureOriginal and featureTerm', () {
    expect(featureLabel('second-wind', language: 'es'), 'Segundo aliento');
    expect(featureLabel('second-wind'), 'Second Wind');
    expect(featureLabel('unknown-feature'), 'unknown-feature');
    expect(featureOriginal('second-wind'), 'Second Wind');
    expect(featureTerm('Action Surge (2 uses)', language: 'es'), 'Oleada de acción (2 usos)');
    expect(featureTerm('Action Surge (2 uses)'), isNull);
  });

  test('coinLabel and formatCoins', () {
    expect(coinLabel('gp', language: 'es'), 'po');
    expect(coinLabel('gp'), 'gp');
    expect(coinLabel('zz'), 'zz');
    expect(formatCoins(1550, language: 'es'), '1 ppt 5 po 5 pp');
    expect(formatCoins(1550), '1 pp 5 gp 5 sp');
    expect(formatCoins(0), '0 cp');
    expect(goldCoinLabel, 'gp');
  });

  test('damageWithTypeLabel', () {
    expect(damageWithTypeLabel('1d8+3', 'Slashing', language: 'es'), '1d8 + 3 cortante');
    expect(damageWithTypeLabel('1d8+3', 'Slashing'), '1d8 + 3 slashing');
    expect(damageWithTypeLabel('1d6', 'Fire + Cold'), '1d6 fire + cold');
    expect(damageWithTypeLabel('1d6', null), '1d6');
  });

  test('spellMeasureLabel', () {
    expect(spellMeasureLabel('150 feet', language: 'es'), '150 pies');
    expect(spellMeasureLabel('150 feet'), '150 feet');
    expect(spellMeasureLabel('Self (15-foot cone)'), 'Self (15-foot cone)');
  });

  test('proficiency, language and school labels', () {
    expect(proficiencyLabel('Shields', language: 'es'), 'escudos');
    expect(proficiencyLabel('Shields'), 'Shields');
    expect(languageLabel('Common', language: 'es'), 'Común');
    expect(languageLabel('Common'), 'Common');
    expect(schoolLabel('Evocation', language: 'es'), 'Evocación');
    expect(schoolLabel('Evocation'), 'Evocation');
  });

  test('usesGlossary compares the content language with the device language', () {
    const original = ContentOriginal(language: 'en', fields: {'name': 'Gloomblade'});
    expect(usesGlossary('en', null), isFalse);
    expect(usesGlossary('en', null, language: 'es'), isTrue);
    expect(usesGlossary('es', null, language: 'es'), isFalse);
    expect(usesGlossary('es', original, language: 'es'), isFalse);
    expect(usesGlossary(null, null, language: 'es'), isTrue);
  });

  test('glossaryIndexesMatching only searches the Spanish terms in es', () {
    expect(glossaryIndexesMatching(GlossaryGroup.items, 'espada larga', language: 'es'), [
      'longsword',
    ]);
    expect(glossaryIndexesMatching(GlossaryGroup.items, 'espada larga'), isEmpty);
  });
}
