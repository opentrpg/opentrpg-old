# D&D 5e domain: catalog, rules, encounters

Notes that used to live as comments in `OpenTrpg.Systems.Dnd5e.Domain/Catalog`, `Rules` and `Encounters`.

## Catalog sources

- `srd` is the built-in source; any other source value is the id of the content pack that added the row.
  The same rule applies to classes, subclasses, races, spells, conditions, features and options.
- Names in the interface languages come from `localizedNames` of a content pack (stored as JSON).
- Damage types, conditions and creature sizes are SRD indexes. `DamageTypes.Spanish`, `SpellSchools.Spanish`,
  `ProficiencyKeys.Describe` and `ModifierConditions.Describe` return the text for the current UI culture
  from the resource catalog (the method names are historical).

## Classes and spellcasting

- Class spellcasting (content pack format 3) keeps the ability, multiclass contribution and slots in
  `ClassDefinition` / `ClassLevel`; `ClassSpellcastingInfo` adds what the sheet and wizard read. Progressions:
  `full`, `half`, `third`, `pact`, `table`, `hitPoints` (no slots, each spell costs a use and hit points),
  `ritualsOnly` (no slots, only ritual casting). Multiclass contribution: 1 full and pact, 2 half, 3 third,
  0 table and the progressions without slots.
- Prepared spells use a `PreparedFormula`: terms separated by `+`, each `mod:<ability>`, `classLevel`,
  `halfClassLevel`, `thirdClassLevel` or a number of at most two digits; the result is at least 1.
- Subclass spellcasting adds casting to a class that has none (or only cantrips); tables are keyed by the
  class levels where the value changes, and a lookup takes the highest entry not above the level.
- Multiclassing data (`classes[].multiclassing`): minimum scores, optional alternative maps (one must be met
  entirely), proficiencies gained when the class is taken as a new class. The first class never gains them.

## Level choices and options

- Choices of one level are resolved in dependency order: a choice goes after the one its `After` names, and
  expertise choices go after every choice that can grant skills unless explicitly ordered. Unknown keys and
  cycles are ignored; the order is stable.
- `OptionPrerequisites` conditions all have to hold; `AnyOf` is an alternative list. `LevelChoiceJson` parsing
  is tolerant: malformed or unknown JSON yields the empty value.
- Spell concentration and ritual flags are normalized: packs may write them as booleans or only inside the
  duration or casting time text.

## Other

- Starting equipment (class and background) is stored as JSON: fixed items, `(a)/(b)` choices over items or
  equipment categories (optionally only proficient ones), alternative starting wealth (dice times a
  multiplier), and fixed gold in copper pieces for backgrounds. Parsing drops entries without an index.
- The trinket table (d100) is not SRD; entries come from packs and the latest import wins for a roll.
- Companion rules cap counts, challenge rating and hit point multipliers with the constants on `CompanionRule`;
  hit points are `beast`, `max(beast, N*classLevel)` or a sum of terms.
- Encounters: at most 60 combatants and 9999 rounds; turn order is initiative, then bonus, then insertion order.
  A creature added twice gets a numeric suffix.
