# D&D 5e glossary (ADR 0013)

Code: `app/packages/dnd5e/lib/i18n/`.

## Language

- SRD English is the default; the Spanish terms are the `es` translation.
- `glossaryLanguage()` (`glossary_language.dart`) returns `deviceLocale().languageCode`; the core already maps unsupported languages to `en`. The app locale is the device locale, so the device language is the context language; tests run with an `en` device and see English.
- Every function that returns UI text takes an optional named `String? language` (default `glossaryLanguage()`), so call sites do not change. With `es` the output is the Spanish data; otherwise the SRD name of the content is returned (`glossaryTerm` is null, `coinLabel('gp')` is `gp`, `featureLabel` is the SRD original, `spellMeasureLabel` returns the text as given, `glossaryIndexesMatching` is empty because the server already matches SRD names).
- Elements from the catalog (classes, subclasses, races, subraces, conditions, items) go through `elementTerm`: the glossary is used only when the element came back with a `language` other than the device language and no `original` (`usesGlossary`), i.e. the server had no translation. Otherwise the server's resolved name wins, so a pack translation (inline `localized` or a translation pack) replaces the glossary field by field, and a pack written in Spanish keeps its own names. Without a `language` (sheet names, attacks, vocabulary) the glossary applies as before.
- One rule, `usesGlossary(contentLanguage, translated:)`: the glossary applies only when the server had no translation. Sheet `features[].language` (always set), `feats[].language` (null when the feat is not in the catalog) and `resources[].language` (null for player-named resources) say which language the name came out in: when it equals the device language the name is shown as sent (`featureName`). Names without a `language` (classes and subclasses, traits, counters, attacks, entities) pass `translated: originalName != null`. Feats and resources have no glossary entries, so only feature names and attack names change today.
- Class names on the sheet, in the level-up wizard and in the catalog go through `classLabelOf` (`class_theme.dart`): the glossary for an SRD class in Spanish, otherwise the name the server sent (already in the request language for a pack class). `ClassTheme` holds no name of its own. A spell source is named by the character's class, then by its granted spellcasting name, never by its index (`spellSourceLabel`).
- SRD-only names with no translation in the base pack also come from the glossary: backgrounds (`GlossaryGroup.backgrounds`) and the level choice names of `seed/srd/level-choices.json` (feature terms, shown through `displayName` on level-up and sheet choices). A test keeps every SRD level choice name and background covered.
- The damage defenses of SRD creatures (`glossaryDamageDefenses`, phrases such as "bludgeoning, piercing, and slashing from nonmagical weapons") are translated whole through `damageDefenseLabel`; a single damage type falls back to the damage type glossary.
- Vocabulary that is not a catalog element (damage types, weapon properties, equipment categories, sizes, creature types, languages, coins, schools) keeps `localizedTerm`.
- Tests switch the glossary language with `debugGlossaryLanguageOverride = 'es'` and reset it to null in `tearDown`; the device locale of the test engine cannot be changed.
- SRD monsters: `monsterName(name, index:, contentLanguage:, original:)` follows `usesGlossary` like `elementTerm`, looks up the index and then the name (`monsterIndexOf` drops the SRD `, X Form` suffix and folds `/`). `BeastSummary.displayName` and `Combatant.displayName` (creatures only, by name, so a DM rename stays) use it. `creatureMatches` and `creaturesMatching` (`beast_labels.dart`) match the shown, SRD and original names locally and add the server's matches (pack and translation-pack names); the compendium beasts tab and the add-creature dialog both use them.
- `goldCoinLabel` is a getter: it must follow the language, not be computed once.

## Data

- Spanish data lives in `i18n/glossary_es/*.dart` (public names such as `glossaryClasses`, `glossaryItems`, ...), keyed by SRD `index`. `glossary.dart` re-exports everything.
- Translation data is exempt from the loose-strings scan (`dnd5e_loose_strings_test.dart` skips `i18n/`).
- `spanish_phrases.dart` is Spanish-only grammar (plural, article, numbers in words) for `es`; callers in English must not use it.

## Rules

- The terms are loose community vocabulary, never text taken from a book.
- Rules texts and the proper names of spells, features and feats stay as the SRD or the content pack give them.
- Magic items and SRD monsters are translated too, by project decision; the SRD name shows attenuated in the detail. Monster names follow the usual Spanish D&D names where well known, otherwise a literal translation; names that are the same in Spanish (goblin, kobold, aboleth...) are listed in the glossary test.
- A term the glossary does not know shows the original name: never a blank or the key.
