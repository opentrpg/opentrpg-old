# Testing content packs (Dnd5e API tests)

Notes for `server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests/ContentPacks`. Every pack used by these tests is fictitious
and built from JSON in a `*Pack` helper; each test imports it into its own database through the content pack endpoints.

## Real packs

- `PrivateCorePackTests` validates the operator's private core rules pack (`content-packs/private-core.json` at the
  repository root, never committed, see `docs/content-packs.md`); the pack id is read from the file. Without the file the test passes without checking anything.
  When present it must import without errors and every content kind (subclasses, level choices, subraces,
  backgrounds, spells, feats, trinket table) must reach the catalog and the level-up wizard.
- `PrivateThirdPartyPackTests` does the same for `content-packs/private-third-party.json`: it imports the pack,
  enables it in a campaign, creates a character per new class, race and subrace as the creation wizard does (first
  valid option of every decision) and raises it from level 1 to 20 through the level-up wizard, resolving forced
  steps (spell preparation, companions) after each level. The sheet must answer 200 with no pending or invalid choices.
  Every auxiliary level is taken once by a caster that meets its prerequisites. An SRD character of a campaign that
  does not enable the pack must produce the same sheet as before the import. The test names no class or race.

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
- `localizedNames` are validated (language code, one line of at most 100 characters), travel next to the original
  name and are found by item search together with the glossary indexes; short terms do not match the language codes.
- Trinket tables: pure SRD has none; a second pack can redefine a roll and re-importing the first takes it back;
  deleting a pack removes its entries. Draft trinkets go to the inventory as the catalog item or a custom one.
- Requirements: each 5e prerequisite becomes a core requirement with a state; prose-only prerequisites are judged by
  the DM and do not make an option ineligible; the structured state matches the wizard eligibility.
- Multiclass caster level of a third caster is floor(level / 3); a class that already casts cannot take subclass casting.
