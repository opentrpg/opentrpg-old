# Testing content packs (Dnd5e API tests)

Notes for `server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests/ContentPacks`. Every pack used by these tests is fictitious
and built from JSON in a `*Pack` helper; each test imports it into its own database through the content pack endpoints.

## Real packs

- `PrivateCorePackTests` validates the operator's private core rules pack (`content-packs/private-core.json` at the
  repository root, never committed, see `docs/content-packs.md`). Without the file the test passes without checking anything.
  When present it must import without errors, and every content kind must reach the catalog and the level-up wizard.
- `PrivateThirdPartyPackTests` does the same for `content-packs/private-third-party.json`: it imports the pack,
  enables it in a campaign, creates a character per new class, race and subrace as the creation wizard does (first
  valid option of every decision) and raises it from level 1 to 20 through the level-up wizard, resolving forced
  steps (spell preparation, companions) after each level. The sheet must answer 200 with no pending or invalid choices.
  Every auxiliary level is taken once by a caster that meets its prerequisites. An SRD character of a campaign that
  does not enable the pack must produce the same sheet as before the import. The imported class, race and subrace
  counts must match the file.

### Discovery instead of names

The public repository names only SRD or invented content, so both tests read the pack file at runtime
(`System.Text.Json`) and pick what they check from it; they never name an element of the pack. Only SRD indexes
(classes, the SRD subclass level of each class, abilities, skills, SRD races, spells and creatures) appear literally.

- Import: the pack id comes from the file; the import counts (subclasses, feats, spells, backgrounds, races, subraces,
  race extensions, trinkets, roll tables) equal what the file declares, and options and level choices are at least
  the declared ones.
- Catalog: every declared subclass is listed by its class with `source` = pack id and the `<packId>-` prefix; the first
  subrace keeps its ability bonuses, traits, speed and grants; races extended with a height and weight table expose it;
  the first background keeps its fixed skills and personality table sizes, and the pack backgrounds count matches; the
  first spell keeps level, school, concentration and classes; the first expanded spell list shows on the spell; the
  trinket rolls match.
- Wizard (only for subclasses of SRD classes, each check skipped when the pack has no such element): the first subclass
  with a level 3 `OptionSet` choice, and the first one whose options declare a `cost`, are reached by levelling up: the
  choice is planned with `required` = `choose`, the option count of a closed set and the declared costs, the other
  choices of that level are planned, the first eligible options apply, and the feature resources reached appear on the
  sheet with their maximum and recharge. Pack feats are all offered at the next ability score improvement (feats
  without prerequisites eligible, an initiative modifier previewed); the first subclass granting spells has them always
  prepared from their level; the first subclass with spellcasting gets its ability and known counts on the sheet and
  its next spell choices; the first early subclass choice of a level 1 subclass class is planned for a character
  without subclass; the first companion feature asks for a companion within its filter.

## Fictitious pack helpers

- `CreationPack`: creation and level-up gaps: exotic weapon categories, firearms and bombs,
  multiclass prerequisites with alternatives and growing multiclass proficiencies, option and subclass
  prerequisites, options granted without spending a choice, choices nested in options and feats, heritage feats,
  creation-only and starter feats, casting without slots (spends a resource and hit points), ritual-only casters,
  subclass pact or table casting and auxiliary levels (never a starting class, one level at most).
- `ResourcesPack`: combined resource maximums (table plus formula), recharge on initiative, recharge dice, trait
  resources, spells granted with their own ability, spell tags, repeatable feats, feats that lose a saving throw.
- `SheetRulesPack`: formula modifiers, own armor class, critical range, passives, ability maximum, speeds, death
  saves, hit dice, spell DC and attack bonuses, defenses, natural weapons, double weapons, firearms and bombs.
- Each helper is a partial class: the pack JSON lives in its own `*.Items.cs` / `*.Options.cs` files and the tests copy and break it on purpose.

## Behaviours worth remembering

- Imported packs start disabled; only the DM enables them in a campaign. A campaign cannot enable a pack without the
  packs it requires, and a pack other packs require cannot be deleted before them.
- Disabling a pack keeps what characters already have resolving (the feat is flagged); a class already taken keeps
  levelling up, a new one must be enabled.
- Re-importing the same version replaces the content; re-importing the SRD resets its items and pack overrides are
  applied again. With two packs overriding the same item the latest installed wins; deleting it brings the first back.
- Unknown JSON properties are reported with their path; indexes already used by another source and reserved ids are
  rejected. Racial fields are rejected outside races.
- Companions: a creature filter (types, challenge rating, size) or a closed creature list; every stat is a formula
  over the owner and the creature (familiar, thralls and cohort packs); hit dice follow the owner's hit point mode;
  improvements follow the owner's ability score improvement choices; a long rest restores them; a player change of
  creature, ability or archetype needs DM approval, the DM acts directly. Turn, command cost, behaviour without orders
  and spell channel are declared data (`CompanionControlPackTests`); the counters shared per round are spent through
  the resource route and recovered only by a new round of the encounter.
- Resource spending through the usual endpoint needs no approval; a resource info button opens the feature that grants it.
- Expertise choices must refer to skills the character has; a language choice without `from` lists the catalog
  languages the character does not speak.
- Height and weight: a null clears the value, an absent field keeps it; mixed with other fields, height and weight
  apply at once and the rest goes to the DM.
- `localized` (`LocalizedPackTests`): one translated element per type, resolution by `Accept-Language` (region falls back
  to the base language, unknown languages get the original), `language`/`original` in the DTOs, a pack written in Spanish,
  the per-language limits and error paths, and the element hash that ignores translations.
- Trinket tables: pure SRD has none; a second pack can redefine a roll and re-importing the first takes it back;
  deleting a pack removes its entries. Draft trinkets go to the inventory as the catalog item or a custom one.
- Requirements: each 5e prerequisite becomes a core requirement with a state; prose-only prerequisites are judged by
  the DM and do not make an option ineligible; the structured state matches the wizard eligibility.
- Multiclass caster level of a third caster is floor(level / 3); a class that already casts cannot take subclass casting.
