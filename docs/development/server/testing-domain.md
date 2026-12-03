# Domain tests and the SRD pack tool

## Domain test projects

- `OpenTrpg.Core.Domain.Tests` covers campaigns, lore, messages and sessions of the core domain.
- `OpenTrpg.Systems.Dnd5e.Domain.Tests` covers the D&D 5e domain: characters, items and rule flags.
- Large test classes are `partial` and split by topic (`CharacterTests.Combat.cs`, `ItemModifierTests.Sheet.cs`...). Fixtures and helpers stay in the main part of each class.
- `SrdFeatures` reads the class and subclass feature resources and modifiers from `seed/srd-5.1.pack.json`; `TestCatalog.Sheet` passes them as choice effects, so sheet, combat and resource tests check the shipped SRD data (unarmored defense, martial arts, class resources).
- `TestCatalog` holds SRD 5.1 catalog data the character tests need (full and multiclass caster tables, warlock levels 1-5); `TestItems` holds SRD-like item templates for the inventory and shop tests. Both ship small fixed dice rollers that cycle through the values they are given.
- Test inputs written in Spanish (character and item names) are plain data.

Behaviour worth knowing when reading the tests:

- Combat: an attack uses Dexterity for finesse and ranged weapons, Strength otherwise; thrown melee weapons use Strength. Class actions (rage, lay on hands, divine smite, arcane recovery, natural recovery) spend resources and reject impossible requests; arcane recovery restores at most half the class level (rounded up) in slot levels, never above 5th level.
- Hit points: rolled hit points replace the average of their level; a manual maximum is a final part; companion stats are formulas over the owner and the creature with one breakdown part per term, and hit dice count half the die plus one (as fixed level-up hit points) or the rolled total entered for that dice count.
- Multiclass caster level: full casters count their level, half casters half (rounded down), subclass casters a third; warlock pact slots never merge into the multiclass table.
- Race and subrace grants are removed when the race changes or the pack that added them is uninstalled; a grant never takes over a proficiency a class already gave.
- Level choices (feats, fighting styles, ability score improvements) are sheet breakdown parts; replaced picks stop being active.

## SrdPack tool (`server/tools/SrdPack`)

Converts the SRD 5.1 dataset into the base content pack of the D&D 5e module (format 1, see `content-packs.md`).

- Run from `server/`: `dotnet run --project tools/SrdPack [-- --seed <dir> --out <file>]`. Defaults are `src/Systems/Dnd5e/seed/srd` and `src/Systems/Dnd5e/seed/srd-5.1.pack.json`. The server directory is the nearest ancestor of the working directory containing `OpenTrpg.slnx`.
- The pack version is `5.1.<n>`: `<n>` stays when the content is the same as the existing file's and grows by one when it changes, so running the tool again without changes leaves the file as it is and instances re-import only real changes.
- `SrdDataset` reads the 5e-database snapshot (a6212beb of 2026-10-02) tolerantly (missing fields become null or empty) and maps it to catalog rows. `PackWriter` writes every value the rows carry so importing the pack gives back the same rows; the conversion fails instead of dropping data it cannot express. `SrdCreatures` reads every monster of the monsters file (`5e-SRD-Monsters.json`).
- Data the dataset lacks lives in the tool: multiclass spellcaster contribution (no third-caster subclasses in the SRD, so those classes are 0), alternative starting wealth, equipment pack contents, racial resistances, the Concentration condition text, the class resources of the SRD features (`SrdClassResources`), and `SrdItemModifiers` (structured numeric modifiers; conditional effects such as Bracers of Defense are simplified to the bonus and the description keeps the full rule).
- `SrdSpellCategories` derives a spell category from the data (healing at slot level, damage, saving throw) and corrects it with a curated table that wins over the derivation (for buffs, defenses, summons and misses such as `light`).
- Levels with an Ability Score Improvement come from the `asi` level choices; the dataset's own running count is wrong for the rogue, so it is only checked. The dataset files `supreme-healing` without its subclass, so the pack follows the level listing.
- `Api.Tests/SrdPackEquivalenceTests` guards that the committed pack equals what the tool generates.
