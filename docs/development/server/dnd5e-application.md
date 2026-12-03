# D&D 5e application layer and routes (Systems.Dnd5e.Application and .Api)

- Every route of the module lives under `/api/v1/systems/dnd5e`. Character and campaign routes answer 404
  when the campaign belongs to another game system. Catalog routes accept `?campaignId=` (the caller must
  be a member, 404 otherwise): the request then sees the SRD, the packs the campaign enabled and its
  homebrew; without it, the SRD and every imported pack.
- The SRD base pack embedded in the module (`seed/srd-5.1.pack.json`) is imported once per version as the
  base content pack of the system, in one transaction. The currency denominations and the SRD document
  description are read when the system info is requested, so they follow the request culture.
- Catalog: trinkets and roll tables only come from content packs, so they are empty on a pure SRD
  instance. A trinket whose item is no longer in the catalog is left out. Item detail shows SRD items to
  any user and homebrew items only to members of their campaign (404 otherwise). Item search takes
  `alsoIndexes` (comma-separated catalog indexes that match too, used for the glossary matches of a
  Spanish search, ADR 0013) and `group` (`simple`, `martial`, `exotic`, `firearm`, `bomb`).
- Class fixed tool proficiencies are resolved from the proficiency texts: an entry that is an item index,
  or whose index form ("Thieves' Tools" to `thieves-tools`) is one, is a tool; armor and weapon groups are
  left out.
- The first class's armor, weapon and tool proficiencies are added as `Class` rows by the sheet patch
  (`FirstClassProficiencies`) while the character is a draft, or when the patch changes its first class
  (the old class's rows go). Each text is an armor key (`ProficiencyKeys.NormalizeArmor`), a weapon
  group, or a catalog item found by its index form or singular ("Hand crossbows" to `crossbow-hand`),
  kept as the item index (a weapon or a tool); other texts are left out. A multiclass adds its
  `multiclassing.proficiencies` on level-up instead.
- Race height and weight: height = base + height roll (inches); weight = base + height roll times weight
  roll (pounds). Modifiers are dice expressions ("2d10") or a whole number.
- Origin choices of races, subraces and backgrounds are saved with `PUT /characters/{id}/origin-choices`.
  The level 1 class choices (fighting style, expertise...) are asked with them (`class.*` keys). An NPC
  without a class (a quick NPC) enters play without answering them and makes them later from its sheet.
- Grant groups (`skills`, `languages`, `tools` of an origin element) are planned one choice per group
  (`OriginChoicesPlanner.Groups`). The fixed part is recorded by `RecalculateAsync` as
  `<prefix>grant.<kind>.<groupKey>` (`Dnd5eCharacter.SyncGroupGrants`, next to the race trait grants);
  a fixed entry the character already holds from another source (a non-origin proficiency, or the
  same entry recorded by an origin element ranked before it: race, subrace, background) adds a
  `<key>.instead` pick. The rank, not the source stored on the shared proficiency row, decides who
  asks: a sheet patch replaces the rows and reapplies the origin choices in storage order. A save
  drops `.instead` picks the plan no longer has and ignores answers to them and to choices with
  `choose` 0. Options given by
  another group are not selectable, and one save rejects the same entry picked in two choices.
- Option and feat choices with `fixed` add the entries not yet held for that key to the resolved
  selection (`PlannedChoice.FixedPending`), also without an answer when `choose` is 0; they are never
  offered as options nor listed as known for replacement.
- Replacing a `Skill`, `SavingThrow`, `Weapon`, `Language` or `Tool` pick (level-up or rest) removes the
  replaced class proficiency unless it gained expertise.
- Spell damage dice and types describe the lowest level; several types are joined with " + ". Subclass
  spell expansions label the spell as an expanded list of that subclass.
- Encounter (DM only, except that a member reads their own combatants and sets the initiative of
  their own characters; a DM sets anyone's): characters keep their vitals on their sheet,
  creatures keep theirs in the encounter. Without an attitude, creatures are enemies, NPCs neutral and player characters allies.
  `characterIds` adds several active characters in one write and skips those already fighting. Hit
  point changes apply in this order: exact values (an undo), temporary hit points keeping the higher,
  then damage (temporary hit points first, never below 0) or healing (up to the maximum).
- Rests: a short rest names the hit dice to spend per class, which cannot exceed the remaining ones;
  approval spends what remains then. A long rest spends none.
- Item enhancements: a player whose character has the enhancement feature applies the options of its sets
  directly, within the options per item of its level and their prerequisites. Without the feature the
  change goes to the DM as an `ItemEnhancement` change request. DMs and owners of drafts apply directly.
  Options must exist in the campaign catalog, be enhancements and apply to that kind of item.
- Sheet edits approved from a change request come from the owner of an active character, who cannot
  prepare spells that way, so the spell preparation is kept.
- The roster loads characters without tracking, takes their equipped gear from `IEquippedGearProvider`
  (backed by the inventory) and loads the catalog once for all of them.
- Catalog links in texts (`[[type:index]]`, see `docs/content-packs.md`, "Text format"): the stored text is
  never rewritten. `CatalogLinkLabelFilter`, on the whole `/api/v1/systems/dnd5e` group, serializes a JSON
  response body; when a string holds a link without label it asks `CatalogLinkLabels` (Application) for the
  names, one query per link type for the whole response, and answers the rewritten body with the same status
  (`[[type:index|<name>]]`, the index when the target is gone). Responses without such links are returned
  untouched. Lore links (`[[slug]]`, no type) never match. `ListLinkNamesAsync` returns each target's name with its
  `Source` and `LocalizedJson`, and `CatalogLinkLabels` resolves it through `ContentTexts` for the request languages;
  strings under an `original` object resolve for that object's `language` instead, so originals keep original names.
- Labelling stays a second pass over the serialized body instead of joining the per-handler text resolution: the
  handlers resolve fields synchronously in dozens of DTO builders, and labelling needs one batched query per link
  type for the whole response, which only a pass over the finished body can gather.
- `GET /catalog/options/{index}` is the detail of a feat or option (`OptionDetailDto`), the target of the
  `feat` and `option` links; 404 when unknown.
