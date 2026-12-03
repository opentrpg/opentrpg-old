# D&D 5e character domain

Code: `server/src/Systems/Dnd5e/OpenTrpg.Systems.Dnd5e.Domain/Characters`.

## Model

- `Dnd5eCharacter` is the 5e part of a core `Character` (1:1, same key). It stores sheet data, combat tracking
  state and child collections (classes, proficiencies, spells, spent slots, resources, overrides, choices).
  Every change touches the core character (optimistic concurrency). Calculated values never live here: operations
  needing one (maximum hit points, slot maxima, hit die sizes) take the calculated `CharacterSheet` as a parameter.
- Base ability scores are stored without racial bonuses. Override fields (`OverrideFields`) replace a calculated
  value: fixed fields plus `ability.<a>`, `save.<a>`, `skill.<index>` and `spellcastingAbility.<entry>`
  (value = position of the ability, 1 = str ... 6 = cha); unique per field.
- Hit points: `HpMode.Fixed` computes max die at level 1 of the main class, then `die / 2 + 1` per level plus Con;
  `Roll` takes the `hitPointsMax` override, which is then mandatory.
- Spent spell slots are stored per level (1-9; level 0 stores Pact Magic); maxima come from the sheet.
- Resources: automatic ones come from the `resource` of the class and subclass features reached, options,
  traits and class `resources` in the catalog (the SRD pack carries the SRD class resources, written by
  `tools/SrdPack` `SrdClassResources`); no class has built-in resources. They are synced on every
  calculation, keeping the higher maximum per key; manual ones are
  free. `RollOnRest` resources keep dice rolled by the player after a rest (`RollsPending` until recorded).
- Spell preparation becomes pending after the first entry into play, a long rest and a level gained in a preparing
  class; always-prepared spells and spells missing from the catalog are never touched by preparation.
- Granted spells and proficiencies (`ChoiceGrants`: picked and granted options, subclass `levels[].grants`) are
  applied on every level-up, origin answer, retraining, invalid-choice replacement and sheet edit that sends
  `classes`, so a subclass set by the creation wizard or by the DM (a level 1 domain) grants its spells at once.
- At-will spells are not stored: the sheet's `AtWillSpells` holds `<spell class>.<spell>` for every granted spell
  with `atWill` (options, feats, subclass levels, race and subrace), the same key as a granted spell's uses
  resource. `CastSpellHandler` casts such a spell at its own level for free (cost `atWill`), and the detail marks
  the character's spell `atWill` so the app shows "At will" and skips its slot check.
- Level choices (`CharacterChoice`) record what was picked at each class level (hit point rolls included); origin
  choices (race, background) use level 0 and no class. A pick whose prerequisites later fail, or whose content
  pack was disabled, is reported by `ChoiceValidity` and must be replaced. A content snapshot (`ContentSnapshot`,
  written by a pack reimport) covers a pick chosen at or before its time: the pick is `content-removed` when the
  option no longer exists and `content-changed` when it does; snapshots of other types only give content notices
  (`ChoiceValidity.ContentNotices`) and never touch the picks. A pick of a `within` linked choice whose parent is
  no longer the linked answer is `linked-choice-changed`. `ActivePick.ChosenAt` is the `CreatedAt` of its
  choice; `ActivePickList.Of` builds the active picks from bare choice rows for the importer.

## Sheet calculation

- `SheetCalculator.Calculate` runs the phases of the private `Run` class in a fixed order (abilities, saving
  throws, skills, passives, defenses, speed, hit points, spellcasting, resources, class save DCs, traits). The
  order matters: it is the insertion order of the breakdown dictionary and later phases read earlier results.
- Item modifiers are added before overrides, except for weapon attack/damage bonuses, which the combat view
  applies per weapon. Overridden ability scores, proficiency bonus and Perception feed the values derived from them.
- Ability improvements and feats cannot raise a score above 20 unless a feature raises the cap.
- Armor with a Strength requirement (`strengthMinimum`, SRD chain mail 13) worn with a lower final Strength score
  reduces the walking speed by 10 feet, shown as its own `armor` part of the speed breakdown, unless the race,
  subrace or a sheet grant carries `ignoreArmorStrength` (`SheetCalculator.IgnoresArmorStrength`).
- `CombatCalculator.Attacks` builds one `AttackValue` per equipped weapon, natural weapon and the unarmed strike.
  A weapon with modes gives only its active mode's line: `ItemModes.Apply` replaces the item's damage,
  properties, range, subcategory and modifiers with the mode's (marking the effective system with `activeMode` so a
  second call is a no-op) and the weapon's `requires`, `addAbilityToDamage` and `proficiencyAs` with the mode's.
  `Dnd5eInventory.Enhance` applies it with the entry's stored mode, so the gear, the item effects and the attacks
  agree; `CombatCalculator` applies the default mode to any weapon that reaches it unapplied. Critical range and power attacks come from feature
  modifiers; weapon requirements and heavy-weapon-for-small-size produce warnings.
- `ItemEnhancer` steps damage dice along `1, 1d4, 1d6, 1d8, 1d10, 1d12, 2d8, 2d10, 2d12` (2d6 counts as 1d12).
- Multiclassing (`MulticlassRules`): only the class's `multiclassing` pack data (minimum scores, `anyOf`
  alternatives, proficiencies, `skills` with `skillsFrom`); no class index has built-in rules. The new
  class and every current class must be met. The SRD pack gets these values from the dataset's
  `multi_classing` (`tools/SrdPack`, `SrdDataset.Multiclassing`).
- Class panels (`PanelRow`, `PanelEffect` in `Domain/Catalog/Panels`; their expressions are `Formula`s with the
  character vocabulary, see dnd5e-domain-catalog.md) are pack data on classes and
  subclasses. `PanelTexts` resolves each row's `localized` texts with the request's `ContentTexts` (class rows with the
  class source, subclass rows with the subclass source) before `PanelRow.Merge` folds a subclass row into the class
  row with the same id. `PanelResolver` resolves
  them for the combat summary (`panels`, rows sorted by `PanelKinds.Group`, without the rows `Resolved` rejects: a
  `resource` or `cost.resource` the character lacks, or a `die` row without a die; list items in `PanelLists`,
  hit point casting levels in `PanelResolver.Blocks`); `PanelActionHandler` + `PanelEffectRunner` run every row but
  `note` and `list` for `POST …/class-actions`. The validator stores a `state` or `target` row as a row whose
  effects are its `state` effect (and the `concentrate` effect of a target's `spell`). States started by `state`
  effects live in `Dnd5eCharacter.StatesJson` (`CharacterState`: key, class, rounds, `endsOn`, `target`) and end on
  any rest; `EncounterHandler` ends `endsOn: turn` states of the fighters at each next turn and `turn` and
  `encounter` states when the fight ends. `PanelResolver.StateModifiers` turns the active states'
  `modifiers` into `StateAttackModifier`s that `CombatCalculator.Attacks` adds to each matching attack.
- Nested texts (resources, counters, counter actions, entities, companions, natural weapons) keep their
  `localized` block in the parsed rule and a `TextSource` (pack id) set by the definition getter, since the
  sheet calculation works on originals. DTO builders resolve them: `SheetCatalog.Texts` carries the request's
  `ContentTexts` into `CombatSummaryBuilder`, `PanelResolver` and the resource DTOs; `EntityViews`,
  `EntitySlotViews` and `CompanionPlanner` read `IContentTextSource`. Stored names (automatic resources, entities
  named as their rule) are replaced by the resolved name on read, with `originalName`; planner DTOs resolve
  through `PlannedChoice.ToDto(texts)` while applied plans and change requests keep originals.
  Sheet features and feats carry `language` (the language their name resolved to), and template-backed
  resources too (`null` for a resource the player named), so the app knows when a pack already translated a name.
- Spell preparation is class data: `ClassDefinition.SpellPreparation` (classes with per-level tables) or
  `spellcasting.preparation`; the prepared maximum is the modifier + class level divided by 1, 2 or 3 (full,
  half, third) unless `preparedFormula`. Classes with `SpellbookStartingSpells` prepare from their book and
  start it with that many spells when taken as a multiclass. Pact casting is `IsPactCaster` only; no class
  index is special.
- A class is a spell source on the sheet (`spellcasting`) only from the level it casts (the first level of its
  table with slots, cantrips, spells known or a maximum spell level, so no prepared maximum before it) and
  while it has something to cast with at its level: a caster progression, Pact Magic, subclass spellcasting, a
  slotless progression, a maximum spell level, slots or cantrips in its table, or spells the character holds
  under it. A class that only names an ability
  (for its own save DCs, say) is not a spell source.
- Multiclass caster slots use the SRD multiclass table; single-classed casters use progression 1 full, 2 half,
  3 third; Pact Magic slots are all of the same level.

## Localization

Labels of breakdown parts, class and ability names, prerequisite reasons and domain errors are catalog entries
(`Sheet...` keys in the project `Resources/Strings*.resx`). Breakdown *source keys* (`BreakdownSources`) are data
and stay as they are.

Element names in character DTOs (sheet classes and subclasses, race, subrace, background, roster lines, party
members, level-up class options) are resolved for the request through `SheetCatalog` (`ClassName`, `RaceName`, ...),
so a pack's `localized` name reaches the sheet and the level-up wizard; SRD names stay as the SRD gives them and the
app's glossary translates them. Sentences the server builds (multiclass requirements, level-up notes, the class
features title) name a class with `SheetCatalog.NameOf`: the `Sheet...` label for an SRD class, otherwise the resolved
pack name. A class index is never shown while the class is in the catalog; domain breakdowns fall back to the
class's own name (`ClassInfo.Name`).
