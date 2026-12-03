# Server localization

- User-facing text (validation messages, errors, emails, seeded display text) lives in
  `Resources/Strings.resx` of each project: English, the neutral culture and source of truth,
  plus `Strings.es.resx` with the Spanish translation.
- `Directory.Build.targets` turns every `Resources/Strings.resx` into a strongly typed internal
  class `<RootNamespace>.Resources.Strings`. Code reads `Strings.Key`, and
  `string.Format(Strings.Key, args)` for templates. The Domain uses the same mechanism without any
  package dependency.
- The UI culture comes only from `Accept-Language` (`en` or `es`, parent cultures accepted),
  falling back to English. The formatting culture is not changed, so numbers keep the format they
  had.
- Text read per request must be read when the message is built: FluentValidation messages use the
  `WithMessage(_ => ...)` overload, never a string fixed when the validator is created, and no
  message is kept in a `static readonly` field.
- Keys are `<Area><Element>` in PascalCase. Every key is used (`Strings.Key`) by its project and
  both files hold the same keys; a test checks both, and that fixed files keep no loose text.
- FluentValidation's own messages follow the request UI culture too (no fixed language manager
  culture).
- The server pages (`/admin`, `/set-password`, `/sessions/{id}`) are templates in `wwwroot`:
  `{{name}}` placeholders get HTML-encoded catalog text and the script reads its texts from the
  `/*texts*/{}` object, both filled per request from the browser's `Accept-Language`
  (`Endpoints/PageTexts.cs` maps each name to a `Strings` key).
- Every user stores a language (`Users.Language`, a tag like `es` or `es-AR`, matching
  `^[a-z]{2,3}(-[A-Z]{2})?$`, at most 35 characters). It is set explicitly by `PATCH /auth/me`
  (`language`; an empty string clears it) and by the admin on creation (`language`, or the admin's
  request language when absent) or in the users file. Initial setup, set-password and login only
  fill it from `Accept-Language` while it is empty and the header named a supported language. The
  app sends the first device locale once after login or a restored session when it differs.
- Every email renders in the recipient's stored language, never the sender's: setup emails (create,
  resend, import) and session emails (reminders, DM notices) fall back to English. The password
  reset email is the only one the recipient asks for, so it falls back to the request language and
  then English. `EmailCulture` switches `CurrentUICulture` only while the message is built.
- Messages that name pack content use its name in the request language, never the stored
  original: `CharacterTracker.SheetAsync` (and `LabelResourcesAsync`) fills the transient
  `Dnd5eCharacter.ResourceLabels` from the resource templates, and the "no uses left" errors read
  `LabelOf(resource)`.
- Sheet labels that name a class feature ("<feature> (level 9)" in breakdowns, resource sources,
  triggers and counters) use the feature's name in the request language: `CharacterSheetService`
  loads the `SheetCatalog` with the request texts before calculating, and `SheetCatalog.InputFor`
  hands the domain copies of the feature definitions renamed through `FeatureDefinition.Named`.
- Option and feat labels ("<feat> (level 4)", "<feat> (background)") use the option's name in the
  request language: `SheetCatalog.InputFor` passes `ChoiceEffects.Build` a name resolver. The parts
  they add to an ability score carry a stable key (`ChoiceEffects.PartKey`: option index plus level,
  or origin key), never shown, and `ChoiceValidity` subtracts a choice's own increase by that key,
  so prerequisite checks do not depend on the language.
- Subclass level grants ("<subclass> (level 3)") and the spellcasting group a subclass grants use
  the subclass name in the request language (`SheetCatalog.SubclassName`).
- Race and subrace trait labels ("<trait> (race)" of trait resources, and the source of trait
  triggers, counters, counter sources and counter actions) use the trait name in the request language
  (`SheetCatalog.TraitName`).
- Class resources (`classes[].resources`) carry the class name in the request language as their
  source (`SheetCatalog.NameOf`: the SRD classes from the catalog, pack classes from `localized`).
- Counter row labels ("<counter>: <row>", "<counter> (5+)") resolve the counter name and the row
  label through the request texts: `SheetCatalog.InputFor` puts them on `ChoiceEffects.Texts`,
  which `ChoiceEffects.CounterRowLabel` reads when the calculator applies the active rows.
- SRD skill, tool, race and subrace names come in Spanish from the base pack (`skills[].localized.es.name`,
  the `localized.es.name` of the `Tool` items and of the races and subraces, written by the SRD
  converter); the server has no other table of SRD terms. The origin choice that replaces a skill or
  tool held from another source ("…: instead of X" and its note) names it through the request texts.
- Race and subrace labels of the sheet (the size source, a subrace speed change, the source of origin
  grants and of lost proficiencies) use the race or subrace name in the request language:
  `SheetCatalog.InputFor` renames the `RaceInfo` and `SubraceInfo` it hands the domain
  (`SheetCatalog.RaceName`, `SheetCatalog.SubraceName`).
- Prerequisite reasons and checks name what they require (an option, a pact boon, a race or subrace,
  a cantrip, a subclass, a class) in the request language, never by its index: `PrerequisiteNames`
  loads every option, race, subrace, spell, subclass and class the prerequisites reference and resolves
  their names through the request texts. `ChoiceValidity` takes that resolver (`SheetCatalog.PrerequisiteName`
  in the sheet, `PrerequisiteNames.In` in the invalid choices and retraining planners), so a missing
  required option is named too.
  The level-up planner resolves its prerequisite names, the generated prerequisite text and the
  current pact boon ("you have <boon>") the same way, and so do the reasons of auxiliary classes. The
  origin feat reasons and the generated prerequisite text of auxiliary classes and subclasses in the
  class catalog detail use it too.
- Item enhancement resources (an enhancement option with `itemEffects.uses`) take the option's
  `localized` as their texts and its name in the request language as their source, so the resource
  name and its "no uses left" message follow the request language; the stored name stays the original.
- Level-up and origin plan options that are not options of a set (subclasses, spells, skills, tools,
  weapons, languages, race trait options) carry their source and `localized` (`PlannedOption.TextSource`,
  `PlannedOption.LocalizedJson`), so the plan names them in the request language; a spell keeps one
  paragraph of description. The fixed items of an origin group and the name of a race trait choice
  resolve the same way (`PlannedOriginChoice.FixedTexts`, `NameLocalized`).
- Invalid choices show the picked option by its name in the request language (`InvalidChoice.ShownName`,
  filled by `ChoiceValidity.Find` from its name resolver), also in the "Replace «<option>»" choice; the
  stored name is only the fallback when the option is gone. Content notices of the sheet (changed or
  removed class, subclass, race, subrace, background, spell or item) name present content through
  the request texts too.
- Stored choice names are resolved when read (`SheetCatalog.ChoiceName`): a level choice takes the name
  of its rule (class rule or option sub-choice) in the request language while the stored name still
  matches the rule's original, origin choices rebuild their generated name ("Skills (race)", the trait
  name) from the key, granted options read "Granted option", and a replacement stores an empty name that
  reads "Replacement". The picked items (`CharacterChoiceDto.selected`, `feat`) name options, skills,
  damage types, abilities and loaded spells through the request texts (`SheetCatalog.ChoiceItemName`).
  The stored name stays only as the fallback when the rule is gone or renamed. The sheet catalog loads
  the level choice rules of the character's classes for this.
- Validation messages of level-up, origin, invalid-choice and rest answers name the choice and the
  option in the request language: the planners put the request texts on each `PlannedChoice` and
  `PlannedOriginChoice` (`Texts`), and the messages read `ShownName` and `Shown(option)`.
- Tracking errors name the content in the request language: "no uses to restore" and "no recharge
  roll" read `LabelOf(resource)` (restoring an automatic resource always labels the resources first,
  also for the DM), the counter range error and the counter action "no uses" error resolve the counter
  or action name through `CharacterTracker.TextsAsync`, and spell casting and preparation errors name the
  spell through the request texts.
- The hit point parts of the sheet ("<class> 2 (d10…)") name a pack class in the request language:
  `SheetCatalog.InputFor` hands the domain each `ClassInfo` renamed with `SheetCatalog.ClassName`.
- The item enhancement feature of the sheet (`itemEnhancementFeature`: feature name, option names and
  descriptions) and the enhancement validation errors (option, required option, feature and item names)
  use the request texts (`ItemEnhancementPlanner` takes `IContentTextSource`).
- The fixed and known items of a level-up choice and the answers shown in the origin plan (`selected`,
  `feat`) keep their stored originals (they are written back as picks) and get their names in the
  request language only in the DTO (`PlannedChoice.ItemTexts`, `PlannedChoice.ItemDto`,
  `PlannedOriginChoice.ItemDto`).
- Companion stat parts that name the owner's class ("<class> level") use the class name in the request
  language (`CompanionOwner.ClassName`), never a pack class index.
- The origin cantrip choice names its spell list class in the request language ("From the <class>
  list"), also for a pack class, and a cantrip without description reads the catalog text
  `CharOriginCantripDescription`.
- Sheet patch errors name classes (a disabled class, an auxiliary class with more than one level), the
  ability score method and the hit point mode in the request language, never by index.
- Entity errors (lost, blocked, no replacement, healing excluded, no hit dice repair) name an entity
  that keeps its rule's name in the request language (`EntityPlanner.ShownNameAsync`); a name the player
  gave stays as is. Short rest hit dice errors name the class in the request language
  (`EntityPlanner.ClassNameAsync`; the direct short rest checks the dice before the domain does).
- Entity slot and toggle errors (slot full, item not allowed, toggle blocked) name the slot and the
  toggle in the request language: `EntitySlots` hands the domain a copy of the rule with translated
  slot and toggle names; a slot without a name falls back to its key.
- The campaign content pack list and its "requires" error name packs in the request language (the
  pack's `localized` name, as in the catalog sources).
- Applied item enhancements ("<enhancement> (<item>)" bonus parts, the item's enhancement list) and
  entity upgrades ("<upgrade> (level 3)" parts, the upgrade list) carry the option name in the request
  language (`ItemEnhancementEffects.For` and `EntityUpgrades.Collect` take a name resolver).
- Option costs (`optionCosts` of the sheet, `cost` of plan options) name the option and the resource
  in the request language: the automatic resource template's translation first, then the stored
  resource name.
- Sheet skills (`sheet.skills[].name`) come in the request language: `SheetCatalog.InputFor` renames the
  `SkillInfo` it hands the calculator with the skill's `localized` name.
- The origin choices of the catalog race, subrace and background details name their skill, tool and
  cantrip options in the request language (`OriginOptionNames`).
