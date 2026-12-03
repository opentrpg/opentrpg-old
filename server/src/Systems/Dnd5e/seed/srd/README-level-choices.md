# Level choices (SRD 5.1)

Two files written by hand from the SRD 5.1 that feed the level-up wizard. They only contain SRD 5.1
material (CC-BY 4.0). Everything exclusive to the Player's Handbook (non-SRD subclasses, feats except
Grappler, maneuvers, totem spirits, elemental disciplines, the ranger's and Circle of the Land's
Underdark land...) arrives through **content packs in format v2** (`docs/content-packs.md`,
`optionSets[]` and `levelChoices[]`), which live only in each instance's database.

> This work includes material taken from the System Reference Document 5.1 ("SRD 5.1") by
> Wizards of the Coast LLC, licensed under the Creative Commons Attribution 4.0 International
> License.

## `option-sets.json`

`{ "sets": [ { "setId", "name", "options": [Option] } ] }`

| `Option` field | Type | Meaning |
| --- | --- | --- |
| `index` | `string` | Unique across the whole file. If the feature exists in `5e-SRD-Features.json`, its index is used as is. |
| `name` | `string` | Short SRD name in English ("Defense", "Colossus Slayer"). |
| `description` | `string[]` | Paragraphs of the SRD text in English. |
| `prerequisitesText` | `string?` | Literal SRD prerequisite ("Prerequisite: 5th level, Pact of the Blade feature"). |
| `prerequisites` | `object?` | Structured version: `minLevel` (class level), `pactBoon` (boon index), `cantrip` (cantrip index), `abilities` (`{ "str": 13 }`), `races` (race indices, one is enough), `proficiency` (`{ "armor": ["heavy"], "weapon": ["martial"] }`, all of them) and `spellcasting` (`true`: cast at least one spell). See `docs/content-packs.md`. If `prerequisitesText` is missing, the wizard generates one in the interface language from these fields. |
| `modifiers` | `Modifier[]` | Numeric effects only; `[]` if the option is text only. |
| `abilityIncrease` | `object?` | Ability score increase: `{ "amount": 1, "from": ["str", "dex"] }` (empty `from` = any). No SRD option uses it; intended for feats in packs. |
| `grants` | `object?` | `{ "skills": ["deception"], "cantrips": ["..."], "spells": [{ "index": "hold-person", "minLevel": 3 }] }`. `minLevel` (optional) is the class level from which it is granted. The server also supports `armor`, `weapons`, `tools`, `languages` and `savingThrows`. |
| `resource` | `object?` | Resource with limited uses: `{ "key", "name", "max": 1, "recharge": "ShortRest" \| "LongRest" }`. `max` can be an integer or a formula as text. |

`Modifier`: `{ "kind", "target", "value", "condition"? }`. `kind` ∈ `AbilityBonus`, `AbilitySet`,
`SaveBonus`, `SkillBonus`, `ArmorClassBonus`, `AttackBonus`, `DamageBonus`, `SpeedBonus`,
`HitPointsMaxBonus`, `InitiativeBonus` (the same as item modifiers).
`condition` is omitted if the bonus is unconditional; closed vocabulary:

| `condition` | Applies when… |
| --- | --- |
| `wearingArmor` | wearing armor (Defense). |
| `rangedWeapon` | attacking with a ranged weapon (Archery). |
| `oneHandedMeleeNoOtherWeapon` | wielding a one-handed melee weapon and no other weapon (Dueling). |
| `twoHandedMelee` | attacking with a two-handed melee weapon. |
| `twoWeaponFighting` | attacking with the second weapon when fighting with two weapons. |

Sets: `fighting-styles` (6), `eldritch-invocations` (32), `metamagic` (8), `pact-boons` (3),
`favored-enemies` (14), `natural-explorer-terrains` (7), `druid-lands` (7), `hunter-3` (3),
`hunter-7` (3), `hunter-11` (2), `hunter-15` (3), `dragon-ancestors` (10), `feats` (1, `grappler`).

**Fighting styles:** the dataset duplicates each style per class. The common set uses the paladin's
indices (`fighting-style-defense`, `-dueling`, `-great-weapon-fighting`, `-protection`) and adds
`fighting-style-archery` and `fighting-style-two-weapon-fighting`. The dataset's
`fighter-fighting-style-<x>` and `ranger-fighting-style-<x>` features are equivalent to
`fighting-style-<x>`.

## `level-choices.json`

`{ "rules": [Rule] }`, one rule per (class, subclass, level, `key`).

| Field | Meaning |
| --- | --- |
| `classIndex`, `subclassIndex` | Class; SRD subclass that gives the choice, or `null` for the base class. |
| `level` | Class level at which it is chosen. |
| `key`, `name` | Stable identifier and English name of the feature. |
| `kind` | `Subclass`, `OptionSet`, `AsiOrFeat`, `Expertise`, `Skill`, `Language`, `Tool`, `CantripsKnown`, `SpellsKnown`, `SpellbookSpells`, `Custom`. |
| `setId` | Set from `option-sets.json` (in `OptionSet` and in `Custom` with a set). |
| `choose` | How many new choices this level gives. |
| `from` | Allowed subset of the set's indices, or `null` (the whole set). |
| `replaces` | `true`: **from this level, at each class level one can be replaced** of those already known (bard, sorcerer, warlock and ranger spells; invocations). |
| `cumulative` | `true`: adds to what was chosen at earlier levels (invocations, metamagic, enemies and terrains). |
| `note` | Clarification for the interface. |
| `filter` | Optional, for spells: `spellList` (`bard`, `warlock`, `druid`... or `any`), `spellLevels` (`[6]`), `maxSpellLevelBySlots` (level with available slots), `source` (`spellbook`, `known`, `list`), `cantripsOnly`; for `Expertise`, `tools` (tool proficiencies also offered, `["thieves-tools"]` for the rogue). |

- `CantripsKnown` and `SpellsKnown` are **increments** over the previous level, derived from
  `5e-SRD-Levels.json`. Level 1 choices (skills, equipment, starting cantrips and spells) belong to
  character creation and are not here. When **multiclassing** into a spellcasting class, the planner
  (`LevelUpPlanner`) generates that class's level 1 choices itself from the table: `cantrips` (known
  cantrips), `spells-known` (known spells) or `spellbook` (the wizard's six starting spells).
- The choices of a subclass that was chosen late (or that was set at character creation without
  answering them, like the level 1 sorcerer's draconic ancestry) are **recovered** at the next level
  up. `LevelUpWalkthroughTests` walks the twelve classes from 1 to 20 and checks that each level asks
  for what the SRD grants.
- Bard 10, 14 and 18: the +2 known spells are Magical Secrets (`magical-secrets`, any list); there is
  no other known-spells rule at those levels.
- `Custom`: `circle-land` (Land druid, set `druid-lands`, asked at level 2), `spell-mastery` and
  `signature-spells` (wizard, from the spellbook).
- Not automated (noted in `note`): the three cantrips of Pact of the Tome, the Book of Ancient
  Secrets rituals and the language of each favored enemy.

## Discrepancies with the dataset

The SRD text is followed, not the tables of `5e-SRD-Levels.json`:

- Warlock invocations: the dataset adds the 3rd at level 4 and the 4th at 6; the text gives them at
  5, 7, 9, 12, 15 and 18.
- Metamagic: the dataset marks the 4th option at level 16; the text gives it at 17.
- The rogue's ability score improvements in the dataset are not monotonic; 4, 8, 10, 12, 16 and 19
  are used.
- The per-land texts of `circle-of-the-land-<land>` in the dataset repeat the circle's introduction;
  here the description is the Circle Spells one plus that land's spell list.
