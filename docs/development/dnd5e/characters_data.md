# D&D 5e module: character models, data and domain (`characters/`)

## Models (`characters/models.dart`)
- `models.dart` only re-exports the parts in `models/` (and the companion and item enhancement
  models of `data/`). `models/json_support.dart` holds the tolerant readers (`jsonStr`,
  `jsonInt`, `jsonObjects`...) and is not exported.
- Parsers are tolerant: a missing field falls back to a neutral value, so a slightly different
  server shape does not break the sheet. Models mirror the DTOs of `/api/v1/systems/dnd5e`
  (`CharacterSheetDto`, `CombatSummaryDto`, `ResistanceDto`, `DefenseDto`...). The client never
  recomputes the sheet; `breakdowns` explain how each value was obtained (`ability.dex`,
  `save.wis`, `skill.stealth`, `armorClass`, `spellSaveDc.<class>`...).
- `CharacterSheet` also reads `senses` (`SheetSense`: value and breakdown), `attacksPerAction` (+ source),
  `triggers` (`SheetTrigger`) and resistances with their `source`/`label`; the summary shows senses and
  more than one attack per action (`summary_senses.dart`).
- `Dnd5eCharacter.fromDetail` reads `CharacterDetail.raw` once per detail (an `Expando` cache).
  `dnd5eCharacterFromJson` holds the field-by-field parsing so the class stays small.
- Enums keep the API value (`apiValue`) and nothing else; their labels are `labelOf(l)`
  (`HpMode`, `ProficiencyType`, `ProficiencySource`, `Recharge`, `SpellPreparationReason`,
  `MissingContent`). `InvalidChoice.displayReasonOf(l)` falls back to catalog texts when the server
  sends no reason.
- `concentration` is a plain catalog condition kept in step with the concentration spell;
  `ritual-<spell index>` conditions carry the spell name as note and are removed by the player.
- Class and subclass names use the glossary (`localizedTerm`); that text is not part of the
  catalog.

## Text without a BuildContext
- Helpers that build text take a `Dnd5eLocalizations l` (`abilityName`, `skillLabel`,
  `alignmentLabel`, `overrideFieldLabel`, `conditionTitle`, `describePayload`,
  `describeHeightWeightTable`, `applyDeathSaveRoll`...).
- Controllers and state objects have no context (wizard and level-up `validate`, activity log
  titles, load errors): they resolve the catalog with `deviceDnd5eL10n()`, the platform locale
  through `lookupDnd5eLocalizations`, English when unsupported. `describeChange` and
  `describeDnd5eChange` accept an optional `l` and use the device locale otherwise (the core
  calls them without one).
- Typed height and weight errors use the core catalog (`measuresHeightLabel/Unit`,
  `measuresWeightLabel/Unit`) with `lookupCoreLocalizations(deviceLocale())`.
- `character_format.dart` keeps `foldForSort`: its accent table is data, so the loose strings
  test exempts that file.

## Format helpers (`domain/format/`)
- `character_format.dart` re-exports ability, skill, alignment, override, score and term helpers.
  Skill indexes (`skillIndexes`), ability keys and alignment names are API values; their labels
  come from the catalog.
- `payload_format.dart` turns a change request payload into label/value lines. The sheet change
  detail walks the payload by key, so it never depends on label text.
- Point buy: 27 points, scores 8 to 15 (cost 0, 1, 2, 3, 4, 5, 7, 9).

## Creation wizard (`data/wizard/`)
- `character_wizard_controller.dart` is the entry. `WizardState` (immutable fields and
  constructor) is extended by files per responsibility: scores, spells, origin (and its errors),
  languages, personality, equipment (choices and lines), steps, validation, patch and `copyWith`.
  The controller is a `Notifier` with mixins over `WizardControllerBase` (repositories, draft
  flags and the hooks the mixins share).
- The draft character is created on the first step that needs the server (origin or starter
  feat) and patched with the sheet so far; `discardDraft` deletes it when the user leaves.
- Steps: `origin` exists only when the race, subrace or background ask for decisions or the class
  has level-1 choices; `starterFeat` when the campaign offers one; `spells` only for classes that
  cast at level 1. Steps the user tried to leave show their errors live afterwards.
- Preparing classes prepare `max(1, modifier + level)` spells; a wizard also keeps a spellbook of
  six spells apart from the prepared ones.
- Origin answers are pruned before being sent: hidden choices, options no longer offered and
  picks whose requirement is not met are dropped; free texts stay as typed. A choice with `choose`
  0 sends no answer.
- Languages are shared among the slots of every language group with picks (race, subrace and
  background, key `<prefix>languages.<groupKey>`) respecting each `from` list; changing race or
  background trims the picks that no longer fit. Fixed languages of the groups are known and never
  offered. A `.instead` language pick is asked in the origin step instead.
- Fixed skills and tools of the groups are applied by the server: the sheet patch carries only the
  class skills, and the class skill picker leaves the background's fixed skills out.
- The custom trinket item is named with `trinketItemName(l)` from the catalog when it is sent to
  the server.

## Level up (`data/level_up/`)
- `LevelUpState` is split like the wizard state: selection types, state fields, rules, validation
  and request building. `LevelUpSelectionActions` holds the selection actions of the controller.
- Ability caps: 20 or what a content pack sets (`abilityMaxScores`); `naturalScore` ignores items
  and overrides. A replacement of an invalid feat has no ability score improvement.
- `describeLevelUpError` takes an optional `l` (device locale otherwise).

## Controller and repository
- `Dnd5eCharacterController` is assembled from mixins in `controller/`: sheet actions (saved or
  pending approval), resource and rest actions, spell and class actions, and the activity log
  that tells the DMs what the character used (in the background, a failure never stops the
  sheet).
- `Dnd5eCharactersRepository` is assembled from `repository/`: sheet and companion, combat and
  resources, level up and spell preparation. A 202 answer is a `PendingApproval`.

## Class theme
- `ClassTheme.labelOf(l)` names the fallback theme through the catalog; the SRD classes keep the
  glossary name in `labelEs`.
