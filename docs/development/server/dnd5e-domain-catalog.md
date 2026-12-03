# D&D 5e domain: catalog, rules, encounters

Notes on `OpenTrpg.Systems.Dnd5e.Domain/Catalog`, `Rules` and `Encounters`.

## Catalog sources

- `srd` is the built-in source; any other source value is the id of the content pack that added the row.
  The same rule applies to classes, subclasses, races, spells, conditions, features and options.
- Translations come from `localized` of a content pack: each catalog table keeps `{lang: {field: value}}` for its own text
  columns in `LocalizedJson`; elements stored only as JSON (option `choices`, optional rule parameters) keep `localized`
  inline. `ContentTexts` (core) resolves them per field for the request languages (`IContentLanguages`, the
  `Accept-Language` list, independent of the resx UI cultures) and builds `language` and `original` for the DTOs; the pack
  language comes from `ContentPacks.Language`. `PackTextWalker` lists every text of a pack in every language for the
  validator: limits per language, and the rich/plain text check of every translation with the kind the validator
  recorded for the original field (same path without `localized.<code>` and indices), reported at the translation path.
- Damage types, conditions and creature sizes are SRD indexes. `DamageTypes.Label`, `SpellSchools.Label`,
  `ProficiencyKeys.Describe` and `ConditionText.Describe` return the text for the current UI culture
  from the resource catalog.

## Classes and spellcasting

- Class spellcasting (content pack format) keeps the ability, multiclass contribution and slots in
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

## Modifier conditions

- `Catalog/Conditions`: a `Condition` is a node (`All`, `Any`, `Not` or an atom with its JSON value). It writes
  itself as canonical JSON (its `JsonConverter`), which is also its equality. `ConditionParser` checks one key per
  object, 2–8 entries, depth 4 and 12 atoms and reports `ConditionIssue`s with a path inside the condition.
- `ConditionAtoms` is an open registry: each `ConditionAtom` brings its scope (`Sheet`, `Attack`, `Spell`,
  `TargetRoll`), parse (validates and normalizes the value), evaluate, describe (with a negated form when it reads
  better than "not (…)"), schema fragment, vocabulary values and the references the pack validator must find
  (`state`, `condition`, `resource`, `itemMode`, `counter`). `itemMode` reads `ConditionAttackFacts.Mode`, the
  key of the weapon's active mode. A new atom calls `Register` once at
  startup with a key that is not taken; the vocabulary, the pack schema and the validator pick it up.
- `ConditionEvaluator.Holds(condition, context)`: no condition holds; attack atoms need `context.Attack` and are
  false on the sheet; `TargetRoll` atoms never hold (nobody records the target's roll). `ConditionContext.Sheet`
  comes from the character (states, conditions, resource uses left) and the equipped gear (armor weight from the
  subcategory, armor index, shield); `Extras` carries data for atoms registered by other features.
- The sheet keeps its context in `CharacterSheet.Conditions`; `CombatCalculator` adds one attack facts record per
  line (the versatile damage uses the two-handed grip) and stores it in `AttackValue.Conditions` for the panel
  state modifiers. A cantrip DC or attack is computed only when some modifier holds differently for cantrips.
- Stored modifiers whose condition no longer parses are dropped, never applied unconditionally.
- `targetRoll` (`ConditionAtoms.TargetRoll.cs`, scope `TargetRoll`) is only valid in a trigger's `when`; its value
  is read with `TargetRollValue.Of` (roll, against, `natural.max` as a number or a `ScaledTable<int>`).
- Triggers: `TriggerRule` (when + 1–4 effects) is stored as `TriggersJson` on options, features and traits.
  `Split` requires exactly one `targetRoll`, alone or as a top-level `all` entry; the other entries are sheet
  atoms. `ChoiceEffects.Triggers` collects them (options and feats in `Build`, features in `FeatureTriggers`,
  traits in `SheetCatalog`); `SheetCalculator.CalculateTriggers` keeps those whose sheet entries hold, resolves
  `natural.max` with the owner's variables (a table below its first key hides the trigger), describes the
  condition with the resolved number and evaluates `ExtraDamage` dice with the resource vocabulary. Nothing is
  ever evaluated against a roll.
- `DamageResistance`, `Sense` and `AttacksPerAction` are resolved after the traits (`SheetCalculator.Run.Senses`):
  resistances merge into `Resistances` (the first source of a damage type wins), senses and attacks per action
  take the highest value. Natural weapons may carry a sheet `Condition`; `CombatCalculator` only builds the lines
  whose condition holds.
- Counters: `CounterSet` (`counters` + `counterSources`) is stored as `CountersJson` on options, features and traits;
  threshold rows keep their modifiers and natural weapons in the stored modifier and grants formats.
  `ChoiceEffects.Counters`/`CounterSources` collect them like triggers; `SheetCalculator.Run` first appends the
  rows that apply at the stored value (`ChoiceEffects.WithCounterRows`), so every later step (modifiers, grants,
  combat lines) treats them as feature effects. `CalculateCounters` resolves `max` with the owner's variables.
  The character stores `CountersJson` rows `{ key, value, lastEventRound, lastEventAt, resetOn, idleRounds }`:
  the reset rule is copied from the sheet at every write so rests (`RechargeAll`) and new rounds
  (`ResetIdleCounters`) can reset without the catalog. A missing row reads as 0; a stored round above the
  current one (another encounter) counts as round 1, and ending an encounter forgets the rounds.
- Counter actions: `CounterSet.Actions` (`counterActions`) ride in the same `CountersJson`, so no new column.
  `ChoiceEffects.CounterActions` collects them; `WithCounterActionUses` turns each action with `uses` into a
  `ChoiceResourceEffect` (`counterAction.<key>`, source kind `counterAction`), so the uses are an automatic
  resource and recharge, regain and the resource breakdown come from the resource paths. `CalculateCounters`
  lists only the actions whose counter the character holds (`SheetCounterAction`). `add` parses with
  `CounterActionRule.Vocabulary` (character names plus `counter:<key>`).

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
- `CompanionRule` is stored as the pack shape (`creatures`, `abilityChoice`, `stats`, `growth`, `group`) in
  `FeatureDefinition.CompanionJson`. Stats are `Formula` texts over `FormulaVocabulary.Companion` plus the
  `mod:$<key>` of the ability choice; `CompanionVariables` resolves `owner:` through the owner's unscoped panel
  variables and `self:` from the creature plus the companion's ability bonuses. `CompanionCalculator` turns each
  stat into a breakdown, one part per top-level term (`CompanionTermLabels`); the dice of the hit points count
  half the die plus one (as fixed level-up hit points), or the rolled total entered for that dice count in `Roll` mode (`HitDiceCount`
  remembers the count so a larger one is pending). Group limits evaluate `maxCount` over the owner and read the
  budget table by `classLevel`, `level` or `prof`. `turn`, `command`, `withoutOrders` and `spellChannel` are declared
  data (no turn engine and no companion combatant rows). `sharedPerRound` becomes automatic `RoundStart` resources of
  the owner (`CompanionGrants.SharedResources`, key `companion.<feature>.<key>`, source kind `companion`), so the
  usual spend and restore routes and the round change of an encounter (`RechargeScopes.RoundStart`) handle them.
  `withoutOrders.active` holds for `ownerIncapacitated` while the owner is at 0 HP or has `incapacitated`,
  `paralyzed`, `petrified`, `stunned` or `unconscious`; `ownerAbsent` has no state behind it and stays text.
- Encounters: at most 60 combatants and 9999 rounds; turn order is initiative, then bonus, then insertion order.
  A creature added twice gets a numeric suffix.

## Formulas

- `Domain/Catalog/Formulas` (namespace `…Domain.Catalog.Formulas`) holds the one formula grammar of the
  system. It knows no panel, companion or resource type: each field is a caller.
- `Formula.Parse(text, vocabulary)` returns the formula or one `FormulaError` (kind, subject, 1-based
  position); the pack validator turns the kind into a resource message at the field's path.
  `Formula.Evaluate(IFormulaVariables)` returns `FormulaValue(Min, Max, Text, Terms)`.
- A `FormulaVocabulary` says which scopes (`Unscoped`, `Owner`, `Self`, `Pilot`) and which names per scope a
  field accepts. Ready-made: `Character` (unscoped; panels), `Companion` (`owner:` + `self:`), `Pilot`
  (`pilot:` + `self:`). A caller extends one with `WithNames(scope, …)` for plain names,
  `WithKeyed(scope, "resource", isKey?)` for `resource:<key>` names (default key pattern: lowercase letters,
  digits and hyphens, 1–40), and `WithChoiceKeys(keys)` for the element's ability choices (`mod:$<key>`).
- `IFormulaVariables.Value(scope, name)` gets the canonical name: `prof`, `level`, `classLevel`,
  `mod:<ability>`, `score:<ability>`, `mod:$<key>`, `speed:<mode>`, `resource:<key>`… The evaluator derives
  `halfClassLevel`, `halfClassLevelUp` (from `classLevel`) and `mod:max(…)` (from each `mod:<ability>`), so
  resolvers never see them. A resolver throws on a name it does not provide; the vocabulary must not offer it.
- Panels: `PanelVariables` (Application) resolves the character vocabulary for one class of a character;
  `spellAttack`/`spellDc` are 0 when that class casts no spells.
- Resources: `ResourceFormulas.Vocabulary` (unscoped abilities, `level`, class levels, `resource:<key>`) parses `max`, `dice`, `regain` and `spend.max`; `ResourceFormulas.DiceOnly`
  (no names) parses item `regain` and the stored, already evaluated regain text. `SheetVariables` (Domain) resolves
  it during the sheet calculation (`ForClass` sets the owning class level) and from a sheet (`Of`) or from the
  stored character alone (`FromCharacter`: base scores, used by item enhancement and companion grants).
- Modifier values: `ModifierFormulas` parses a modifier `value` string with the resource vocabulary (plus
  `speed:walk` for `Speed`, resolved from `SheetVariables.WalkingSpeed`) and rejects dice; `Parts` gives one
  breakdown line per top-level term.
- Scaling: `ScaledTable<T>` holds a level table and its optional `scale`; `ScaleVariables` validates the scale,
  which is already a formula name (`level`, `classLevel`, `classLevel:<class>`, `prof`, `score:<ab>`, `resource:<key>`). Level scales use keys
  1–20, the others 0–999. A modifier `value` table is resolved where formulas are (`SheetCalculator.Resolve`),
  so ability modifiers cannot be tables.
- Partial recharge: a template's `Regain` (`Half` or the evaluated formula text) is stored in
  `CharacterResources.Regain`; `ResourceRegain.Amount` rolls it with the caller's `IDiceRoller` on every recharge
  path; items keep theirs in the `uses` system state.
