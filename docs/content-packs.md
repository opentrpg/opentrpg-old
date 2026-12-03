# Content packs

The repository only includes the SRD 5.1 (CC-BY 4.0). Each instance can extend its catalog with
**content packs**: JSON files that the administrator creates from material they own and imports
into their server. A pack can contain a whole book: complete classes, subclasses, feats, races,
backgrounds, items (firearms included), spells, creatures, conditions, rules documents and
vocabularies. See [ADR 0007](ADR/0007-private-content-packs.md).

> **Never commit them.** Packs often contain copyrighted material. Keep them outside the
> repository or in `content-packs/`, which is in `.gitignore`. Every pack in this document
> ("Sample Echoes", "Sample Lands"...) is fictitious.

This document describes **format 1** (`"formatVersion": 1`), the only one the server accepts. Any
other value is rejected with `formatVersion: Unsupported format version; only 1 is supported (convert the pack to the current format).`.
[`docs/content-pack.schema.json`](content-pack.schema.json) describes the same format as a JSON Schema for
editors, and [`opentrpg-pack-validate`](#validating-a-pack-without-a-server) checks a pack without a server.

## Base pack, per-campaign activation and dependencies

- **Base pack.** The SRD is the base pack of the D&D 5e system (`id` `srd`): it is always active in
  every campaign and cannot be deleted or replaced. It is a format 1 pack like the others,
  embedded in the server ([see below](#the-srd-as-base-pack)).
- **Other packs.** Every other pack, the project's own included, is an ordinary pack: an administrator
  imports it and a DM enables it per campaign. Without name tables (`npcNames`) in the campaign the app
  does not offer the NPC name generator.
- **Per-campaign activation.** An imported pack is **not active in any campaign**. The Owner or
  a DM of each campaign chooses which packs it uses (`PUT /api/v1/campaigns/{id}/content-packs`). Within
  a campaign, the creation wizard, origin choices, level-up, spell preparation, substitutions, the
  shop, the stash and the item search only offer the SRD, the active packs and the campaign's
  homebrew.
- **Deactivating breaks nothing.** What a character already has (class, subclass, race, spells,
  inventory items) keeps resolving even if its pack is deactivated. Options and feats chosen from
  a deactivated pack appear in `invalidChoices` with `code: "pack-disabled"` ("This content belongs to a pack that is disabled in the campaign.")
  so the player can replace them. A sheet edit cannot **add** content from a deactivated pack.
- **Compendium.** The `GET /api/v1/systems/dnd5e/catalog/*` routes show everything imported; with
  `?campaignId=<id>` (campaign members only) they show only what is active in it.
- **Dependencies.** A pack that extends content from another pack (e.g. subclasses for a class
  from another pack) declares it in `requires`. The importer only lets the pack see the SRD, the
  packs in `requires` (already imported) and the pack itself; a campaign cannot activate a pack
  without also activating the ones it requires (`400 missing-requirement`), and a pack that
  others require cannot be deleted (`409 required-by`).

## Fictitious example

A pack with a complete 20-level class with its own spell slot table, a
resource that comes from `classSpecific`, and a subclass; a feat, a race, a firearm with its
ammunition, two spells, a creature, a condition, a rule and two vocabularies:

```json
{
  "$schema": "./content-pack.schema.json",
  "formatVersion": 1,
  "system": "dnd5e",
  "id": "sample-echoes",
  "name": "Sample Echoes",
  "version": "3.0.0",
  "edition": "First",
  "releasedOn": "2026-03-14",
  "defaultProvenance": { "book": "Sample Echoes", "edition": "1" },
  "classes": [
    {
      "index": "sample-echoes-echo-weaver",
      "name": "Echo Weaver",
      "hitDie": 8,
      "savingThrows": ["int", "cha"],
      "proficiencies": {"armor": ["Light Armor"], "weapons": ["Simple Weapons"], "tools": []},
      "skillChoices": {"choose": 2, "from": ["arcana", "history", "insight", "perception", "performance"]},
      "startingEquipmentText": "A dagger, a flute and an explorer's pack.",
      "multiclassing": {"prerequisites": {"int": 13}, "proficiencies": {"armor": ["Light Armor"], "skills": 1, "skillsFrom": "class"}},
      "spellcasting": {
        "ability": "int",
        "progression": "table",
        "preparation": "prepared",
        "ritual": true,
        "focus": "A tuning fork",
        "cantripsKnown": {"1": 2, "4": 3, "10": 4},
        "slots": {
          "1": [2],
          "2": [3],
          "3": [4, 2],
          "5": [4, 3, 2],
          "7": [4, 3, 3, 1],
          "9": [4, 3, 3, 2, 1],
          "11": [4, 3, 3, 3, 2],
          "13": [4, 3, 3, 3, 2, 1],
          "15": [4, 3, 3, 3, 2, 1, 1],
          "17": [4, 3, 3, 3, 2, 1, 1, 1],
          "19": [4, 3, 3, 3, 3, 2, 1, 1, 1]
        }
      },
      "spellList": ["sample-echoes-whisper", "sample-echoes-wave", {"class": "wizard"}],
      "subclassFlavor": "Choir",
      "subclassLevel": 2,
      "description": ["Fictitious class: musicians who keep echoes and give them back as magic."],
      "levels": [
        {
          "level": 1,
          "classSpecific": {"echoes": 2},
          "features": [
            {
              "index": "sample-echoes-resonant-echo",
              "name": "Resonant Echo",
              "description": ["Sample text: you repeat the last sound you heard in your own voice."]
            }
          ]
        },
        {
          "level": 2,
          "classSpecific": {"echoes": 2},
          "features": [
            {
              "index": "sample-echoes-harmony",
              "name": "Harmony",
              "description": ["Sample text: you choose the choir you resonate with."]
            }
          ]
        },
        {
          "level": 3,
          "classSpecific": {"echoes": 2},
          "features": [
            {
              "index": "sample-echoes-pulse",
              "name": "Pulse",
              "description": ["Sample text: you feel the pulse of combat: +1 to initiative."],
              "modifiers": [{"kind": "InitiativeBonus", "value": 1}]
            }
          ]
        },
        {"level": 4, "classSpecific": {"echoes": 2}},
        {"level": 5, "classSpecific": {"echoes": 3}},
        {
          "level": 6,
          "classSpecific": {"echoes": 3},
          "features": [{"index": "sample-echoes-double-echo", "name": "Double Echo", "description": ["Sample text."]}]
        },
        {"level": 7, "classSpecific": {"echoes": 3}},
        {"level": 8, "classSpecific": {"echoes": 3}},
        {"level": 9, "classSpecific": {"echoes": 3}},
        {"level": 10, "classSpecific": {"echoes": 3}},
        {
          "level": 11,
          "classSpecific": {"echoes": 4},
          "features": [{"index": "sample-echoes-greater-echo", "name": "Greater Echo", "description": ["Sample text."]}]
        },
        {"level": 12, "classSpecific": {"echoes": 4}},
        {"level": 13, "classSpecific": {"echoes": 4}},
        {"level": 14, "classSpecific": {"echoes": 4}},
        {"level": 15, "classSpecific": {"echoes": 4}},
        {"level": 16, "classSpecific": {"echoes": 4}},
        {"level": 17, "classSpecific": {"echoes": 5}},
        {"level": 18, "classSpecific": {"echoes": 5}},
        {"level": 19, "classSpecific": {"echoes": 5}},
        {
          "level": 20,
          "classSpecific": {"echoes": 5},
          "features": [{"index": "sample-echoes-eternal-voice", "name": "Eternal Voice", "description": ["Sample text."]}]
        }
      ],
      "resources": [{"key": "sample-echoes-echoes", "name": "Echoes", "max": "classSpecific:echoes", "recharge": "ShortRest"}],
      "subclasses": [
        {
          "index": "sample-echoes-dawn-choir",
          "name": "Dawn Choir",
          "description": ["Fictitious subclass."],
          "levels": [
            {
              "level": 2,
              "features": [
                {
                  "index": "sample-echoes-dawn-voice",
                  "name": "Dawn Voice",
                  "description": ["Sample text."]
                }
              ]
            }
          ]
        }
      ]
    }
  ],
  "feats": [
    {
      "index": "sample-echoes-keen-ear",
      "name": "Keen Ear",
      "category": "Senses",
      "description": ["Sample text: +2 to initiative."],
      "modifiers": [{"kind": "InitiativeBonus", "value": 2}]
    }
  ],
  "optionalRules": [
    {
      "index": "sample-echoes-inspiration",
      "kind": "inspirationStack",
      "name": "Stacked inspiration",
      "description": ["Inspiration points stack."],
      "parameters": [{ "index": "max", "name": "Maximum", "min": 2, "max": 5, "default": 3 }]
    }
  ],
  "races": [
    {
      "index": "sample-echoes-resonant",
      "name": "Resonant",
      "speed": 30,
      "size": "Medium",
      "abilityBonuses": [{"ability": "int", "bonus": 2}],
      "languages": ["Common"],
      "traits": [
        {
          "index": "sample-echoes-glass-ear",
          "name": "Glass Ear",
          "description": ["Sample text."]
        }
      ]
    }
  ],
  "items": [
    {
      "index": "sample-echoes-hand-thunder",
      "name": "Hand Thunder",
      "rarity": "Common",
      "costCp": 25000,
      "weightLb": 3,
      "description": ["Fictitious firearm."],
      "weapon": {
        "category": "martial",
        "range": "ranged",
        "damage": "1d10",
        "damageType": "piercing",
        "properties": ["loading"],
        "rangeNormal": 30,
        "rangeLong": 90,
        "special": "Sample text: it jams on a 1 or a 2."
      },
      "firearm": {"reload": 1, "misfire": 2}
    },
    {"index": "sample-echoes-echo-bullet", "name": "Echo Bullet", "costCp": 20, "weightLb": 0.1, "ammunition": true}
  ],
  "spells": [
    {
      "index": "sample-echoes-whisper",
      "name": "Whisper",
      "level": 0,
      "school": "enchantment",
      "castingTime": "1 action",
      "range": "30 feet",
      "components": ["V"],
      "duration": "Instantaneous",
      "description": ["Fictitious cantrip: your voice reaches a creature of your choice."]
    },
    {
      "index": "sample-echoes-wave",
      "name": "Wave",
      "level": 1,
      "school": "evocation",
      "castingTime": "1 action",
      "range": "Self (15-foot cone)",
      "components": ["V", "S"],
      "duration": "Instantaneous",
      "description": ["Fictitious spell: a sound wave pushes the creatures in the cone."]
    }
  ],
  "creatures": [
    {
      "index": "sample-echoes-echo-bat",
      "name": "Echo Bat",
      "size": "Tiny",
      "type": "beast",
      "alignment": "unaligned",
      "armorClass": 12,
      "hitPoints": 3,
      "hitDice": "1d4+1",
      "speed": {"walk": 5, "fly": {"value": 30, "tags": ["hover"]}},
      "abilities": {"str": 2, "dex": 15, "con": 12, "int": 2, "wis": 12, "cha": 4},
      "senses": {"blindsight": "60 ft."},
      "passivePerception": 11,
      "challengeRating": 0,
      "xp": 10,
      "traits": [{"name": "Echolocation", "description": "Sample text."}],
      "actions": [
        {
          "name": "Bite",
          "description": "Sample text.",
          "attackBonus": 0,
          "damage": [{"dice": "1", "type": "piercing"}]
        }
      ]
    }
  ],
  "conditions": [{"index": "sample-echoes-resonating", "name": "Resonating", "description": ["Fictitious condition."]}],
  "rules": [
    {
      "index": "sample-echoes-resonance",
      "title": "Resonance",
      "category": "variant",
      "body": ["Fictitious rule: echoes come back with a short rest."],
      "tags": ["echoes"]
    }
  ],
  "reference": {
    "languages": [{"index": "sample-echoes-echo-tongue", "name": "Echo Tongue", "description": ["Fictitious language."]}],
    "damageTypes": [{"index": "sample-echoes-sonic", "name": "Sonic", "description": ["Fictitious damage type."]}]
  }
}
```

The server tests import an equivalent pack:
`server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests/Fixtures/content-pack-full-example.json`. When it is activated in
a campaign, the creation wizard offers the "Echo Weaver" class and the "Resonant" race; on reaching
level 2 the choir is chosen (`subclassLevel: 2`), at level 4 the ability score improvement or a feat (the
"Keen Ear" feat appears alongside the SRD ones) and one more cantrip, and the sheet computes the slots from the
custom table (level 5: 4/3/2) and the "Echoes" resource (2 up to level 4, 3 from level 5).

## General rules

- **Encoding**: UTF-8. `//` comments and trailing commas are accepted; property names are
  case-insensitive, but `camelCase` is recommended, as in the example.
- **Unknown properties**: they are an error (`items[0].damgeDice: Unknown property (check the name).`), to
  catch typos.
- **Indices**: every `index` in the pack starts with `<id>-` (the pack prefix), contains only
  lowercase letters, numbers and hyphens, and is at most 100 characters long. They cannot be repeated
  within the same type or match an index of the SRD or of another pack. A class and a subclass
  cannot share an index either.
- **Text**: leading and trailing whitespace is trimmed. Names (`name`, `title`, `featureName`,
  `flavor`) are at most 200 characters. Description fields are lists of paragraphs
  (`string[]`): at most 200 paragraphs of 10,000 characters; empty paragraphs are discarded.
- **Lists**: at most 1000 entries in each list of the format (`items`, `spells`,
  `classes[].subclasses`, `levels[].features`, `traits`...), except for the smaller limits indicated.
- **References** (`extends`, `classes` and `subclasses` of spells, `spellList`, `setId`, `requires`...):
  they must exist in the SRD, in the packs in `requires` or in the pack itself. Subraces and
  traits are declared inside their race; subclasses, inside their class. The items in
  `startingEquipment` must exist in the SRD, in a pack in `requires` or in the pack itself, and
  their categories among the SRD equipment categories.
- **Maximum file size**: 20 MB.
- Content is displayed as written, in the [text format](#text-format): write the texts in whatever language you prefer (the SRD is in
  English). Every element and the pack itself can carry translations of their texts in
  [`localized`](#translations-localized); `language` says which language the main texts are in.

## Text format

Descriptions and other prose fields are **rich text**: a small Markdown subset that every client renders the
same way. Every other text field is **plain text**. The importer checks both and rejects anything outside
them at the exact field path (`spells[3].description[2]: ...`), saying what to write instead. Stored texts are
never rewritten.

### Rich fields

- Every paragraph list (`string[]`): `description`, `higherLevel`, `body`, `featureDescription` and the other
  description lists of spells, feats, options, features, classes, subclasses, traits, races, subraces, trait
  options, skills, backgrounds, items, item overrides, creatures, conditions, rules, reference entries,
  optional rules and ability score methods.
- These strings: creature trait, action, reaction and legendary action `description`; subrace `description`;
  race `age`, `alignment` and `sizeDescription`; `startingEquipmentText` of classes and backgrounds; starting
  equipment choice `description`; `weapon.special`; level choice rule `note`; companion `withoutOrders.text`,
  `spellChannel.text` and growth feature texts.

### Allowed in rich fields

| Construct | Write |
|---|---|
| Bold, italic | `**bold**`, `*italic*` or `_italic_` |
| Bullet list | lines starting with `- ` or `* ` |
| Numbered list | lines starting with `1. `, `2. `... |
| Nested list | one level only: indent the inner items (2 or 3 spaces) inside one entry |
| Table | header row, separator row (`\| --- \| --- \|`), then rows; every row has the header's number of cells |
| Line break inside a paragraph | `\n` |
| Catalog link | `[[type:index]]` or `[[type:index\|label]]` |

Not allowed (import error): headings (`# Title`; write a bold paragraph `**Title**`), HTML tags, images (`![`),
web or Markdown links (`[text](url)`; link catalog elements instead), code blocks (fences or lines indented
4 spaces), tables without separator row or with a different number of cells, and unclosed or malformed `[[`.

Translations in [`localized`](#translations-localized) get the same check as the field they translate, reported
at the translation's path (`feats[3].localized.es.description[1]: ...`); their catalog links must reach the same
targets.

**Grouping.** In a list field each entry is a paragraph, except that consecutive entries starting with `|` form
one table and consecutive list items form one list, so a table can be written one row per entry. An entry may
also hold a whole table or list joined with `\n`. In a rich string, blocks are separated by a blank line
(`\n\n`).

```json
"description": [
  "The lantern burns with a **steady** light.",
  "| Roll | Color |",
  "| --- | --- |",
  "| 1 | Amber |",
  "- Lasts one hour.",
  "- Read [[spell:lantern-pack-glow]] for the brighter version."
]
```

### Plain fields

Names, labels and one-liners are shown literally: `name`, `title`, labels, `trigger`, `prerequisitesText`,
`flavor`, `subclassFlavor`, `featureName`, `material`, tags, item `effects`, `switchText`, panel labels and
texts, entity control and upgrade texts, roll table and personality entries, `attribution` and every other
short text. `**`, `__` and `[[` are an error there ("plain text only; remove the markup").

### Catalog links

`[[type:index]]` links an element of the catalog; `[[type:index|label]]` shows `label` instead of its name.

| Type | Target |
|---|---|
| `spell`, `item`, `feature`, `condition`, `creature`, `class`, `race`, `background`, `rule` | the element with that index |
| `feat` | a feat |
| `option` | a feat or an option of any option set |

- `index` is the stored index: with the pack prefix for pack elements, bare for the SRD (`[[condition:blinded]]`).
- The target must exist in the pack itself, the SRD or a pack in `requires`, like any other reference. A target
  in an installed pack that is not in `requires` is an error. A creature with `sameAs` is linked by its own
  index.
- Unknown type (`PackLinkTypeUnknown`) and unknown target (`PackLinkTargetUnknown`) are errors at the field path.
- **Label on read**: a link without label reaches the clients as `[[type:index|<current name>]]`, so a renamed
  target shows its new name without reimporting. A target removed later keeps its index as label. Explicit
  labels are never touched. Inside a table cell the label's `|` is part of the link, not a cell border.
- The label is the target's name in the request language, resolved like any other name
  ([see below](#translations-localized)). Links inside `original` keep the target's name in that original's
  language.
- Lore links of the campaign (`[[slug]]`, without type) belong to campaign texts, not to packs.

## Fields

Notation: `string?` allows `null` or absence; **required** means it cannot be missing or empty.

### Root

| Field | Type | Rules |
| --- | --- | --- |
| `$schema` | `string?` | Accepted and ignored, so editors can point at [`content-pack.schema.json`](content-pack.schema.json). |
| `formatVersion` | `int` | **Required**: `1`. |
| `system` | `string?` | Game system of the pack. Defaults to `dnd5e`, the only one installed today. |
| `id` | `string` | **Required**. `[a-z0-9-]{3,40}`. Identifies the pack and is the prefix of its indices. `srd` and `homebrew` are reserved. |
| `name` | `string` | **Required**, ≤ 200. Display name ("Sample Echoes"). |
| `language` | `string?` | Language of the main texts, `xx` or `xx-YY`. Defaults to `en`. In a translation pack, the language of its translations. |
| `kind` | `string?` | `Content` (default) or `Translation` ([translation packs](#translation-packs)). |
| `translates` | `string[]?` | Translation packs only: the installed packs they translate. |
| `translations` | `object?` | Translation packs only: the translated texts by type and index. |
| `localized` | `object?` | Translations of `name` and `attribution` ([see below](#translations-localized)). |
| `version` | `string` | **Required**, ≤ 40. Free-form pack version (`3.0.0`). |
| `requires` | `string[]?` | Packs (already imported, of the same system) whose content this one uses. See [dependencies](#base-pack-per-campaign-activation-and-dependencies). |
| `attribution` | `string?` | ≤ 10,000. License or attribution notice for the content (the SRD carries the CC-BY 4.0 one). |
| `edition` | `string?` | ≤ 40, one line. Edition of the material the pack transcribes ("5.1", "Second printing"). |
| `releasedOn` | `string?` | `YYYY-MM-DD`, a real date. Release date of that material. |
| `defaultProvenance` | `Provenance?` | Provenance every element inherits key by key ([see below](#provenance)). |
| `renames` | `Rename[]?` | Indices of the previous version of this pack that this version renames, `{ "type": "feats", "from": "sample-echoes-ear", "to": "sample-echoes-keen-ear" }`. Reimporting moves every character reference to `from` onto `to` ([see below](#reimport-report-and-renames)). |
| `skills` | `Skill[]?` | Only in the [base pack](#the-srd-as-base-pack): the game's skills, `{ "index", "name", "ability": "dex", "description"?, "localized"? }` (`localized` translates `name` and `description`). In any other pack it is an error. |
| `traits` | `SharedTrait[]?` | Traits shared by several races or subraces, which cite them by index ([see below](#shared-traits)). |
| `classes` | `Class[]?` | New complete classes or extensions of existing classes with `extends` ([see below](#class)). |
| `feats` | `Feat[]?` | Feats ([see below](#feat)). |
| `items` | `Item[]?` | Items, with weapon, armor, tool, ammunition and firearm sections. |
| `itemOverrides` | `ItemOverride[]?` | New descriptions for items of the SRD or of the packs in `requires` ([see below](#itemoverride)). |
| `spells` | `Spell[]?` | Spells. |
| `races` | `Race[]?` | Races with their traits and subraces, or extensions of existing races. |
| `backgrounds` | `Background[]?` | Backgrounds. |
| `optionSets` | `OptionSet[]?` | Option sets (fighting styles, invocations, maneuvers...); [see below](#level-choices-and-options). |
| `trinkets` | `Trinket[]?` | Trinket table (d100) for the creation wizard ([see below](#trinket)). |
| `rollTables` | `RollTable[]?` | Generic roll tables, [see below](#rolltable). |
| `creatures` | `Creature[]?` | Compendium creatures, companion-only creatures and creatures the base catalog may also have ([see below](#creature)). |
| `conditions` | `Condition[]?` | New conditions ([see below](#condition)). |
| `rules` | `Rule[]?` | Rules documents with no mechanical effect ([see below](#rule)). |
| `abilityScoreMethods` | `AbilityScoreMethod[]?` | Ways to generate the six base scores ([see below](#abilityscoremethod)). |
| `hitPointModes` | `HitPointMode[]?` | Level-up hit point modes ([see below](#hitpointmode)). |
| `npcNames` | `NpcNameTable[]?` | Syllable tables for the NPC name generator ([see below](#npcnametable)). |
| `optionalRules` | `OptionalRule[]?` | House rules a campaign can turn on, with a mechanical effect ([see below](#optionalrule)). |
| `reference` | `Reference?` | Vocabularies: languages, weapon properties, equipment categories, damage types, schools of magic and tools ([see below](#reference)). |
| `sounds` | `Sound[]?` | Short Ogg Opus sounds embedded in base64 ([see below](#sounds)). |
| `eventSounds` | `object?` | Sound of the pack for each app event, `{ "level-up": "<sound index>" }` ([see below](#sounds)). |

### Provenance

Every catalog element (classes, subclasses, features, races, subraces, traits, spells, backgrounds, items,
option sets, options, feats, roll tables, creatures, conditions, rules, reference entries, optional rules,
ability score methods, hit point modes and NPC name tables) accepts an optional
`provenance: { "book"?, "edition"?, "page"? }`:

| Key | Rules |
| --- | --- |
| `book` | ≤ 200, one line. Book or document the element comes from. |
| `edition` | ≤ 40, one line. |
| `page` | ≤ 40, one line. Free text, so `"12"`, `"iv"` or `"12-13"` all work. |

A missing key inherits the root `defaultProvenance` key; an element with neither has no provenance.
The server stores the resolved value per element and the catalog returns it as
`provenance: { book, edition, page }` (or `null`) in the list and the detail of each element; the app
shows it dimmed in the detail ("Sample Echoes · 1 · p. 12"). A class or race with `extends` cannot
declare `provenance` (the element is the base one); its new subclasses, features or traits can.

```json
"defaultProvenance": { "book": "Sample Echoes", "edition": "1" },
"spells": [ { "index": "sample-echoes-echo", "name": "Echo", "provenance": { "page": "12" } } ]
```

The SRD base pack declares `"edition": "5.1"` and `"defaultProvenance": { "book": "System Reference Document 5.1" }`,
without pages.

### `Class`

Each entry in `classes` is **a complete class** (with `index`) or **an extension of an existing
class** (with `extends`).

**Complete class**

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `description`, `subclassFlavor`, `startingEquipmentText` and `prerequisitesText` ([see below](#translations-localized)). |
| `hitDie` | `int` | **Required**: 4, 6, 8, 10 or 12. |
| `savingThrows` | `string[]?` | Abilities (`str`...`cha`) with saving throw proficiency. |
| `proficiencies` | `{ armor, weapons, tools }?` | Text lists (≤ 50 of ≤ 100): "Light Armor", "Simple Weapons"... (the same names as the SRD). In `tools`, each entry can be the item index (`thieves-tools`) or its name (`Thieves' Tools`, whose index form is the same): `GET /catalog/classes/{index}` returns in `toolProficiencies` the indices of the class's fixed tools that exist in the catalog. A character whose first class it is gains them on creation: armor names and weapon groups by their key, single weapons and tools when the catalog has the item (its index or its singular, "Hand crossbows" finds `crossbow-hand`); other texts are not applied. |
| `skillChoices` | `{ choose, from }?` | Skills to choose at level 1 (`from`: indices such as `arcana`; empty = all). |
| `startingEquipment` | `StartingEquipment?` | Structured starting equipment, [like that of backgrounds](#startingequipment), plus `gold` (`{ "dice": "5d4", "multiplier": 10 }`: alternative starting wealth). |
| `startingEquipmentText` | `string?` | ≤ 10,000. Starting equipment text. |
| `multiclassing` | `Multiclassing` | **Required** (except in auxiliary levels): requirements and proficiencies when taking the class as a multiclass (see below). `{}` means no requirements and no proficiencies. |
| `spellcasting` | `ClassSpellcasting?` | Casters only (see below). |
| `spellcastingAbility` | `string?` | Alternative to `spellcasting` (both are not allowed) for giving the spell tables level by level, like the SRD: the spellcasting ability; slots and cantrips and spells known go in `levels[]` (`spellSlots`, `cantripsKnown`, `spellsKnown`). |
| `multiclassSpellcasting` | `string` | **Required** with `spellcastingAbility`, and only with it: how the class adds to the multiclass caster level, `full`, `half`, `third`, `pact` or `none`. |
| `spellPreparation` | `string` | **Required** with `spellcastingAbility`, and only with it: `prepared` (prepares each day: modifier + class level, halved for `half` and a third for `third`; minimum 1) or `known` (the spells known of `levels[].spellsKnown`). |
| `spellbook` | `{ "startingSpells": 1-20 }?` | Only in casters (`spellcasting` or `spellcastingAbility`): the class keeps a spellbook. Taking it as a multiclass asks for `startingSpells` level 1 spells of its list, and it prepares from the book, not from the whole list. The SRD wizard: `{ "startingSpells": 6 }`. `GET .../catalog/classes/{index}` returns it as `spellbookStartingSpells` and, for a class that prepares, `preparedAtLevelOne` (`base` plus the modifiers of `abilities`, minimum 1; from `preparedFormula` when there is one), which the creation wizard uses. |
| `spellList` | `SpellListEntry[]?` | The class's spell list: spell indices and `{ "class": "<index>" }` to include another class's list. It is added to the spells that name the class in `classes`. |
| `subclassFlavor` | `string?` | ≤ 200. Name of the subclass choice ("Choir"); defaults to "Subclass". |
| `subclassLevel` | `int?` | 1–20. Level at which the subclass is chosen; if missing and there are subclasses, 3. `GET .../catalog/classes/{index}` returns it as `subclassLevel`, read from the class's `Subclass` level choice (the SRD classes declare that choice instead); at 1 the creation wizard asks for the subclass. |
| `description` | `string[]?` | Paragraphs. |
| `levels` | `ClassLevel[]` | **Required**: levels 1 to 20, each once. |
| `resources` | `Resource[]?` | Class resources (uses per rest), [like those of features](#levelsfeaturesresource), with one more maximum: `"classSpecific:<key>"` (see below). |
| `saveDc` | `ClassSaveDc` or `ClassSaveDc[]` | Saving throw DC of the class features, distinct from the spell one: `{ "name": "Sample maneuver DC", "ability": "wis" }` (`name` ≤ 100, **required**; `ability` `str`...`cha`; `localized` translates `name`). The sheet shows it as 8 + proficiency + modifier, with its breakdown (`classSaveDc.<class>`; the second one, `classSaveDc.<class>.1`...). Not allowed with `extends`. |
| `subclasses` | `Subclass[]?` | Subclasses of the class. |
| `levelChoices` | `LevelChoice[]?` | Per-level choices ([see below](#levelchoices)); they are added to the generated ones. |
| `features` | `Feature[]?` | Class features that do **not** appear in the list of any level (those that are only cited by an option or a choice, such as the Bardic Inspiration dice that improve). Each one carries `level` (1–20). |
| `auxiliary` | `bool?` | `true`: **auxiliary level** (see below): a single level taken when leveling up instead of a class level. |
| `prerequisites` | `Prerequisites?` | Only with `auxiliary`: structured requirements ([like those of options](#option)). |
| `prerequisitesText` | `string?` | Only with `auxiliary`, ≤ 2000: literal or narrative requirements, which the app displays as is. |
| `countsAsCasterLevel` | `bool?` | Only with `auxiliary`: counts as one more level of the casting class for **slots** (not for known or prepared spells). |
| `panel` | `PanelRow[]?` | The class's combat panel (see [Class panels](#class-panels)). |
| `color` | `string?` | The class colour as `#RRGGBB` (`"#7AAEEF"`), stored in upper case. The app paints only the class stripe and icon with it, never buttons; without it the class takes the palette accent. Anything else is an error (`Use a color written as #RRGGBB...`). Not allowed with `extends`. See [Class colours](#class-colours). |

**`ClassLevel`**: `level` (**required**, 1–20), `profBonus` (`int?`, 2–6; if missing, the
standard table), `features` (`Feature[]?`), `abilityScoreImprovement` (`bool?`) and `classSpecific` (an object
of up to 30 free-form values: `{ "echoes": 2, "echo_die": "d6" }`, which the class detail shows
per level). With `spellcastingAbility`, also: `spellSlots` (`int[]?`, slots of level 1 to 9 at that
class level, up to 9 amounts), `cantripsKnown` and `spellsKnown` (`int?`); in a class without
`spellcastingAbility` they are an error. If no level marks `abilityScoreImprovement`, the improvements are the standard ones (4, 8, 12,
16 and 19); if any level marks it, only those marked `true`.

**Generated choices.** The server creates the choices that the SRD declares by hand for its classes:
the subclass at `subclassLevel`, the ability score improvement or feat at each improvement level, the
new cantrips every time `cantripsKnown` grows (from the class list) and, for `known`
casters, the new spells every time `spellsKnown` grows (with replacement of a known one). The
tables count whether they come from `spellcasting` or from `levels[]` with `spellcastingAbility`,
with slots or without them; the sheet gives the class's cantrips known in
`sheet.spellcasting[].cantripsKnownMax`. A
`levelChoices` choice with the same level and `key` (`subclass`, `asi`, `cantrips`, `spells-known`)
replaces the generated one, and so does one of the same type (`kind`) at that level; an explicit
subclass choice replaces the generated one at any level. Generated choices store no `note`: the API
adds the explanation in the language of the request.

**`ClassSpellcasting`**

| Field | Type | Rules |
| --- | --- | --- |
| `ability` | `string` | **Required**: `int`, `wis`, `cha`... |
| `progression` | `string` | **Required**: `full` (like the wizard), `half` (paladin), `third` (eldritch knight), `pact` (warlock), `table` (own table in `slots`), `hitPoints` (no slots: each spell spends a use and hit points) or `ritualsOnly` (no slots: only casts as rituals the spells in its book). |
| `slots` | `{ "<level>": int[] }?` | **Required** with `table`; allowed with `pact`. Keys: class level; value: slots of level 1 to 9 (1 to 9 amounts). Each level uses the row of the highest key that does not exceed it. With `pact` and no `slots`, the warlock table. |
| `cantripsKnown` | `{ "<level>": int }?` | Cantrips known from that class level. |
| `spellsKnown` | `{ "<level>": int }?` | Spells known from that level (`known` casters). |
| `preparation` | `string?` | `prepared` (prepares each day: modifier + class level, or half of it for `half` and a third for `third`; minimum 1) or `known` (knows a fixed amount). Defaults to `known` if there is `spellsKnown` and `prepared` otherwise. |
| `ritual` | `bool?` | Can cast rituals. |
| `focus` | `string?` | ≤ 100. Spellcasting focus (text). |
| `maxSpellLevel` | `{ "<level>": int }?` | **Required** with `hitPoints` and `ritualsOnly`, and only with them: maximum spell level (0–9) from that class level. |
| `usesResource` | `string?` | **Required** with `hitPoints`, and only with it: key of a resource in the class's `resources`; each spell spends one use. |
| `hitPointCost` | `int[]?` | **Required** with `hitPoints`, and only with it: HP that a level 1, 2... spell costs (1 to 9 amounts, 0–999). |
| `preparedFormula` | `string?` | Only with `preparation: prepared`: prepared spells as a sum of `mod:<ability>`, `classLevel`, `halfClassLevel`, `thirdClassLevel` and numbers (`"mod:wis+halfClassLevel"`); minimum 1. |
| `treatAsRitual` | `string[]?` | Spells (from the SRD or from packs) that the class casts as rituals even if they are not. The spell detail in the catalog shows it in `ritualForClasses`. |

**No slots (`hitPoints`, `ritualsOnly`).** The class has no slots and does not add to the multiclass
caster level; the slots of other classes keep working separately. The maximum spell level comes from
`maxSpellLevel` (in the sheet, `sheet.spellcasting[].maxSpellLevel`, and in the wizard's `maxSpellLevelBySlots`
filters). With `hitPoints` the sheet also returns `progression`, `usesResource` and `hitPointCost` (up to the maximum
level) and the character casts with
`POST /api/v1/systems/dnd5e/characters/{id}/class-actions/hit-point-cast` (`{ "classIndex", "spellLevel" }`): it spends one
use of the resource and the HP of the level (temporary HP do not pay), with no approval; 400 if no uses are left, if it does not have
those HP or if the level exceeds the maximum. It returns `{ character, hitPointsLost }`. With `ritualsOnly` it does not prepare
spells: it learns those in its book with `SpellbookSpells` choices whose filter carries `ritualOnly: true` (only
rituals and those in `treatAsRitual`; `spellList: "any"` for any list).

**Casting a spell.** The app always casts with
`POST /api/v1/systems/dnd5e/characters/{id}/spells/{spellIndex}/cast` (`{ "classIndex"?, "level"?, "ritual"? }`),
with no approval, and the server decides the cost: nothing for a cantrip or with `ritual: true` (the spell must be a ritual
or be in `treatAsRitual` of its class); nothing for a spell granted with `atWill` cast at its own level (a higher
`level` spends a slot as usual); one use of the resource `<classIndex>.<spellIndex>` if the spell was granted with
uses per rest (400 "No uses of … left until the long rest." with no uses); the HP of the level in a `hitPoints` class;
or a slot of the requested level (normal and, if none is left, pact). It returns
`{ character, cost, slotLevel?, usesLeft?, hitPointsLost? }` with `cost` = `cantrip`, `ritual`, `atWill`, `use`, `slot`,
`pactSlot` or `hitPoints`. The character's spells carry `atWill` so the app offers them without a slot.

Each resource in the sheet indicates where it comes from: `sourceKind` (`feature`, `trait`, `option`, `feat` or `spell`),
`sourceIndex` (the index of the feature, racial trait, option, feat or spell) and, for racial traits, options and feats,
`sourceDescription` with its text; the app uses it to open the detail of the source.

```json
"spellcasting": {
  "ability": "wis", "progression": "hitPoints", "preparation": "prepared",
  "preparedFormula": "mod:wis+halfClassLevel",
  "maxSpellLevel": { "1": 1, "5": 2, "9": 3, "13": 4, "17": 5 },
  "usesResource": "sample-realms-prayers",
  "hitPointCost": [5, 10, 20, 30, 45]
},
"resources": [
  { "key": "sample-realms-prayers", "name": "Prayers", "max": { "byLevel": { "1": 2, "5": 5, "10": 8 } }, "recharge": "LongRest" }
]
```

A class with `spellcastingAbility` and no `spellSlots` at any level (cantrips only) is valid; with
`multiclassSpellcasting: "none"` it does not add to the caster level.

For multiclassing, `full` counts the full level, `half` half and `third` a third (as in the
SRD); `pact` and `table` do not add to the combined caster level: they contribute their own slots.

**Auxiliary levels (`auxiliary: true`).** With the DM's approval (who grants the level), when leveling up
**after level 1** an auxiliary level can be taken instead of a class level:

- `levels` has only level 1 (another level is an error) and does not allow `spellcasting`, `spellcastingAbility`,
  `subclasses`, `subclassLevel` or `multiclassing.prerequisites`. The proficiencies it gives go in
  `multiclassing.proficiencies` and are gained when it is taken, as with any multiclass.
- It gives HP and a hit die like a class (`hitDie`). The proficiency bonus follows the total level.
- The level-up plan (`GET .../level-up`) lists it in `classes` with `auxiliary: true` and `prerequisitesText`; it is
  taken **only once** ("An auxiliary level is taken only once."), without the ability requirements of
  multiclassing but with its `prerequisites` (reason in `reason`). The narrative one (`prerequisitesText`) is judged by the DM.
- It cannot be the starting class or have more than one level (400 in `PATCH .../sheet`); the catalog flags it with
  `auxiliary: true` in `GET /catalog/classes` and in the detail (`auxiliary`, `prerequisitesText`,
  `countsAsCasterLevel`).
- `countsAsCasterLevel`: with a single casting class, its slots are those of one more level of that class (wizard 2 +
  auxiliary level = wizard 3 slots); with several, it adds 1 to the multiclass caster level.

```json
{
  "index": "sample-realms-initiate", "name": "Sample Initiate", "hitDie": 6, "auxiliary": true,
  "prerequisites": { "classFeature": "spellcasting" },
  "prerequisitesText": "Having studied with a master (fictitious text).",
  "countsAsCasterLevel": true,
  "multiclassing": { "proficiencies": { "tools": ["Sample Kit"] } },
  "levels": [{ "level": 1, "features": [{ "index": "sample-realms-veil", "name": "Veil", "description": ["..."] }] }]
}
```

**`Multiclassing`**: `prerequisites` (`{ "int": 13 }`: minimum score per ability; all
must be met) and `proficiencies` (`armor`, `weapons`, `tools` as in the class, `skills`: number
of skills to choose, 0–4, and `skillsFrom`). The server has no built-in multiclass rules for any
class: what the pack says is all there is.

- `proficiencies.skillsFrom` (**required** when `skills` > 0): `"class"` (from the class's
  `skillChoices` list) or `"any"` (any skill, like the SRD bard).

- `prerequisites.anyOf` (optional): a list of **at least two** alternatives, each a map of
  minimum scores; meeting one in full is enough, in addition to the fixed keys. The server generates
  the text ("Strength 13 or Dexterity 13 and Charisma 13") in `multiclassing.prerequisitesText` of the class
  detail and in the level-up reason.
- `proficienciesByLevel` (optional): proficiencies (`armor`, `weapons`, `tools`) gained on
  reaching a level (2–20) of the class **taken as a multiclass**; the class the character
  started with does not receive them.

```json
"multiclassing": {
  "prerequisites": {"anyOf": [{"str": 13}, {"dex": 13}], "cha": 13},
  "proficiencies": {"armor": ["light", "medium"], "skills": 1, "skillsFrom": "class"},
  "proficienciesByLevel": {"2": {"armor": ["heavy"]}, "3": {"armor": ["exotic"]}}
}
```

**Resource from `classSpecific`.** A class resource with `"max": "classSpecific:echoes"` takes its
maximum from the numeric value `echoes` of `classSpecific` at each level (equivalent to a `byLevel` with those
values); it is an error if no level has it.

**Extension (`extends`)**

| Field | Type | Rules |
| --- | --- | --- |
| `extends` | `string` | **Required**. Index of an SRD class (`barbarian`, `bard`, `cleric`, `druid`, `fighter`, `monk`, `paladin`, `ranger`, `rogue`, `sorcerer`, `warlock`, `wizard`) or of a class in a pack in `requires`. |
| `subclasses` | `Subclass[]?` | New subclasses of that class. |
| `levelChoices` | `LevelChoice[]?` | New choices for the base class. |

The remaining fields of a complete class (also `spellcastingAbility`, `multiclassSpellcasting` and
`features`) are an error in an extension ("Not allowed in a class with extends (the base class already defines it)."). The subclasses of a class in the pack itself go in its definition, not in an `extends`.

**`Subclass`**

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `flavor`, `description` and `prerequisitesText` ([see below](#translations-localized)). |
| `flavor` | `string?` | ≤ 200. Name of the choice ("Martial Archetype"); defaults to that of the class. |
| `description` | `string[]?` | Paragraphs. |
| `levels` | `SubclassLevel[]?` | Features and grants per level. |
| `levelChoices` | `LevelChoice[]?` | Subclass choices ([see below](#levelchoices)). |
| `features` | `Feature[]?` | Subclass features outside the list of its levels, each with `level` (like the class `features`). |
| `spellcasting` | `SubclassSpellcasting?` | The subclass turns a class that does not cast spells into a caster (see [`subclasses[].spellcasting`](#subclassesspellcasting)). |
| `expandedSpellList` | `ExpandedSpell[]?` | Spells added to the class list for characters with this subclass, without granting them (see [`subclasses[].expandedSpellList`](#subclassesexpandedspelllist)). |
| `panel` | `PanelRow[]?` | Rows added to the class panel while the character has the subclass (see [Class panels](#class-panels)). |
| `prerequisites` | `Prerequisites?` | What the character needs to choose it (the same fields as in options). The wizard shows it as not selectable, with the reason ("Requires Strength 15; you have 14"). |
| `prerequisitesText` | `string?` | ≤ 2000. Requirement text (also narrative ones, which the app only displays). Without it, it is generated from `prerequisites`. A leading "Prerequisite:" (or "Prerequisites:", "Prerrequisito:", "Requisito:" and their plurals) is dropped on import. |

**`SubclassLevel`**: `level` (`int`, **required**, 1–20, no repeats within the subclass),
`features` (`Feature[]?`) and `grants` (`Grants?`, see [`levels[].grants`](#levelsgrants)).

**`Feature`** (of a class or subclass): `index` (**required**, with prefix), `name`
(**required**, ≤ 200), `localized` (`name`, `description`, `trigger`), `description` (`string[]?`), `trigger` (`string?`, one line ≤ 160: when it
activates, see [requirements and triggers](#requirements-triggers-and-normalization)), `resource` (`Resource?`, see
[`levels[].features[].resource`](#levelsfeaturesresource)), `companion` (`Companion?`, see
[`levels[].features[].companion`](#levelsfeaturescompanion)) and `modifiers` (`Modifier[]?`, see
[`levels[].features[].modifiers`](#levelsfeaturesmodifiers)). `level` (1–20) is only allowed, and is
required, in the class or subclass `features` that are not in a level.

### Class colours

The app shows the class colour only on the class stripe and icon. In dark mode it is used as
declared; in light mode, and wherever it would read below 3:1 on the cards, the app moves it
towards the text colour until it reaches 3:1, so one value serves both modes. The SRD declares its
12 classes with the same OKLCH lightness and chroma (L 0.72, C 0.10; the rogue is neutral grey),
so no class shouts louder than another; a pack does well to stay close to those values:

| Class | `color` | Hue | Class | `color` | Hue |
| --- | --- | --- | --- | --- | --- |
| barbarian | `#DB8E7A` | 35 | paladin | `#B3A659` | 100 |
| bard | `#CF8CB8` | 340 | ranger | `#68B88F` | 160 |
| cleric | `#C1A057` | 85 | rogue | `#A4A4A4` | none |
| druid | `#89B373` | 135 | sorcerer | `#DC8B8B` | 20 |
| fighter | `#79A7E2` | 255 | warlock | `#AE96DA` | 300 |
| monk | `#4DB4CC` | 215 | wizard | `#86A4E4` | 265 |

The colours of damage, healing, magic and pending (`#ED756E`, `#73CB87`, `#7AAEEF`, `#EBC166` in
dark mode) mean the same in every palette; a class colour may share a hue with them, since it
never colours a value.

`GET /catalog/classes` and `GET /catalog/classes/{index}` return it in `color` (`null` without one).

### Class panels

A class (or subclass) declares its combat panel as data: a list of rows that the app draws with one
generic renderer and that the server runs with one endpoint. A pack class needs no app code. The
row kinds and effect kinds below are a closed set; anything else is a validation error. A class
without rows has no panel.

The eight blocks of a panel and the row kind that declares each:

| Block | `kind` | What the player sees and does |
| --- | --- | --- |
| Dice pool | `die` with `resource` | Uses left of a die and "Roll 1dX", which spends one. |
| Boxes | `boxes` | One box per use (up to 8; more read as a counter), crossed out when spent; a tap spends one and runs the row's `effects`. |
| Counter | `counter` | A big number with − (spends one) and + (gives one back when the player may restore it). |
| Amount pool | `pool` | A big number and "Spend…", which asks how much. |
| State | `state` | On or off, toggled by the player; while on, a gold stripe and End. |
| Target | `target` | Who the feature affects (a free name or a character of the campaign), with Remove. |
| Stored rolls | `storedRolls` | Dice already rolled to use later; a tap uses one. |
| Cast paying hit points | `hitPointCast` | One button per spell level the class reaches, with its hit point cost; before the class casts, "Your spells arrive at level N". |

`action` (a button that runs effects), `note` (one line to remember) and `list` complete the set.

**Order.** The server sends the rows of each panel in this order, keeping the declared order within
each group: active things first (`state`, `target`); what is spent in the turn (`die`, `counter`,
`pool`, `action`, `hitPointCast`); what is spent per rest (`boxes`, `storedRolls`); last `note` and
`list`. The app draws spell slots apart, after the per-rest blocks.

**`PanelRow`** (at most 30 per class or subclass; `id` unique within the list):

| Field | Kinds | Rules |
| --- | --- | --- |
| `id` | all | **Required**, index. Also the action name in the endpoint and the prefix of the app keys (`<id>-uses`). |
| `kind` | all | **Required**: `counter`, `boxes`, `pool`, `die`, `state`, `target`, `storedRolls`, `hitPointCast`, `action`, `note` or `list`. |
| `feature` | all | Index of the class or subclass feature the row explains (title and info button). |
| `minLevel` | all | 1–20: class level from which the row shows (default 1). |
| `maxLevel` | all | `minLevel`–20: last class level at which the row shows (default 20). |
| `actionKind` | all | `action`, `bonus` or `reaction`. |
| `icon` | all | One of `rage`, `heal`, `shield`, `sword`, `fist`, `wind`, `star`, `book`, `flame`, `moon`, `eye`, `music`, `paw`, `bolt`, `dice`, `clock`, `target`. |
| `resource` | `counter`, `boxes`, `pool`, `die`, `storedRolls` | **Required** in `counter`, `boxes`, `pool` and `storedRolls`: key of an automatic resource of the character (in `storedRolls`, one with [`rollOnRest`](#levelsfeaturesresource)). In `die`, the die comes from the resource's `dice`/`diceByLevel` (or `rollOnRest`), so a `die` row's resource must declare one of them, and the row also runs: one use per run. The resource must exist in the pack or in a pack it reaches (an option's resource counts: the row is left out for a character without the option). |
| `spend` | `pool` | **Required**: `"slider"` (the player chooses the amount) or a fixed amount 1–999. |
| `targets` | `pool` | **Required**: `["self"]`, `["other"]` or both. With `self` the spent amount heals the character. |
| `byLevel` | `die` | Die per class level (`{ "1": "d4", "5": "d6" }`), or several dice of one kind (`{ "1": "1d6", "3": "2d6" }`, 1–20 dice). A `die` row has exactly one of `byLevel` and `resource`. |
| `scale` | `die` | The [scaling variable](#scaling-tables) of `byLevel` (default `classLevel`). |
| `bonus` | `die` | [Formula](#formulas) added to the die (shown as text). |
| `crit` | `die` | `true`: the die doubles on a critical hit. |
| `label` | `action`, `state`, `target`, `boxes` | **Required** in `action`, `state` and `target` (the button), ≤ 100; optional in `boxes`. |
| `cost` | `action`, `state`, `target` | `{ "resource", "amount": 1-20 }`: spent before the effects (when a state or target starts); the row is unavailable without it. |
| `effects` | `action`, `boxes` | 1–5 `Effect`s, run in order. An `action` may leave them out when there is a `cost` (the action only spends); `boxes` run them after spending one use. |
| `key` | `state`, `target` | **Required**: the key of the character's state the row turns on (see the `state` effect). |
| `rounds`, `clears`, `modifiers` | `state` | As in the `state` effect: duration shown, states it ends, attack modifiers while on. |
| `endsOn` | `state`, `target` | When the state also ends by itself: `turn` (whenever the encounter turn passes, and when the fight ends), `encounter` (when the fight ends) or `rest` (default). Every state ends on a rest and with End or Remove. |
| `spell` | `target` | Index of the spell the target needs: choosing the target also concentrates on it, Remove ends that concentration, and losing the concentration hides the target. |
| `dice` | `target` | Extra damage of the spell (`1d6`), shown with a critical roll. Needs `spell`. |
| `text` | `note` | **Required**, ≤ 500. |
| `values` | `note`, `list` | Up to 10 named values: a [formula](#formulas) string or `{ "byLevel": { "<level>": value }, "scale"? }` (a number or a short text such as `"1/4"`; `scale` as in [scaling tables](#scaling-tables)). A `list` with `source: beasts` **requires** `max-cr` (highest challenge rating, `"1/4"`), `swim` and `fly` (`1` allowed, `0` not); a subclass row that merges into a class row takes the ones it does not give from that row. Value names are indexes (lowercase, digits, hyphens). |
| `labels` | `note`, `list` | **Required** with `values`: a display label (≤ 100) for each value name (`{ "max-cr": "Max. CR" }`). A label without a value is an error. |
| `localized` | `action`, `note`, `list` | Translations of `label`, `text` and `labels` (by value name, only names of `labels`): `{ "es": { "label": "Furia", "labels": { "max-cr": "VD máx." } } }`. An effect with `label` takes its own `localized` with `label` ([see below](#translations-localized)). |
| `source` | `list` | **Required**: `classFeatures` (the character's options of the set named in `filter`), `spellbook` (the character's spells of the class), `rollTables` or `beasts` (the app opens the catalog of beasts within the row's `values`). |
| `filter` | `list` | Index that narrows `source` (option set, table). |

A field that does not belong to the row's kind is an error at its path. `hitPointCast` takes no fields
of its own: it reads the class's [`hitPoints` spellcasting](#class) (levels, `hitPointCost`,
`usesResource`).

A subclass row whose `id` is the `id` of a class row merges into it instead of adding a row: the fields the
subclass row gives win, and `values`/`labels` merge by name (a subclass that changes the highest challenge
rating of a wild shape list only gives that value).

Expressions in panels (`bonus`, `values`, `expr`, `budget`, `compare.value` and state modifier values) are
[formulas](#formulas) with the character names (no scope): `"8+prof+mod:wis"`, `"1d10+classLevel"`,
`"5*classLevel"`.

**`Effect`** (`kind` **required**):

| `kind` | Fields | What the server does |
| --- | --- | --- |
| `spend` | `resource` (**required**), `amount` (1–999; without it, `params.amount`) | Spends uses of the resource. |
| `heal` | `expr`, `target` (`self` or `other`, **required**), `resetDeathSaves` | Heals `self` by `expr`; with dice, the player sends the rolled `params.value`, checked against the expression's range. Without `expr`, the amount of the previous `spend` (or `params.amount`). `other` only reports the amount. |
| `convert` | `from`, `to` (one is `slot`, the other a resource key), `table` (`{ "<slot level>": points }`) | Slot → points: spends a slot of `params.slotLevel` and gives back the points. Points → slot: spends the points and recovers a spent slot of that level. |
| `recoverSlots` | `budget` (formula), `maxSlotLevel` (1–9) | Recovers the spent slots of `params.slotLevels` (sum ≤ budget, each ≤ maxSlotLevel). |
| `roll` | `expr` (**required**), `label`, `crit`, `compare` (`{ "op": "<=", "value": formula }`) | Nothing changes; returns the expression and, with `compare` and `params.value`, whether the roll succeeds. |
| `state` | `key` (**required**), `rounds` (1–100), `clears` (keys), `endsOn`, `modifiers` | Starts a state of the character (server-side, every client sees it) and ends the `clears`. `params.end: true` ends the row's states instead. Rests end all states. While the state is on, its `modifiers` (up to 5: `{ "kind": "attackBonus" \| "damageBonus", "value": formula or { "byLevel" }, "condition"?: Condition }`, sheet and attack atoms, [see Conditions](#conditions)) apply to the character's attacks whose line meets the condition, each with a breakdown line labelled with the row's `label` and the condition text. The resolved effect carries `conditionText`. |
| `concentrate` | `spell` (**required**), `dice` (dice `NdM`, such as `1d6`) | Sets the character's concentration. `dice` is the extra damage the spell adds, shown on the row. `params.end: true` ends the concentration when it is on this spell. |
| `spendSlotForDice` | `baseDice`, `dicePerLevel` (dice `NdM`, **required**), `cap` (1–20 dice), `bonusVs` | Spends a slot of `params.slotLevel` and returns the dice: base + one step per slot level above 1, at most `cap`. |
| `counter` | `key` (**required**, a [counter](#counters) key), `add` (**required**, formula) | Adds `add` to the character's counter, up to its maximum; with dice the player sends the rolled `params.value`, checked against the formula's range. The resolved effect carries `add` as `expr` with `min`/`max`. 400 if the character does not hold the counter. |

```json
"panel": [
  { "id": "rage", "kind": "state", "feature": "rage", "actionKind": "bonus", "icon": "rage", "label": "Rage",
    "cost": { "resource": "rage", "amount": 1 }, "key": "raging", "rounds": 10,
    "modifiers": [{ "kind": "damageBonus", "value": { "byLevel": { "1": 2, "9": 3, "16": 4 } }, "condition": { "all": [{ "attackRange": "Melee" }, { "attackAbility": "str" }] } }] },
  { "id": "rages", "kind": "boxes", "feature": "rage", "icon": "star", "resource": "rage" },
  { "id": "sneak-attack-used", "kind": "state", "feature": "sneak-attack", "label": "Used", "key": "sneak-attack-used", "endsOn": "turn" },
  { "id": "hunters-mark", "kind": "target", "icon": "target", "label": "Hunter's Mark", "key": "hunters-mark", "spell": "hunters-mark", "dice": "1d6" },
  { "id": "second-wind", "kind": "boxes", "feature": "second-wind", "resource": "second-wind",
    "effects": [{ "kind": "heal", "expr": "1d10+classLevel", "target": "self" }] },
  { "id": "portent", "kind": "storedRolls", "feature": "sample-portent", "resource": "sample-portent" },
  { "id": "prayers", "kind": "hitPointCast", "feature": "sample-hit-point-casting" },
  { "id": "ki", "kind": "counter", "feature": "ki", "minLevel": 2, "resource": "ki" },
  { "id": "martial-arts", "kind": "die", "feature": "martial-arts", "byLevel": { "1": "d4", "5": "d6" }, "bonus": "mod:max(str,dex)" },
  { "id": "lay-on-hands", "kind": "pool", "feature": "lay-on-hands", "resource": "lay-on-hands", "spend": "slider", "targets": ["self", "other"] },
  { "id": "divine-intervention", "kind": "action", "minLevel": 10, "maxLevel": 19, "label": "Divine Intervention",
    "effects": [{ "kind": "roll", "expr": "1d100", "compare": { "op": "<=", "value": "classLevel" } }] },
  { "id": "wild-shape-forms", "kind": "list", "minLevel": 2, "source": "beasts",
    "values": { "max-cr": { "byLevel": { "2": "1/4", "4": "1/2", "8": "1" } }, "swim": { "byLevel": { "2": 0, "4": 1 } }, "fly": { "byLevel": { "2": 0, "8": 1 } } },
    "labels": { "max-cr": "Max. CR", "swim": "Swimming forms", "fly": "Flying forms" } }
]
```

**Server.** The class detail (`/catalog/classes/{index}`) returns the raw `panel` (also per subclass).
The character's combat summary returns `panels`: one per class, with the class rows and then the
subclass's, only those whose `minLevel`–`maxLevel` range holds the class level and that resolve for the character:
a row whose `resource` or `cost.resource` the character does not hold (the resource of an option they did not
pick, of a feature not reached yet) is left out, and so is a `die` row without a die at this level (a `byLevel`
table that starts later). The rows sent are resolved for the character:
`label`/`text` and `valueLabels` (`{ <value name>: label }`) in the request language, `uses` (`{ max, used }`;
remaining = `max - used`) of the row's resource, `costUses` (the same for the resource of the `cost`), `spend` (`"slider"` or the fixed amount per use, a number), `cost` (`{ resource, amount }`), `die`,
`bonus` and `values` evaluated, effects with `expr` as text plus `min`/`max`, `budget` and `compareValue`
evaluated, `available` (the cost can be paid) and `active` (one of its states is on; a `target` with `spell` also
needs the concentration). A `target` carries `targetName` while active; a `storedRolls` row `rolls` (the values
left), `rollsPending` (rolls to enter after a rest, see `rollOnRest`) and `die`; a `boxes` row `die` when its
resource has dice. A `hitPointCast` row carries `levels` (`[{ level, hitPoints }]`, the spell levels the class
casts now with their cost), `resource` and `uses` (the class's `usesResource`) and, while `levels` is empty,
`fromLevel` (the class level at which its spells arrive). A `state` keeps its
declared `rounds` in the effect; the server has no round clock, so it sends no rounds left and a state
ends with `params.end`, another state's `clears` or a rest. An action with a `concentrate` effect is also `active`
while the character concentrates on that spell, and `params.end` ends that concentration. `list` rows carry `items`
(`[{ id, name, detail, prepared?, description? }]`, resolved by the server; the app does not query):
`classFeatures` the options (`detail` empty, `description` the option's paragraphs), `spellbook` the spells
(`detail` the spell level, `prepared`; the maximum is `sheet.spellcasting[].preparedMax`), `beasts` the catalog
beasts within `max-cr`/`swim`/`fly`, by challenge rating (`detail` the challenge rating, `"1/4"`),
`rollTables` the roll tables of the class and of the character's subclass (`id` the table key, `detail` its
dice; `filter` narrows to one key).
`POST /api/v1/systems/dnd5e/characters/{id}/class-actions`
`{ "classIndex", "row", "params"?: { "amount", "value", "slotLevel", "slotLevels", "target", "targetCharacterId", "end", "name" } }`
runs any row but `note` and `list`: its cost, then its effects. `counter` and `boxes` spend one use (result
`{ kind, value: 1, dice }` with the resource's dice, then the effects of `boxes`); `state` starts its state (or ends it with `end`); `target`
needs `params.name` (who, ≤ 100) and keeps it in the state, or ends with `end`; `storedRolls` uses the stored roll
`params.value` (removed from `rolls`, one use spent); `hitPointCast` casts at `params.slotLevel` as the
`class-actions/hit-point-cast` route does (result `{ kind: "hitPointCast", value }` with the hit points lost). It returns
`{ character, results }`, one result per effect (a `pool` or `die` row gives one): `kind`, `value`,
`dice` (dice notation: `roll`, `spendSlotForDice`, `die`, `counter`), `target` (`self` or `other`: `pool`, `heal`),
`success` (`roll` with `compare`; `state`, `concentrate`), `targetCharacterId`, and for `counter` `key`, `value`
(the amount added) and `total` (the counter's new value). With `params.end` the results are
`{ kind: "state", success: false }` when the row has states (or nothing else ended) and
`{ kind: "concentrate", success: false }` when the row's concentration ended. Messages are the app's. With `target: "other"`, `targetCharacterId`
(optional) names a character of the same campaign (400 otherwise); the server only reports it, since a player
changes only their own characters. 400 if the row does not exist at the class level, cannot run, or a
resource, slot or rolled value is missing or out of range.

### `Feat`

Feats offered at each ability score improvement (and in races that grant a feat), alongside
the SRD ones. They are options of the `feats` set and accept the same fields as an
[`Option`](#option) (except `cost`), plus a category:

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `description`, `trigger` and `prerequisitesText` ([see below](#translations-localized)). |
| `category` | `string?` | ≤ 40. Free-form grouping ("Senses", "Combat", "Origin"...). |
| `description` | `string[]?` | Paragraphs. |
| `trigger` | `string?` | One line, ≤ 160: when it activates ("When a creature you can see hits you"). See [requirements and triggers](#requirements-triggers-and-normalization). |
| `sound` | `string?` | Index of a [sound](#sounds) of the pack itself or of a pack in `requires`, played when it is used (data only today). |
| `prerequisitesText`, `prerequisites` | | As in [`Option`](#option). |
| `abilityIncrease`, `modifiers`, `triggers`, `grants`, `resource` | | As in [`Option`](#option). |
| `creationOnly` | `bool?` | `true`: only offered in the origin choices when creating the character (`choices.feats` of a race, subrace or background), never at an ability score improvement or with `alsoFrom`. |
| `repeatable` | `bool?` | `true`: the feat is offered again at each ability score improvement even if the character already has it, and each time it counts separately (its modifiers add up). See [repeatable feats](#repeatable-feats). |
| `starter` | `bool?` | `true`: starter feat. Only offered in the optional level 1 "Starter feat" choice when the campaign enables starter feats (see below). It implies `creationOnly` (setting `creationOnly: false` with `starter: true` is an error) and does not appear in `choices.feats`. |

#### Starter feats

Per-campaign optional rule. A pack with `starter` feats **must** declare an
[optional rule](#optionalrule) of kind `starterFeats` (no parameters; otherwise an error at `feats`). The Owner or a
DM turns it on in the campaign rules (`PUT /api/v1/systems/dnd5e/campaigns/{id}/rules` with
`{ "optionalRules": [{ "index": "<pack>-starter-feats", "enabled": true }] }`). There is no list of allowed
feats: with a `starterFeats` rule on, every `starter` feat of the active packs is valid.

With the rule on, a level 1 character has in `GET /characters/{id}/origin-choices` the optional choice
`campaign.starterFeat` ("Starter feat", `kind` `Feat`, `source` `campaign`, `required` 0), in addition to all the
others. It is answered like any origin feat (`{ "feat": "...", "ability": "..." }`). Outside level 1 or with the
setting off, the API rejects it (400, `code: starter-feat-not-allowed`); an answer already given is kept and can
be removed.

If the feat brings `grants.removeSavingThrows` with a choice (see [Sheet grants](#sheet-grants)), the answer also carries
the saving throws that are lost: `{ "feat": "...", "removedSavingThrows": ["con"] }` (exactly `choose`
of `from`). Each feat option in the plan carries `removeSavingThrows` (`{ choose, from }` or `null`) and
`skillChoicesDelta`, and the saved answer, `removedSavingThrows`. This question only exists on origin feats
(starter, from a race or from a background); on a level-up feat only the fixed form applies.

In the app, the "Starter feats" switch is in Campaign settings → "Content and rules" (the same section
opens as the "Packs" step right after creating a campaign), and the creation wizard adds the optional
"Starter feat" step after the race and background choices when the campaign offers it.

```json
"feats": [
  { "index": "sample-realms-early-spark", "name": "Early Spark", "starter": true,
    "description": ["Fictitious starting feat."], "grants": { "skills": ["perception"] } },
  { "index": "sample-realms-blood-bond", "name": "Blood Bond", "creationOnly": true,
    "description": ["Fictitious origin feat."] }
]
```

A feat can also be declared as an `optionSets` option with `"setId": "feats"`; `feats` is the
recommended shortcut.

### `Item`

Same fields as a campaign's homebrew items.

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `description`, `subcategory`, `effects` (same number of entries), `switchText` and, from the `weapon` section's own `localized`, `special` ([see below](#translations-localized)). |
| `category` | `string` | **Required**. `Weapon`, `Armor`, `Shield`, `AdventuringGear`, `Tool`, `Mount`, `Consumable`, `MagicItem` or `Other` (exactly like that). |
| `subcategory` | `string?` | ≤ 100 ("Martial Melee", "Light Armor", "Potion"). |
| `rarity` | `string?` | `Common`, `Uncommon`, `Rare`, `VeryRare`, `Legendary`, `Artifact` or `Varies`. |
| `requiresAttunement` | `bool?` | Defaults to `false`. |
| `costCp` | `int?` | Price in copper pieces, 0–1,000,000,000. |
| `weightLb` | `number?` | Weight in pounds, 0–100,000. |
| `damageDice` | `string?` | ≤ 32 (`1d8`). |
| `damageType` | `string?` | ≤ 32 (`slashing`). |
| `versatileDice` | `string?` | ≤ 32. Two-handed damage of versatile weapons. |
| `properties` | `string[]?` | ≤ 50 entries of ≤ 100 (`finesse`, `versatile`...). |
| `rangeNormal`, `rangeLong` | `int?` | Range in feet, 0–10,000. |
| `armorClassBase` | `int?` | Base AC of armor and shields, 0–30. |
| `addDexModifier` | `bool?` | Whether the armor adds the Dexterity modifier. |
| `maxDexBonus` | `int?` | Maximum Dexterity added, 0–10. |
| `strengthMinimum` | `int?` | Minimum Strength, 0–30. |
| `stealthDisadvantage` | `bool?` | Disadvantage on Stealth. Defaults to `false`. |
| `description` | `string[]?` | Paragraphs. |
| `effects` | `string[]?` | ≤ 50 free-text effects of ≤ 500. |
| `modifiers` | `Modifier[]?` | ≤ 10 structured effects on the sheet (see below). |
| `attunementClasses` | `string[]?` | With `requiresAttunement: true`: indices of the classes that can attune to it (`["mypack-lookout"]`), from the pack itself or the base packs; a class that does not exist is an error. A character with no level in any of them gets a 400 when attuning ("Only characters of these classes can attune to this item: …"). |
| `contents` | `StartingItem[]?` | Contents of an equipment pack (`explorers-pack` → backpack, bedroll...): the API shows it with the starting equipment. Each entry like a [`StartingItem`](#startingequipment). |
| `uses` | `object?` | A [`uses` block](#uses-block): the item has uses that recover on their own (see [Item uses](#item-uses)). |
| `sound` | `string?` | Index of a [sound](#sounds) of the pack itself or of a pack in `requires`; the item detail shows it as `system.sound`. |

**`Modifier`** (same as `ItemModifier`, active while the item is equipped and,
if it requires it, attuned):

| Field | Type | Rules |
| --- | --- | --- |
| `kind` | `string` | **Required**: `AbilityBonus`, `AbilitySet`, `SaveBonus`, `SkillBonus`, `ArmorClassBonus`, `AttackBonus`, `DamageBonus`, `SpeedBonus`, `HitPointsMaxBonus` or `InitiativeBonus`. The [sheet rules](#sheet-rule-modifiers) types (`ArmorClassFormula`, `CriticalRange`...) are only valid in options, feats and features: on an item they give an error at `items[i].modifiers[j]`. |
| `target` | `string?` | Ability (`str`...`cha`) required in `AbilityBonus` and `AbilitySet`; ability or `null` (all) in `SaveBonus`; skill index or `null` (all) in `SkillBonus`, ≤ 64; `null` in the rest. |
| `value` | `int` | **Required**. −10 to 30; in `AbilitySet`, 1 to 30. |

#### `weapon`, `armor`, `tool`, `ammunition` and `firearm` sections

Instead of the loose weapon or armor fields, an item can carry sections. `category` is
deduced from them if missing (`Weapon`, `Armor` or `Shield`, `Tool`, `Consumable` for ammunition).

| Section | Fields |
| --- | --- |
| `weapon` | `category` (**required**: `simple`, `martial` or `exotic`), `range` (**required**: `melee` or `ranged`), `damage` (**required**, dice), `damageType` (**required**), `versatileDamage`, `properties` (`string[]`), `rangeNormal`, `rangeLong`, `special` (text of a special property, ≤ 10,000), `addAbilityToDamage` and `requires` (see below). The default subcategory is "Martial Ranged", "Simple Melee"... |
| `armor` | `category` (**required**: `light`, `medium`, `heavy` or `shield`), `baseAc` (**required**), `dexBonus` (default: yes except heavy), `maxDexBonus` (default 2 for medium), `strMin`, `stealthDisadvantage` and `exotic` (`true`: exotic armor; it keeps its weight category and adds the `exotic` property; not allowed on shields). |
| `tool` | `true`: the item is a tool. |
| `ammunition` | `true`: the item is ammunition ("Ammunition" subcategory). |
| `firearm` | `{ "reload": 1-100?, "misfire": 1-20?, "era": "renaissance"? }`: a firearm with its reload (shots between reloads), its misfire (d20 result equal or lower with which it jams; without `misfire`, the weapon does not jam) and its era (text ≤ 100, lowercase). They are informational: the app shows them in the weapon detail and does not roll them. It needs `weapon` and adds the `firearm` property. |

`weapon` and the loose weapon fields (`damageDice`, `properties`...) cannot be combined, nor can
`armor` with the loose armor fields, nor `weapon` with `armor`. Every D&D field of an item reaches the app in
`system` of the item detail (`GET /api/v1/systems/dnd5e/catalog/items/{id}`), next to the generic `name`,
`category`, `cost` (copper pieces) and `weight` (pounds); `special`, `tool`, `ammunition` and `firearm` too:
`{ "special": "...", "firearm": { "reload": 1, "misfire": 2 } }`.

**Weapon and armor proficiencies.** In addition to `simple-weapons`, `martial-weapons`, the armors
(`light-armor`, `medium-armor`, `heavy-armor`, `shields`) and the index of a weapon, the format recognizes
these keys in `grants`, in `prerequisites.proficiency`, in `multiclassing.proficiencies` and in the
sheet proficiencies:

| Key (alias) | Covers |
| --- | --- |
| `exotic-weapons` (`exotic`) | Weapons with `weapon.category: "exotic"` that are not firearms or bombs. |
| `simple-firearms`, `martial-firearms`, `exotic-firearms` | Weapons with a `firearm` section of that category. Firearms are **not** covered by `simple-weapons` or `martial-weapons`. |
| `bombs` (`bomb`) | Weapons with the `bomb` property in `weapon.properties`, whatever their category. |
| `exotic-armor` (`exotic`) | Armor with `armor.exotic: true` (`all-armor` does not cover it). |

```json
{"index": "mypack-double-scythe", "name": "Double Scythe", "weapon": {"category": "exotic", "range": "melee", "damage": "1d10", "damageType": "slashing"}},
{"index": "mypack-firecracker", "name": "Firecracker", "weapon": {"category": "simple", "range": "ranged", "damage": "2d6", "damageType": "fire", "properties": ["thrown", "bomb"]}},
{"index": "mypack-rune-breastplate", "name": "Rune Breastplate", "armor": {"category": "medium", "baseAc": 15, "exotic": true}}
```

The firearm type is the `weapon.category` itself (an `exotic` blunderbuss with `firearm` requires
`exotic-firearms`).

**Weapon rules** (in `weapon`, all optional; they travel in `system`):

| Field | Effect on the sheet's attacks |
| --- | --- |
| `addAbilityToDamage` | `bool`. Whether the damage adds the ability modifier. Defaults to yes, **except firearms**, which do not add it unless `true` is set. |
| `requires` | Minimum scores to use it without penalty: `{ "str": 15 }` (1–30). Below them, the attack carries the warning "Requires Strength 15; you have 12." in `warnings`. |

`heavy` weapons add the warning "Disadvantage: heavy weapon and small size." to characters of
size `tiny` or `small` (see `grants.size`).

```json
{"index": "mypack-pistol", "name": "Sample Pistol",
 "weapon": {"category": "martial", "range": "ranged", "damage": "1d8", "damageType": "piercing", "rangeNormal": 30, "rangeLong": 90, "requires": {"dex": 13}},
 "firearm": {"misfire": 1, "era": "renaissance"}},
{"index": "mypack-amulet", "name": "Lookout's Amulet", "category": "MagicItem", "rarity": "Uncommon",
 "requiresAttunement": true, "attunementClasses": ["mypack-lookout"]}
```

#### Item modes (`modes`)

An item with several complete forms (double, switch or transforming weapons, fire modes) carries `modes`
instead of `weapon`; an item has one or the other, never both (`items[i].modes`: error). `category` is
deduced as `Weapon`.

| Field | Type | Rules |
| --- | --- | --- |
| `modes` | `Mode[]` | 2–6 modes with unique keys. |
| `defaultMode` | `string` | **Required** with `modes`: the key of one of them. The mode an item starts in. |
| `switchCost` | `string?` | What switching costs: `None` (any time, between attacks too; the default), `ObjectInteraction`, `BonusAction`, `Action` or `Custom`. |
| `switchText` | `string?` | ≤ 200. **Required** with `Custom` and only allowed with it: the cost in words. |

**`Mode`**:

| Field | Type | Rules |
| --- | --- | --- |
| `key` | `string` | **Required**: lowercase letters, digits and hyphens (≤ 100), unique in the item. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`; the catalog answers the resolved `name` and `originalName` when it differs ([see below](#translations-localized)). |
| `weapon` | `object` | **Required**: a complete [`weapon` section](#weapon-armor-tool-ammunition-and-firearm-sections) with its own `properties`, `requires`, `addAbilityToDamage` and `special`. Errors carry the path `items[i].modes[j].weapon.*`. |
| `proficiencyAs` | `string?` | Index of a weapon whose proficiency also covers this mode (`"warhammer"`). |
| `modifiers` | `Modifier[]?` | Like the item's `modifiers`, but active only while the item is equipped (and attuned if needed) **and** this mode is active. The item's own `modifiers` apply in every mode. |

`defaultMode`, `switchCost` and `switchText` without `modes` are an error at `items[i].modes`. A
`firearm` section adds the `firearm` property to every mode. The catalog shows the item with the
default mode's data (subcategory, damage, properties, range) and every mode in `system.modes`
(`{ key, name, weapon: { subcategory, damage: { dice, type, versatile }, properties, range: { normal, long },
requires?, addAbilityToDamage?, special? }, proficiencyAs?, modifiers? }`), next to `defaultMode`, `switchCost` and
`switchText`.

**On the character.** Each inventory entry keeps its mode in `system.activeMode`, set to `defaultMode` when
the item is added; a missing or unknown stored key reads as `defaultMode`. The owner (or the DM) switches it
with `PATCH …/inventory/{itemId}` `{ "system": { "activeMode": "hammer" } }`, with no approval, like equipping;
a key the item does not have is a 400 at `system.activeMode`, and the change sends `character.updated`.
The sheet lists **only the active mode's attack**, with `mode: { key, name }`, `modes: [{ key, name }]`,
`switchCost` and `switchText`; damage, properties, range, proficiency, requirements (as `warnings`) and the
mode's `modifiers` are the active mode's. A condition can ask for it with
[`itemMode`](#conditions). Items made in the app have no modes.

```json
{"index": "mypack-double-hammer", "name": "Sample Double Hammer", "defaultMode": "edge", "switchCost": "None",
 "modes": [
  {"key": "edge", "name": "Edge", "weapon": {"category": "martial", "range": "melee", "damage": "1d8", "damageType": "slashing"}},
  {"key": "hammer", "name": "Hammer", "weapon": {"category": "martial", "range": "melee", "damage": "1d12", "damageType": "bludgeoning",
    "properties": ["heavy", "reach", "two-handed", "mypack-superheavy"], "requires": {"str": 16}}, "proficiencyAs": "warhammer"}]}
```

**Catalog filter.** `GET /api/v1/systems/dnd5e/catalog/items?group=<group>` filters by group:
`simple`, `martial` (weapons of that category), `exotic` (exotic weapons and armor with `exotic`),
`firearm` (`firearm` property) and `bomb` (`bomb` property); any other value gives 400. The app's compendium
offers it as a "Group" dropdown next to the category.

### `ItemOverride`

A pack's indices carry its prefix and cannot match those of the SRD, so a pack
cannot redefine an SRD item in `items`. With `itemOverrides` it gives **another description**
(and only the description: the rest of the item's data does not change) to an item of the SRD or of a
pack in `requires`, for example to extend the text of some artisan's tools.

```json
"itemOverrides": [
  { "item": "alchemists-supplies",
    "description": ["Fictitious text of the first paragraph.", "Fictitious text of the second paragraph."] }
]
```

| Field | Type | Rules |
| --- | --- | --- |
| `item` | `string` | **Required**. Index of an SRD item or of an item in a pack in `requires`, with no repeats within the section. An item of the pack itself is an error: its description goes in `items`. |
| `description` | `string[]` | **Required**: at least one paragraph, none empty, with the limits of item descriptions (≤ 200 paragraphs of ≤ 10,000). |

At most 500 entries per pack. The base pack does not accept the section.

While the pack is imported, the item shows the pack's description everywhere
(catalog detail, tool options in the origin wizard and in level-up,
inventories...), whether or not the pack is active in the campaign. If several packs override the
same item, the **last one imported** wins (reimporting a pack puts it in front again);
when that pack is deleted the previous one applies again, and when the last one is deleted the item recovers its
original description. Reimporting the SRD (because of a version change) keeps the overrides.

### `Spell`

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `description`, `higherLevel`, `trigger` and `material` ([see below](#translations-localized)). |
| `level` | `int` | **Required**, 0 (cantrip) to 9. |
| `school` | `string` | **Required**: `abjuration`, `conjuration`, `divination`, `enchantment`, `evocation`, `illusion`, `necromancy` or `transmutation`. |
| `castingTime`, `range`, `duration` | `string` | **Required**, ≤ 100 ("1 action", "60 feet", "Instantaneous"). |
| `components` | `string[]?` | `V`, `S` and/or `M`. |
| `material` | `string?` | ≤ 10,000. |
| `concentration`, `ritual` | `bool?` | Default `false`. The server also deduces them from a `duration` that starts with "Concentration" ("Concentration, up to 1 minute") and from a `castingTime` that says "ritual" ("10 minutes (ritual)"); the API always returns both booleans. |
| `trigger` | `string?` | One line, ≤ 160: when it is cast (a reaction: "When an attack hits you"). See [requirements and triggers](#requirements-triggers-and-normalization). |
| `sound` | `string?` | Index of a [sound](#sounds) of the pack itself or of a pack in `requires`, played when it is used (data only today). |
| `description`, `higherLevel` | `string[]?` | Paragraphs. |
| `classes` | `string[]?` | Classes that can learn it: from the SRD, from `requires` or from the pack itself. `lists` is a synonym (they are added together). A class can also include the spell from its [`spellList`](#class). |
| `subclasses` | `string[]?` | Subclasses from the SRD or from the pack itself. |
| `attackType` | `string?` | `melee`, `ranged` or `null`. |
| `damage` | `SpellDamage?` or `SpellDamage[]?` | `null` if it does no damage. A list when the spell deals damage of several types (flame strike: fire and radiant). |
| `healAtSlotLevel` | `{ "<level>": string }?` | Healing per slot level (keys `"1"` to `"9"`): `"1d8 + MOD"` (`MOD` is the spellcasting modifier). Without `category`, a spell that heals is `Healing`. |
| `dcAbility` | `string?` | Saving throw ability (`dex`, `wis`...). |
| `tags` | `string[]?` | Spell tags: indices of `reference.spellTags` of the pack or of its required packs (see [spell tags](#spell-tags)). |
| `category` | `string?` | Optional: `Healing`, `Damage`, `Control`, `Buff`, `Defense`, `Utility` or `Summoning` (case-insensitive). The app shows it as an icon next to the name. If missing it is deduced: with `damage` → `Damage`; with `dcAbility` and no damage → `Control`; otherwise `Utility`. |

**`SpellDamage`**: `type` (`string?`, ≤ 32, e.g. `Radiant`), `atSlotLevel` (an object with keys `"1"`
to `"9"` and dice as the value) and/or `atCharacterLevel` (keys `"1"` to `"20"`, for cantrips). At least one
of the two maps.

### `Race`

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `age`, `alignment` and `sizeDescription`; not with `extends` ([see below](#translations-localized)). |
| `speed` | `int` | **Required**, 0–200 feet. |
| `size` | `string` | **Required**: `Tiny`, `Small`, `Medium`, `Large`, `Huge` or `Gargantuan`. |
| `sizeDescription`, `age`, `alignment` | `string?` | ≤ 10,000. |
| `abilityBonuses` | `AbilityBonus[]?` | `{ "ability": "str".."cha", "bonus": -10..10 }`, both required. |
| `languages` | `string[]?` | ≤ 50 entries of ≤ 100 ("Common"). |
| `traits` | `(Trait \| string)[]?` | Race traits; a string is the index of a [shared trait](#shared-traits) in the root `traits[]`. |
| `subraces` | `Subrace[]?` | Subraces. |
| `choices` | `OriginChoices?` | Decisions the race asks for when creating the character (see below). |
| `resistances` | `string[]?` | Damage types the race always resists (`fire`, `poison`...). |
| `grants` | `Grants?` | Fixed proficiencies, languages and spells of the race ([see below](#race-and-subrace-grants)). |
| `extends` | `string?` | Index of an SRD race or of a race in a pack in `requires`: the entry **extends** that race instead of defining a new one ([see below](#extending-an-existing-race)). |
| `heightWeight` | `HeightWeight?` | The race's random height and weight table ([see below](#race-and-subrace-heightweight)). |

**`Subrace`**: `index` (**required**, with prefix), `name` (**required**, ≤ 200), `localized` (`name`, `description`), `description`
(`string?`, a single text of ≤ 10,000), `abilityBonuses` (`AbilityBonus[]?`), `traits` (`Trait[]?`),
`choices` (`OriginChoices?`), `resistances` (`string[]?`), `speed` (`int?`, 0–200: a speed that
**replaces** the race's; the sheet breaks it down as "Race 30" + "<subrace> +5"), `grants`
(`Grants?`, like the race's) and `heightWeight` (`HeightWeight?`: **replaces**
the race's).

#### Extending an existing race

With `extends` only `subraces`, `traits`, `grants` and `heightWeight` are read; the other fields of a new race do not
apply (`index` and `name` are ignored and can serve as a comment). `speed`, `size`, `abilityBonuses` and
`languages` give an error: the base race defines them. Rules:

- The base race must exist in the SRD or in a pack in `requires` and cannot belong to the pack
  itself (its subraces go in its definition). Each race is extended only once per pack.
- Subraces are registered with the base race and with the pack as origin: they appear in the catalog and in
  the wizard alongside the SRD ones, and when the pack is uninstalled they disappear. Characters that
  had them keep the index and the sheet warns "Content not available"; their subrace proficiencies and spells
  are removed on the next recalculation of the sheet.
- `traits` and `grants` are added to those of the base race (the traits to the race detail; the
  grants to all characters of that race) while the pack is installed.
- `heightWeight` gives the base race a height and weight table (the SRD has none); if several
  packs provide it, the last one wins. A subrace's always takes precedence over the race's.
- Reimporting the SRD or the pack that owns the base race does not delete the added subraces.

```json
"races": [
  {
    "extends": "dwarf",
    "subraces": [
      {
        "index": "sample-realms-deep-folk", "name": "Deep Folk", "speed": 30,
        "abilityBonuses": [{ "ability": "cha", "bonus": 1 }],
        "grants": {
          "weapons": ["warpicks"],
          "cantrips": ["dancing-lights"],
          "spells": [{ "index": "faerie-fire", "minLevel": 3, "uses": { "max": 1, "recharge": "LongRest" } }],
          "spellcastingAbility": "cha"
        }
      }
    ]
  }
]
```

#### Race and subrace `Grants`

Same format as the [`Grants` of options](#option), with these differences:

- They are applied when creating or changing the race (or subrace) with origin "Race" and are removed when it is changed. If
  the character already had the proficiency another way, it keeps it with its origin.
- `spells[].minLevel` is the character's **total level** (not that of a class).
- A spell or cantrip granted by both the race and the subrace belongs to the **subrace**: its `minLevel` replaces that of
  the race (the race gives it at level 3 and the subrace at level 1: a character of that subrace has it from level 1).
- Spells and cantrips are always granted prepared and with no class (in the API, `classIndex` = `race`).
  The sheet shows the "Race" section under Spells with the DC and attack computed with
  `spellcastingAbility` (`str`..`cha`), **required** when there are `spells` or `cantrips`. If race and
  subrace both specify it, the subrace's wins.
- `spells[].uses` (a [`uses` block](#uses-block)) creates an automatic resource named after the spell, with that
  maximum and recharge, from the level at which it is granted (key `race.<spell>`).

The SRD races import their fixed proficiencies this way (the `proficiencies` of their traits: dwarf weapons,
elf Keen Senses, high elf weapon training, rock gnome tools…). The SRD dwarf also carries `"ignoreArmorStrength": true`
([sheet grants](#sheet-grants)): its speed is not reduced by heavy armor.

#### Race and subrace `HeightWeight`

Random height and weight table (like the one in chapter 4 of the basic rules). No mechanical effect:
the wizard and the sheet editor offer a "Roll" button that fills in the character's height and weight,
which the player can also type by hand.

| Field | Type | Rules |
| --- | --- | --- |
| `baseHeightInches` | `int` | **Required**, 1–120 inches. |
| `heightModifier` | `string` | **Required**. Dice `NdM` (1–10 dice of 2–100 sides) or an integer 1–100. |
| `baseWeightPounds` | `int` | **Required**, 1–1000 pounds. |
| `weightModifier` | `string` | **Required**, same format as `heightModifier` (`"1"` multiplies by 1). |

Height = `baseHeightInches` + roll of `heightModifier` (inches). Weight = `baseWeightPounds` +
(that same height roll × roll of `weightModifier`) (pounds). The app shows them in feet and
inches and in pounds, with the metric conversion alongside.

```json
"heightWeight": { "baseHeightInches": 50, "heightModifier": "2d8", "baseWeightPounds": 100, "weightModifier": "2d4" }
```

**`Trait`**: `index` (**required**, with prefix, unique across the whole pack), `name` (**required**,
≤ 200), `description` (`string[]?`) and `localized` (`name`, `description`).

#### Shared traits

A trait that several races or subraces have (Darkvision) is declared once in
`traits[]`, at the pack root, and each race or subrace cites it by index in its `traits` list:

```json
"traits": [
  { "index": "sample-realms-owl-eyes", "name": "Owl Eyes", "description": ["..."],
    "races": ["sample-realms-traveler"], "subraces": [] }
],
"races": [{ "index": "sample-realms-traveler", "traits": ["sample-realms-owl-eyes"] }]
```

`races` and `subraces` are the races (from the pack or the catalog) and subraces (from the pack) that have
the trait; an index cited in a race that is not in `traits[]` is an error. They accept `localized` (`name`, `description`).

### `Background`

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `featureName`, `featureDescription` and `startingEquipmentText` ([see below](#translations-localized)). |
| `featureName` | `string?` | ≤ 200. |
| `featureDescription` | `string[]?` | Paragraphs. |
| `startingEquipmentText` | `string?` | ≤ 10,000. |
| `startingEquipment` | `StartingEquipment?` | Structured starting equipment. Without it, the creation wizard only shows `startingEquipmentText` and the player adds the items by hand. |
| `choices` | `OriginChoices?` | What the background grants and asks for when creating the character: its fixed skills are a `skills` group with `fixed` (`[{ "key": "base", "fixed": ["perception", "survival"] }]`), and the same for tools and languages ([`OriginChoices`](#originchoices)). |
| `personality` | `Personality?` | Tables of personality traits, ideals, bonds and flaws ([see below](#personality)). |
| `optionalTables` | `BackgroundTable[]?` | Optional background tables (specialty, origin...), ≤ 20 ([see below](#backgroundtable)). |

#### `Personality`

Each character has two traits, an ideal, a bond and a flaw, which the wizard rolls or lets the player pick
from these tables (or type by hand). The die is implicit: the number of entries (8 traits → d8). The
SRD brings those of the acolyte; the others only arrive through packs.

| Field | Type | Rules |
| --- | --- | --- |
| `traits` | `TableEntry[]?` | 1..20 entries. |
| `ideals` | `TableEntry[]?` | 1..20 entries. |
| `bonds` | `TableEntry[]?` | 1..20 entries. |
| `flaws` | `TableEntry[]?` | 1..20 entries. |

At least one of the four lists must be given; a missing list is a table the background does not
have (the wizard asks for the text to be typed).

**`TableEntry`** (every entry of these lists and of `optionalTables[].entries`) is a string or an
object:

| Field | Type | Rules |
| --- | --- | --- |
| `text` | `string` | **Required**, ≤ 500. A plain string entry is this text without tags. |
| `tags` | `object?` | ≤ 8 tags `{ "<key>": "<value>" }`. Key: lowercase letters, numbers and hyphens, ≤ 32; value: required, ≤ 100. |
| `localized` | `object?` | Object form only: translations of `text` (≤ 500 each) ([see below](#translations-localized)). |

The app shows the tags as chips next to the entry. The `alignment` tag of an ideal is translated
when it is one the SRD uses (`Lawful`, `Chaotic`, `Good`, `Evil`, `Neutral`, `Any` and the nine
alignments); any other tag, and any other value, is shown as written. There is no `alignment`
field: an ideal's alignment is `tags.alignment`.

#### `BackgroundTable`

| Field | Type | Rules |
| --- | --- | --- |
| `key` | `string` | **Required**, lowercase letters, numbers and hyphens, ≤ 100, unique within the background. |
| `name` | `string` | **Required**, ≤ 200. It is the result prefix: "Specialty". |
| `localized` | `object?` | Translations of `name`; the API adds `originalName` when it differs ([see below](#translations-localized)). |
| `entries` | `TableEntry[]` | **Required**, 1..20 entries ([`TableEntry`](#personality)). Implicit die = number of entries. |

The player keeps one entry, which is stored in the sheet as `backgroundDetail`
(`"<name>: <entry text>"`, ≤ 200).

```json
"backgrounds": [
  {
    "index": "sample-realms-cartographer", "name": "Sample Cartographer",
    "personality": {
      "traits": ["I draw maps of everything I see (fictitious text).", "I never get lost, or so I say."],
      "ideals": [
        { "text": "Precision. A badly drawn map kills (fictitious text).", "tags": { "alignment": "Lawful" } },
        { "text": "Curiosity. There is always another way.", "tags": { "alignment": "Any", "route": "Coast" } }
      ],
      "bonds": ["I am looking for the map my teacher lost (fictitious text)."],
      "flaws": ["I cannot say no to an unexplored route."]
    },
    "optionalTables": [
      { "key": "specialty", "name": "Specialty", "entries": ["Coasts", { "text": "Caves", "tags": { "zone": "Deep" } }, "Cities"] }
    ]
  }
]
```

`GET /api/v1/systems/dnd5e/catalog/backgrounds` returns `personality` (`{ traits, ideals, bonds, flaws }` or
`null`) and `optionalTables` (`[{ key, name, entries }]`, empty if there are none); every entry of
those lists is an object `{ text, tags }` (`tags` is `{}` when the entry has none).

#### `OriginChoices`

Decisions of a race, subrace or background (all optional). The SRD imports them from
`ability_bonus_options`, `language_options`, the proficiency choices of the traits and
`trait_specific` (draconic ancestry, high elf cantrip). The API returns them normalized in
`GET /api/v1/systems/dnd5e/catalog/races/{index}` (`choices` of the race and of each subrace) and in
`GET /api/v1/systems/dnd5e/catalog/backgrounds`; each character answers them with
`GET`/`PUT /api/v1/systems/dnd5e/characters/{id}/origin-choices`, and a draft with any
required one unanswered cannot be activated (400, `code: origin-choices-incomplete`). Languages are optional (the
wizard already asks for them in its own step).

Each grant group is one choice with the key `<prefix><kind>.<groupKey>` (`race.`, `race.subrace.` or
`background.`, then `skills`, `languages` or `tools`: `background.tools.game`), its `label` and its fixed part
in `fixed` (`[{ "index", "name" }]`); a group with only `fixed` appears with `choose: 0` and `required: 0`
(shown, never answered). The server stores the fixed part as `<prefix>grant.<kind>.<groupKey>` and keeps it
in step with the race, subrace and background.

The same route also returns the **level 1 choices of the starting class** (see
[`levelChoices`](#levelchoices)), after the origin ones, with `source: "class"`, `key: "class.<key>"`,
`classIndex`, `level: 1` and, depending on the type, `setId`, `requires` (with `choiceKey` also prefixed) and
`warning`. They are answered in the same `PUT` and count toward activation.

| Field | Shape | Effect |
| --- | --- | --- |
| `abilityBonuses` | `{ "choose": 1-6, "amount": 1-2, "from": ["str", "dex"] }` | +`amount` to `choose` different abilities from `from` (without `from`, all six). Breakdown with origin "race"/"subrace" ("Race (choice)"). |
| `skills` | `GrantGroup[]` | Skill proficiencies (SRD indices); a group without `from` offers any skill. Origin "Race" or "Background". |
| `languages` | `GrantGroup[]` | Languages (names, like language proficiencies); a group without `from` offers any language (free text). |
| `tools` | `GrantGroup[]` | Tool proficiencies. Each `fixed` and `from` entry is the **index of an item** in the catalog (from the SRD, from the pack itself or from another installed one), never its name: the import rejects any value that is not an existing index. Instead of `from`, `fromCategory` offers every catalog item of an item category and, optionally, subcategory. The API returns each option with the item's name and description and its `itemId`, and the choice carries a `note` that explains once what the proficiency gives. Without `from` or `fromCategory`, free text. |
| `cantrip` | `{ "choose": 1, "spellList": "wizard", "from": ["light"] }` | A cantrip from that class's list (`any`: any), always prepared (class `race` in the spell list). |
| `feats` | `{ "choose": 1, "setId": "sample-realms-heritages" }` | A feat from the `feats` set, with its effects (variant human), except `starter` ones. With `setId`, an option of that set (from the SRD, from a pack in `requires` or from the pack itself): a race's heritage feats. |
| `traitOptions` | `[{ "key": "lineage", "name": "Lineage", "choose": 1, "options": [{ "index": "lineage-frost", "name": "Frost", "description": ["..."], "damageType": "cold" }] }]` | Options of a trait; `damageType` gives resistance to that damage and `breathWeapon` (`{ "name", "area": "15 ft. cone", "save": "con", "damageByLevel": { "1": "2d6", "6": "3d6" }, "scale"? }`; the table reads the character level unless `scale` names another [variable](#scaling-tables)) the breath weapon of that option. |

**`GrantGroup`**: one grant of a kind, with a fixed part, picks, or both. A kind can have several
groups ("thieves' tools **and** one gaming set"; "Accounting **and** two of Persuasion, Fast Talk or
Psychology").

| Field | Type | Rules |
| --- | --- | --- |
| `key` | `string` | **Required**, lowercase letters, numbers and hyphens, ≤ 40, unique within the kind. |
| `label` | `string?` | ≤ 200. Shown on the group's card. |
| `localized` | `object?` | Translations of `label` ([see below](#translations-localized)). |
| `fixed` | `Option[]?` | Granted without asking, validated like `from`; an entry cannot repeat in another group of the same kind. |
| `choose` | `int?` | 0–10, default 0; at most the number of `from` entries when `from` is given. |
| `from` | `Option[]?` | Closed list to pick from. |
| `fromCategory` | `{ "category", "subcategory"? }` | Only in `tools`, not together with `from`: catalog items of that category (`Tool`, `Weapon`...) and subcategory (`Musical Instrument`, `Gaming Sets`...). |

A group with neither `fixed` nor `choose` above 0 is an error. The server applies the fixed part
itself (the client never sends it). An option is not selectable when another group of any origin
element already grants it (fixed or chosen) or the character already has it. When a `fixed` entry is
already held from another source (a class, or an origin element that comes first: race, then
subrace, then background), the origin choices add `<key>.instead`: one free pick of the same kind
(any skill, any tool, any language) per held entry, required. When the entry stops being held, the
pick disappears and the next save drops it; an answer to a choice with nothing to choose is ignored.

```json
"choices": {
  "skills": [
    { "key": "accounts", "fixed": ["investigation"] },
    { "key": "dealing", "label": "Dealing with clients", "choose": 2, "from": ["persuasion", "deception", "insight"] }
  ],
  "tools": [
    { "key": "trade", "label": "Tools of the trade", "fixed": ["thieves-tools"] },
    { "key": "game", "label": "A game", "choose": 1, "fromCategory": { "category": "Tool", "subcategory": "Gaming Sets" } }
  ]
}
```

The `from` entries in `abilityBonuses`, `skills`, `languages`, `tools` and `cantrip` can be a
string or `{ "index", "name" }` when the option's display name does not match its index
(`{ "index": "str", "name": "STR" }`). In `tools` the `name` is informational only: the API shows the
catalog item's name.

Fictitious example of a race in the style of the variant human:

```json
{
  "index": "sample-realms-traveler",
  "name": "Sample Traveler",
  "speed": 30,
  "size": "Medium",
  "languages": ["Common"],
  "choices": {
    "abilityBonuses": { "choose": 2, "amount": 1 },
    "skills": [{ "key": "free", "choose": 1 }],
    "feats": { "choose": 1 }
  }
}
```

#### `StartingEquipment`

Same schema as the catalog's starting equipment (SRD classes and backgrounds). In backgrounds
`gold` is not allowed: the alternative starting wealth belongs only to classes (`classes[].startingEquipment`).

```json
"startingEquipment": {
  "fixed": [
    { "item": "quarterstaff", "quantity": 1 },
    { "item": "sample-realms-cheap-spyglass" },
    { "item": "explorers-pack" }
  ],
  "choices": [
    {
      "description": "(a) a martial weapon or (b) two daggers",
      "choose": 1,
      "options": [
        { "label": "Any martial weapon", "category": "martial-weapons", "categoryChoose": 1 },
        { "label": "Two daggers", "items": [{ "item": "dagger", "quantity": 2 }] },
        {
          "label": "Shield and two simple weapons",
          "items": [{ "item": "shield" }],
          "categories": [{ "category": "simple-weapons", "choose": 2 }]
        }
      ]
    }
  ],
  "fixedGoldCp": 1000
}
```

| Field | Type | Rules |
| --- | --- | --- |
| `fixed` | `StartingItem[]?` | Items received by every character with the background. |
| `choices` | `Choice[]?` | (a)/(b)/(c) choices, in the order of the book. |
| `fixedGoldCp` | `int?` | Money included, in copper pieces (15 gp = `1500`), 0-10,000,000. |
| `localized` | — | Each `Choice` translates `description`, each option `label`, each `StartingItem` `name` ([see below](#translations-localized)). Items show the catalog item's resolved name with `originalName`. |
| `gold` | — | Not allowed in backgrounds (error with its path). |

**`StartingItem`**: `item` (**required**: index of an item **from the SRD** —`chain-mail`,
`explorers-pack`— **or from the pack itself**), `quantity` (`int?`, 1-1000, default 1) and `name`
(`string?`, ≤ 200: the name it is shown with, if not the item's own). Equipment packs
(`explorers-pack`...) are kept as a single item; the API adds their contents (the item's `contents`)
to display them.

**`Choice`**: `description` (`string?`, ≤ 10,000; if missing, the API joins the labels of the
options with "or" in the language of the request), `choose` (`int?`, options to pick, 1 up to the number of options; default 1) and
`options` (**required**, at least one).

**`Option`**: `label` (**required**, ≤ 200), `items` (`StartingItem[]?`, fixed items of the
option) and choices by category: `categories` (`[{ "category", "choose", "proficientOnly" }]`,
`choose` 1-20, default 1) or, as a shortcut for a single category, `category` + `categoryChoose`
(+ `proficientOnly`). Each option must include items or at least one category. The categories are
indices of the SRD equipment categories (`simple-weapons`, `martial-weapons`,
`martial-melee-weapons`, `holy-symbols`, `musical-instruments`, `artisans-tools`, `arcane-foci`,
`druidic-foci`, `equipment-packs`...); `GET /api/v1/systems/dnd5e/catalog/equipment-categories/{index}`
lists their items. `proficientOnly` (`bool?`, default `false`, only together with a category): with
`true` the app offers only the items of that category the character is already
proficient with ("a musical instrument you are proficient with"). An option with items whose
`label` ends in `(if proficient)` (the SRD wording, as in "Chain Mail (if proficient)") is offered
only when the character is proficient with its items: the API sends the option's `proficiencies`
(the item index, its plural forms and its group, such as `heavy-armor` and `all-armor` or
`martial-weapons`) and the app hides the option when none of them is among the class proficiencies,
the race and subrace `grants` or the `grants` of the chosen subclass's level-1 entry.

The API returns the resolved equipment in `GET /api/v1/systems/dnd5e/catalog/backgrounds` (`startingEquipment`, or
`null` if the background does not define it): each item with `item`, `templateId`, `name` and `quantity`, and
each category with `category`, `name`, `choose` and `proficientOnly`. The tools the background gives
without choosing are the `fixed` entries of its `choices.tools` groups, which count as proficient for
`proficientOnly`.

### `Trinket`

Trinket table that the player rolls (1d100) when creating the character. The table is not part of the SRD,
so it only exists if some pack defines it; without it the wizard asks for the trinket to be described and
adds it as a custom "Trinket" item.

| Field | Type | Rules |
| --- | --- | --- |
| `roll` | `int` | **Required**, 1..100, with no repeats within the pack. Numbers with no entry are described by hand. |
| `item` | `string` | **Required**. Index of an SRD item or of the pack itself. |

Typically each trinket is an item in the pack with `"category": "Other"`,
`"subcategory": "Trinket"` and no `costCp` or `weightLb`:

```json
"items": [
  { "index": "sample-realms-blue-marble", "name": "Sample Blue Marble",
    "category": "Other", "subcategory": "Trinket",
    "description": ["A glass marble that never rolls downhill (fictitious text)."] }
],
"trinkets": [
  { "roll": 1, "item": "sample-realms-blue-marble" },
  { "roll": 2, "item": "dagger" }
]
```

If several packs define the same `roll`, the **last one imported** wins (reimporting a pack
puts it in front again). `GET /api/v1/systems/dnd5e/catalog/trinkets` returns the effective table sorted by
roll: `[{ roll, templateId, index, name, description }]` (empty with only the SRD).

### `RollTable`

Generic roll table: the app shows it in the compendium ("Tables" section) and, if it has a subclass,
in the combat panel of characters of that subclass, and a [trigger](#triggers) `RollTable` effect can
offer it after an event. It is not part of the SRD.

| Field | Type | Rules |
| --- | --- | --- |
| `key` | `string` | **Required**, lowercase letters, numbers and hyphens, ≤ 100, unique within the pack. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name` ([see below](#translations-localized)). |
| `dice` | `string` | **Required**: `d2`, `d3`, `d4`, `d6`, `d8`, `d10`, `d12`, `d20` or `d100`. |
| `entries` | `Entry[]` | **Required**: `{ "from": int, "to": int?, "text": string }`. A missing `to` = `from`; `text` required, ≤ 2000. An entry may carry `localized` with `text` ([see below](#translations-localized)). |
| `classIndex` | `string?` | Class from the catalog. If `subclassIndex` is given, it is deduced from it. |
| `subclassIndex` | `string?` | Subclass from the SRD, from the pack itself or from a pack in `requires`. |

The entries must cover **all** the die's results (1..N) **with no gaps or overlaps**; the
error indicates the missing range or the overlapping entry.

```json
"classes": [
  { "extends": "sorcerer", "subclasses": [ { "index": "sample-realms-spark", "name": "Sample Spark" } ] }
],
"rollTables": [
  {
    "key": "sample-realms-spark-surge", "name": "Sample Surge", "dice": "d100",
    "subclassIndex": "sample-realms-spark",
    "entries": [
      { "from": 1, "to": 50, "text": "Sparks fly from your fingers (fictitious text)." },
      { "from": 51, "to": 99, "text": "Nothing happens." },
      { "from": 100, "text": "Everyone sneezes (fictitious text)." }
    ]
  }
]
```

If several packs define the same `key`, the **last one imported** wins. `GET
/api/v1/systems/dnd5e/catalog/roll-tables` (optional filters `subclass=` and `class=`) returns the effective tables
sorted by name: `[{ key, name, dice, classIndex, subclassIndex, source, entries: [{ from, to,
text }] }]` (empty with only the SRD).

### `Creature`

Compendium creatures. The base pack carries every SRD 5.1 monster.
`GET /api/v1/systems/dnd5e/catalog/creatures` lists them by challenge rating and name, with the filters
`type=`, `maxCr=`, `fly=`, `swim=`, `q=` and `companionOnly=`; `GET .../creatures/{index}` gives the full
statistics (with `companionOnly` and `sameAs`). Companions and forms pick them by index
([companions](#levelsfeaturescompanion), [entities](#vehicles-and-forms-entity)).

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `subtype`, `description`, `languages` and `senses` (by sense key) ([see below](#translations-localized)). |
| `size` | `string` | **Required**: `Tiny`, `Small`, `Medium`, `Large`, `Huge` or `Gargantuan`. |
| `type` | `string` | **Required** (`beast`, `monstrosity`, `undead`...); `subtype` optional. |
| `alignment` | `string?` | ≤ 100. |
| `armorClass` | `int` | **Required**, 1–40; `armorClassType` optional ("natural armor"). |
| `hitPoints` | `int` | **Required**, 1–10,000; `hitDice` optional ("1d4+1") and `hitPointsRoll` optional (the full roll, "3d8+6"). |
| `speed` | `{ "walk": 30, "fly": { "value": 60, "tags": ["hover"] }... }?` | Feet per movement mode, 0–1,000: an integer, or `{ "value", "tags"? }` where `tags` are ≤ 5 free tags of ≤ 32 lowercase letters, numbers and hyphens (`hover`, `only-in-water`) that the app shows next to the speed ("fly 60 ft. (hover)"). The API always answers `{ "<mode>": { "value", "tags" } }`. |
| `abilities` | `{ "str": 10... }?` | Scores 1–30; any that are missing are 10. |
| `savingThrows`, `skills` | `{ "dex": 4 }?`, `{ "perception": 3 }?` | Bonuses, −10 to 30. |
| `damageVulnerabilities`, `damageResistances`, `damageImmunities`, `conditionImmunities` | `string[]?` | ≤ 30 entries. |
| `senses` | `{ "darkvision": "60 ft." }?` | Text per sense. |
| `passivePerception` | `int?` | 0–40, default 10. |
| `languages` | `string?` | Text. |
| `challengeRating` | `number` | **Required**, 0–30 (`0.125`, `0.25` and `0.5` for 1/8, 1/4 and 1/2). |
| `xp`, `proficiencyBonus` | `int?` | `proficiencyBonus` defaults to the one for the challenge rating. |
| `traits`, `actions`, `reactions`, `legendaryActions` | `Action[]?` | `{ "name", "description", "attackBonus"?, "damage"?: [{ "dice", "type" }], "save"?: { "dc", "ability" }, "multiattack"?, "usage"?, "localized"? }`; `localized` translates `name` and `description`, and the API adds `originalName` when the name differs. |
| `description` | `string[]?` | Paragraphs. |
| `companionOnly` | `bool?` | `true`: a creature only for companions and forms (a familiar's special form). The compendium list and the encounter "add creature" picker hide it, `companionOnly=true` lists only these, and adding it to an encounter gives 400 on `creatureIndex`. It is still found by index and offered by the companion features whose `creatures.indexes` name it. |
| `sameAs` | `string?` | Not in the base pack. The index of the base creature this one is (`"homunculus"`, no pack prefix). While the base catalog has it, the pack creature is hidden from the lists and finding its index returns the base creature, with the pack index as `index` and the base index as `sameAs`; companions, forms, encounter combatants and `creatures.indexes` that name the pack index keep working on the base data. While the base catalog lacks it, the pack creature is used as is (`sameAs: null` in the API). It is decided on each read, so a later base pack that adds the creature takes over without reimporting. The index still needs the pack prefix and cannot clash with another source. |

`usage` on an action or trait says how often it can be used. It is a label for the stat block: nothing counts or
recovers it.

| Field | Type | Rules |
| --- | --- | --- |
| `rechargeRoll` | `{ "dice", "min" }?` | Recharge on a roll: `dice` is one die (`1d4`, `1d6`, `1d8`, `1d10`, `1d12`, `1d20` or `1d100`; `d6` is read as `1d6`), `min` 2 to the die's faces. The app shows "Recharge 5–6" (or "Recharge 6" when `min` is the faces). Only alone. |
| `max` | `int?` | Uses, 1–20. **Required** without `rechargeRoll`. |
| `recharge` | `string?` | When the uses come back: a [recharge value](#recharge-values) except `Custom`. **Required** with `max`. The app shows "3/Day" for `Day`, "Recharges after a short or long rest" for `ShortRest`, "Recharges after a long rest" for `LongRest`, and "N uses (recharge)" for the rest. |

The API returns `usage: { max, recharge, rechargeRoll: { dice, min } }` (or `usage: null`) on every trait and action of
`GET .../creatures/{index}` and on companion attacks. The base pack maps the SRD usage: recharge on a roll, uses per day
(`recharge: "Day"`) and recharge after a rest (`max: 1` with `ShortRest`, or `LongRest` when only a long rest counts).

```json
{ "index": "menagerie-sample-ember-newt", "name": "Sample Ember Newt", "size": "Small", "type": "beast",
  "armorClass": 12, "hitPoints": 9, "challengeRating": 0.5,
  "traits": [{ "name": "Stubborn Spark", "description": "Stays at 1 hit point once.", "usage": { "max": 1, "recharge": "ShortRest" } }],
  "actions": [
    { "name": "Cinder Puff", "description": "A puff of warm ash.", "usage": { "rechargeRoll": { "dice": "1d6", "min": 5 } } },
    { "name": "Glow", "description": "Sheds dim light.", "usage": { "max": 3, "recharge": "Day" } }
  ] }
```

Errors with a path: `creatures[0].actions[0].usage.max` and `.recharge` (with `rechargeRoll`, or missing without it;
`Custom`), `.usage.rechargeRoll.dice` (not one allowed die) and `.usage.rechargeRoll.min` (outside 2 to the faces).

```json
{ "index": "menagerie-sample-homunculus", "name": "Sample Homunculus", "sameAs": "homunculus", "size": "Tiny",
  "type": "construct", "armorClass": 13, "hitPoints": 5, "challengeRating": 0 }
```

Errors with a path: `creatures[0].sameAs` (not a lowercase index, an index with the pack prefix, or a
`sameAs` in the base pack).

### `Condition`

`index` (**required**, with prefix), `name` (**required**, ≤ 200), `localized` (`name`, `description`;
[see below](#translations-localized)) and `description` (`string[]?`). They are added to the 15 SRD conditions (`GET /api/v1/systems/dnd5e/catalog/conditions`) and can be
applied to characters like the SRD ones.

### `Rule`

Rules documents with no mechanical effect (optional rules, firearms, auxiliary levels...):
the app shows them in the compendium's **Rules** tab, with search.

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `title` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `title`, `body` and `tags` (same number of tags) ([see below](#translations-localized)). |
| `category` | `string?` | Lowercase grouping key: `variant`, `multiclassing`, `equipment`, `combat`, `general` (default)... |
| `body` | `string[]` | **Required**: at least one paragraph ([rich text](#text-format)). |
| `tags` | `string[]?` | Tags for search. |

`GET /api/v1/systems/dnd5e/catalog/rules` (filters `q=` and `category=`) returns
`[{ index, title, category, tags, source }]`; `GET .../rules/{index}` adds `body`.

### `OptionalRule`

A house rule with a mechanical effect that a campaign turns on (DM or Owner) in its rules
(`GET/PUT /api/v1/systems/dnd5e/campaigns/{id}/rules`). The base SRD pack declares none: SRD 5.1
inspiration is one point.

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `kind` | `string` | **Required**: `inspirationStack` (inspiration points up to `max`) or `starterFeats` (the level 1 starter feat choice, [see Starter feats](#starter-feats)). Anything else is an error; new kinds come with code. |
| `name`, `localized` | `string`, `object?` | **Required** `name` (≤ 200); translations of `name` and `description` ([see below](#translations-localized)). |
| `description` | `string[]` | **Required**: at least one paragraph. |
| `parameters` | `Param[]` | Up to 5. `inspirationStack` **requires** a `max` parameter. `Param` = `{ index, name, localized?, min, max, default }` (`name` ≤ 200 and integers 0–20, `min ≤ default ≤ max`, all **required**; `localized` translates `name`; the campaign rules return it in the request language). |

```json
"optionalRules": [
  { "index": "my-pack-inspiration", "kind": "inspirationStack", "name": "Stacked inspiration",
    "localized": { "es": { "name": "Inspiración acumulable" } }, "description": ["Inspiration points stack."],
    "parameters": [{ "index": "max", "name": "Maximum", "min": 2, "max": 10, "default": 3 }] }
]
```

**Campaign.** `GET …/rules` adds `optionalRules: [{ index, kind, name, description,
source, parameters, enabled, values, language, original }]` with the rules of the campaign's active packs (`values` are the
campaign's, or the defaults while off). `PUT …/rules` takes `optionalRules: [{ index, enabled, values? }]`;
an unknown index or a value outside the parameter's range is a 400. A rule of a pack the campaign
disables stops applying. Effects: the character detail and the party carry `inspirationMax` (1 without
`inspirationStack`); `PATCH …/combat` with inspiration above the maximum is a 400.

### `AbilityScoreMethod`

A way to generate the six base ability scores that character creation offers. The SRD 5.1 has no
generation rules (it has no character creation chapter), so the base pack declares **none**; with no
method in the campaign's packs, the scores are typed in. A sheet patch may name the method it used
(`abilityScoreMethod`, with `baseAbilities`); the server then checks the six scores against it (400 when they
do not follow it). The examples below are invented.

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `kind` | `string` | **Required**: `roll`, `array` or `pointBuy`. |
| `name`, `localized`, `description` | | **Required** `name` (≤ 200); translations of `name` and `description`, and paragraphs, optional. |
| `dice`, `drop` | `roll` | **Required** `dice` `NdM` (1–10 dice, 2–20 sides); `drop`: dice dropped from each roll (0 to N−1, default 0). Each score must fall within the dice range. |
| `values` | `array` | **Required**: exactly 6 scores (1–30); the six base scores must be these values in any order. |
| `budget`, `min`, `max`, `costs` | `pointBuy` | **Required**: `min`–`max` (1–30), `budget` (1–999) and a cost for **every** score from `min` to `max` (`{ "8": 0, "9": 1 }`). Each score within `min`–`max`, total cost ≤ `budget`. |

A field of another kind is an error at its path.

```json
"abilityScoreMethods": [
  { "index": "my-pack-roll", "kind": "roll", "name": "Invented roll", "dice": "5d4", "drop": 2 },
  { "index": "my-pack-list", "kind": "array", "name": "Invented list", "values": [14, 13, 12, 11, 10, 9] },
  { "index": "my-pack-buy", "kind": "pointBuy", "name": "Invented buy", "budget": 20, "min": 8, "max": 14,
    "costs": { "8": 0, "9": 1, "10": 2, "11": 3, "12": 4, "13": 6, "14": 8 } }
]
```

`GET /api/v1/systems/dnd5e/catalog/ability-score-methods` (`campaignId=` scoped) returns them with
`count`, `sides`, `drop`, `values`, `budget`, `min`, `max` and `costs`.

### `HitPointMode`

How a level up adds hit points: `roll` (the player rolls the Hit Die and types the result) or `fixed` (the
class's fixed value). The base pack declares both, from the SRD 5.1 class "Hit Points" block ("Hit
Points at Higher Levels: 1dX (or N) + your Constitution modifier per level after 1st").

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required** (with prefix outside the base pack). |
| `kind` | `string` | **Required**: `roll` or `fixed`. |
| `name`, `localized` | | **Required** `name` (≤ 200) and translations of it. |

`GET /api/v1/systems/dnd5e/catalog/hit-point-modes` lists them. The campaign rules
(`GET/PUT …/campaigns/{id}/rules`) carry `hitPointModes` (each with `allowed`) and take
`hitPointModes: ["fixed"]` (kinds declared by the active packs, at least one; default all). The character's
`hpMode` is `Fixed` or `Roll`; a sheet patch or a level up with a mode the campaign does not allow is a 400.

### `NpcNameTable`

Tables for the NPC name generator: a name is a random `starts` + `middles` + `ends`, capitalised, plus a
random `families` entry when the table has any. The table whose `races` contains the NPC's race is used;
a table without `races` is the generic one. With no table in the campaign's active packs, the app does not
offer the generator.

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix. |
| `races` | `string[]?` | Race indexes the table is for. |
| `starts`, `ends` | `string[]` | **Required**: 1–100 non-empty syllables (≤ 40). |
| `middles` | `string[]?` | 0–100 syllables (≤ 40; `""` allowed). Without it, nothing goes in the middle. |
| `families` | `string[]?` | 0–100 family names (≤ 40). |

```json
"npcNames": [
  { "index": "my-pack-dwarf-names", "races": ["dwarf"], "starts": ["bar", "dur"], "middles": ["", "in"], "ends": ["ak", "or"], "families": ["Stonelight"] }
]
```

`GET /api/v1/systems/dnd5e/catalog/npc-names` (`campaignId=` scoped) returns
`[{ index, races, starts, middles, ends, families, source }]`.

### `Reference`

Vocabularies that the SRD ships with and that a pack can extend: an object with the lists
`languages`, `weaponProperties`, `armorProperties`, `equipmentCategories`, `damageTypes`, `magicSchools`,
`tools` and `spellTags`, whose entries are `{ "index", "name", "description"?, "localized"? }` (index with prefix; `localized` translates `name` and `description`).
`armorProperties` are armor properties (those added by [item upgrades](#specific-item-upgrades));
the `spellTags` entries also accept `spells` (`string[]?`) to tag spells of the SRD or of
other packs (see [spell tags](#spell-tags)). The `equipmentCategories` entries also accept `items` (`string[]?`, indices of items of the catalog or of the
pack): the category can then be used in starting equipment (`category`) and
`GET .../equipment-categories/{index}` lists those items. A pack's damage types
are valid wherever a damage type is requested (e.g. origin resistances).
`GET /api/v1/systems/dnd5e/catalog/reference/{kind}` (`languages`, `weaponProperties`...) returns
`[{ kind, index, name, description, source }]`.

## Formulas

One grammar for every field that computes a number from the character or a creature (class panels,
[resource formulas](#resource-formulas), [modifier values](#sheet-rule-modifiers) and the `scale` of
[scaling tables](#scaling-tables)). This section is the only list of names; there are no other spellings
(`proficiencyBonus`, `characterLevel`, `ability:<ability>` or a bare `walk` are errors). Companion
[`stats.*`](#levelsfeaturescompanion) (scopes `owner:` and `self:`) and
[`group.maxCount`](#companions-growth-and-group-limits) (`owner:` only) use it too. Spaces between terms are
allowed.

```
formula  := sum                     at most 200 characters, 4 levels of nesting, 20 terms
sum      := term (("+" | "-") term)*
term     := factor (("*" | "/") factor)*          "/" divides and rounds down
factor   := number | dice | name | call | "(" sum ")"
number   := 0–999
dice     := count "d" sides         count: 1–20, or "(" sum ")" (evaluated, kept within 0–40)
                                    sides: 4 6 8 10 12 20 100, or hitDie of a creature (self:hitDie or (self:hitDie))
call     := ("min" | "max" | "ceil") "(" sum ("," sum)* ")"
name     := [scope ":"] name
```

- **Dice** are only added at the top level: `2d6+mod:dex` is valid, `2*1d6`, `3-1d6`, `(1d6+1)` and
  `min(1d6,2)` are not. A formula is always "dice + constant": the server reports its `min`, `max`, the text
  (`3d8+4`) and one breakdown line per top-level term. A dice count of 0 adds nothing.
- `min` and `max` take two or more values; `ceil` takes one division and rounds it up (`ceil(level/3)`).
  A division by zero gives 0.
- **Terms** are the numbers, dice and names of the formula (at most 20). Nesting counts parentheses and calls.
- **Scopes**: no scope is the character the element belongs to; `owner:` is the owner of a companion or
  entity; `self:` is the companion or entity; `pilot:` is the character that pilots an entity. Each field
  says which scopes it accepts (panels: no scope). An unknown name, a scope the field does not accept or a
  name that does not exist in its scope is an error at the field's path.

| Name | Scopes | Value |
| --- | --- | --- |
| `prof` | all | Proficiency bonus. |
| `mod:<ability>`, `score:<ability>` | all | Ability modifier and score (`str`, `dex`, `con`, `int`, `wis`, `cha`). |
| `mod:max(<ability>,<ability>,…)` | all | The highest of those modifiers. |
| `mod:$<choiceKey>` | all, where the field has ability choices | Modifier of the ability picked in that ability choice of the same element: one pick shared by every formula that names it. |
| `level` | none, `owner:` | Character level. |
| `classLevel`, `halfClassLevel`, `halfClassLevelUp` | none, `owner:` | Level in the class that grants the element; half of it rounded down or up. |
| `classLevel:<class>` | only as a `scale` | Level in the named class (0 if the character has none). |
| `resource:<key>` | none, in resource fields, modifier values and `scale` | Uses left of a resource of the character. |
| `counter:<key>` | none, in resource fields, modifier values, counter `max` and `scale` | Current value of a [counter](#counters) of the character (0 without a value). |
| `spellAttack`, `spellDc` | none, `owner:` | Spell attack bonus and save DC of that class (0 if it casts no spells). |
| `ac`, `hpMax` | none, `owner:` | Armor class and hit point maximum. |
| `hp`, `hitDie`, `hitDice`, `ac` | `self:` | Hit points of the stat block, sides and number of its hit dice, armor class. |
| `speed:<mode>` | `self:`; `speed:walk` with no scope in `Speed` modifier values | Speed (`walk`, `swim`, `fly`, `climb`, `burrow`). |
| `attacksPerAction` | `pilot:` | Attacks of the pilot's Attack action. |

A choice key or another keyed name reads lowercase letters, digits and hyphens, so write a space before a
minus that follows it (`mod:$sample-weapon - 1`). Challenge rating is not a formula name.

### Resource formulas

Resource `max`, `dice`, `diceByLevel` values, `regain` and `spend.max` (and `regain` in a
[`uses` block](#uses-block)) use this grammar with no scope and the [names](#formulas) that do not come
from the finished sheet (no spell attack, spell DC, armor class or hit point maximum).
`max` and `spend.max` cannot have dice.
A bare die is not a formula: write `1d6`, not `d6`.

### Scaling tables

Every table by level listed here accepts a `scale` next to it that says which variable picks the entry. The
`scale` is one [formula name](#formulas) with no scope: `level`, `classLevel`, `classLevel:<class>`, `prof`,
`score:<ability>`, `resource:<key>` or `counter:<key>`. Level scales (`level`, `classLevel`, `classLevel:<class>`) take keys
1–20, the others 0–999. Most tables default to `classLevel`; natural weapon and breath weapon damage default
to `level`.

The highest key not above the value applies; below the first key the table gives nothing (each field says
what happens then). Without `scale` the table keeps its default variable. A `scale` without its table is an
error. Where it lives:

| Table | `scale` |
| --- | --- |
| Resource `diceByLevel` and `rechargeByLevel` | `scale` of the resource (one for both) |
| Resource `max.byLevel` | `max.scale` |
| Modifier `value` | `{ "byLevel": {...}, "scale": "..." }` in place of the number (see [sheet rule modifiers](#sheet-rule-modifiers)) |
| `MartialArts` `dieByLevel` | `scale` of the modifier |
| Panel `die` row `byLevel` | `scale` of the row |
| Panel `values.<name>` and state `modifiers[].value` | `{ "byLevel": {...}, "scale": "..." }` |
| `itemEnhancement.maxPerItemByLevel` | `itemEnhancement.scale` |
| Natural weapon and breath weapon `damageByLevel` | `scale` of the weapon |

A breakdown line from a table with `scale` reads "<name>: Table by <variable> (<value>)", for example
"Sample Adamant: Table by classLevel:fighter (5)". `rank` does not exist in this system.

Examples (fictitious elements): a panel note of the class "Lamplighters" `"8+prof+mod:wis"` (13 for proficiency
3 and Wisdom +2); a heal `"1d10+classLevel"`; a recovery budget `"ceil(classLevel/2)"`; a companion "Ash
Owl" with `"owner:prof+self:hp"` hit points or `"(self:hitDice)d(self:hitDie)+owner:mod:wis"`.

## Validation errors

The pack is validated in full before anything is written. If it has errors, the API responds `400` with a
ProblemDetails whose `errors` field is a **list** of `"path: message"` texts, with the path in the
JSON (at most 100; the rest is summarized in one line):

```json
{
  "status": 400,
  "title": "The content pack is not valid.",
  "detail": "The content pack has 3 errors.",
  "errors": [
    "items[3].modifiers[0].kind: Unknown modifier type. Allowed values: AbilityBonus, ...",
    "spells[0].index: Must start with \"sample-realms-\" (the pack id).",
    "classes[0].extends: The class 'artificer' does not exist in the catalog (it must be from the SRD or from a pack in \"requires\")."
  ]
}
```

JSON syntax or type errors (text where a number is expected) are reported one by one, with
the line and position.

### Validating a pack without a server

Each release attaches `opentrpg-pack-validate-<version>-linux-x64` and
`opentrpg-pack-validate-<version>-win-x64.exe` (self-contained, no .NET needed) and
`content-pack.schema.json`. The validator embeds the SRD base pack and runs the same validation as the
import, without a database:

```bash
opentrpg-pack-validate content-packs/sample-echoes.json --requires content-packs/sample-lands.json
```

It prints the same `path: message` lines as the import and exits with `0` (valid), `1` (errors) or `2`
(usage or a file it cannot read). Packs named after `--requires` are validated first, in order, and
are what the pack can reach besides the SRD; an error in one of them is printed with its file name.
`opentrpg-pack-validate --schema [<out.json>]` writes the JSON Schema. From the repository:
`cd server && dotnet run --project tools/PackValidator -- <pack.json>`.

The schema is generated from the server's pack models (`docs/content-pack.schema.json`; a test fails when
it is stale, regenerate it with `dotnet run --project tools/PackValidator -- --schema ../docs/content-pack.schema.json`
from `server/`). It covers the shape (names, types, unknown keys, `formatVersion`), not the references
or the rules that need the catalog: those are the validator's job.

## Import, reimport and delete

Instance administrator only.

- **From the app**: Administration → Packs → "Import pack" and choose the `.json` file.
- **With the API** (fictitious `URL` and credentials; use those of your instance):

  ```bash
  URL=https://trpg.example.com
  TOKEN=$(curl -fsS -X POST "$URL/api/v1/auth/login" \
    -H 'Content-Type: application/json' \
    -d '{"email":"admin@example.com","password":"change-me"}' | jq -r .accessToken)

  # Multipart with the "file" field...
  curl --fail-with-body -X POST "$URL/api/v1/admin/content-packs" \
    -H "Authorization: Bearer $TOKEN" -F "file=@content-packs/sample-echoes.json;type=application/json"

  # ...or the JSON as the body
  curl --fail-with-body -X POST "$URL/api/v1/admin/content-packs" \
    -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
    --data-binary @content-packs/sample-echoes.json

  curl -fsS "$URL/api/v1/admin/content-packs" -H "Authorization: Bearer $TOKEN"     # list
  curl -fsS -X DELETE "$URL/api/v1/admin/content-packs/sample-echoes" -H "Authorization: Bearer $TOKEN"
  ```

| Request | Response |
| --- | --- |
| `GET /api/v1/admin/content-packs` | `200 [{ id, systemId, name, version, formatVersion, edition, releasedOn, isBase, importedAt, counts, requires, language, kind, translates }]` (`edition` and `releasedOn` `null` when the pack does not declare them; `kind` is `Content` or `Translation`; `translates` is empty for content packs), the base pack (`srd`) included |
| `POST /api/v1/admin/content-packs` | `201 { id, systemId, name, version, formatVersion, requires, counts, kind, language, translates }`, `400` (errors), `409 base-pack` (base pack id), `409 import-affects-characters` (see below), `413` (> 20 MB) |
| `POST /api/v1/admin/content-packs?dryRun=true` | `200` with the [reimport report](#reimport-report-and-renames); validates like the import (same `400`) and writes nothing |
| `POST /api/v1/admin/content-packs?confirm=true` | Imports even when the report lists affected characters (`201`) |
| `DELETE /api/v1/admin/content-packs/{id}` | `204`; `404` if it does not exist; `409 base-pack` for the base pack; `409 required-by` if another pack requires it |
| `GET /api/v1/systems/dnd5e/catalog/sources` (any user) | `200 [{ id, name, version, isBase, enabled }]`: the SRD first and then the packs, to label the content. With `?campaignId=`, `enabled` says whether it is active in that campaign; without it, `null`. |

`counts` holds the number of imported `classes`, `subclasses`, `features`, `feats`, `optionSets`, `options` (feats
included), `levelChoices` (generated ones included), `items`, `spells`, `races`, `subraces`,
`raceExtensions` (races extended with `extends`), `traits`, `backgrounds`, `trinkets`, `rollTables`,
`creatures`, `conditions`, `rules`, `reference` and `itemOverrides`.

### Activating packs in a campaign

| Request | Response |
| --- | --- |
| `GET /api/v1/campaigns/{id}/content-packs` (members) | `200 [{ id, name, version, edition, releasedOn, isBase, enabled, requires, kind, language, translates }]`: the packs of the campaign's system; the base one is always `enabled`. |
| `PUT /api/v1/campaigns/{id}/content-packs` (Owner or DM) `{ "packIds": ["sample-echoes"] }` | `200` with the list above. It **replaces** the set of active packs (the base one is ignored). `400 unknown-pack` if an id does not exist or belongs to another system; `400 missing-requirement` if a pack in `requires` is not activated. It emits `campaign.updated` through the campaign hub. |

**Reimporting** (same `id`, same or different `version`) replaces all the pack's content in a
transaction and keeps its activation in campaigns. Classes and items are updated by
`index` (items **keep their identifier**, so the inventories, shops and stashes that
use them keep working); an item that disappears from the pack is deleted, unless it is in use.

### Reimport report and renames

The importer keeps, per pack, a hash and the name of every element with an `index` in the sections
`abilityScoreMethods`, `backgrounds`, `classes` (without its subclasses), `conditions`, `creatures`,
`feats`, `hitPointModes`, `items`, `optionalRules`, `options` (inside `optionSets`), `races` (without
its subraces), `rules`, `skills`, `spells`, `subclasses`, `subraces` and `traits`. The hash covers the
element as written in the pack (without its `index`; inherited `defaultProvenance` does not count).
Elements without an `index` (extensions with `extends`, item overrides, trinkets, tables) are not
compared.

`?dryRun=true` compares the new file with the installed version:

```json
{
  "packId": "sample-echoes", "name": "Sample Echoes", "version": "3.1.0", "previousVersion": "3.0.0",
  "added": [{ "type": "spells", "index": "sample-echoes-distant-echo", "name": "Distant Echo" }],
  "changed": [{ "type": "feats", "index": "sample-echoes-keen-ear", "name": "Keen Ear" }],
  "removed": [{ "type": "items", "index": "sample-echoes-echo-bullet", "name": "Echo Bullet" }],
  "renamed": [{ "type": "spells", "from": "sample-echoes-wave", "to": "sample-echoes-sound-wave" }],
  "affected": { "campaigns": [{ "id": "…", "name": "The Tower", "characters": [
    { "id": "…", "name": "Wick", "owner": "Robin", "uses": [
      { "type": "feats", "index": "sample-echoes-keen-ear", "change": "changed", "name": "Keen Ear" }
    ] }
  ] }] }
}
```

A first import lists everything as `added` and affects nobody. A character is affected when its
race, subrace, background, classes, subclasses, spells (known or concentrating), feats and options
chosen, companions or inventory items use a removed, changed or renamed element (`change`:
`removed`, `changed`, `renamed`; `index` is the one the character has today). Every element carries
its `name` in the language of the request when the pack gives one in `localized`, the pack's own name
otherwise; `owner` is the display name of the character's player (`null` when nobody owns it).

When the report has affected characters, the import without `?confirm=true` answers `409` with
`code: "import-affects-characters"` and the report in `report`; nothing is written. With no affected
characters it imports as always. The app always asks for the report first when it replaces an
installed pack and confirms after showing it.

`renames` (root) declares indices of the previous version that this version calls differently.
`type` is one of the section names above, `to` must exist in this pack and `from` must not; a
`from` may appear once. Errors point at `renames[i].type`, `.from` or `.to`. On import, every
character reference to `from` moves to `to`: race, subrace and background, class levels (and the
class of known spells and choices), subclasses, known spells and concentration, feats and options in
choices (selected and replaced), companions and inventory items (the item keeps its identifier). A
`from` that the installed version does not have is ignored.

After the import, a feat or option chosen before a change shows in `invalidChoices` with
`code: "content-changed"` ("This content changed in a new version of its pack after it was
chosen.") and, when the element disappears, `code: "content-removed"` ("This content was removed
from its pack in a new version."). The player replaces them with the usual flow
(`POST …/invalid-choices`, retraining or a sheet edit); a choice made after the import is not marked.

The other uses of the report (class, subclass, race, subrace, background, spell, companion creature,
inventory item) show in `invalidChoices` as **content notices**: `kind: "content"`, `setId` with the
section name (`classes`, `spells`, `items`…), `item { index, name }` (the index when the element is
gone and the sheet has no name for it), `level` with the class level for a class or subclass (`0`
otherwise), `classIndex` for a class, a subclass or a class spell, and the same two codes. A changed
element reads "This content changed in a new version of its pack."

```json
{ "replaceKey": "replace.sample-echoes-wave", "classIndex": "wizard", "key": "sample-echoes-wave", "level": 0,
  "kind": "content", "setId": "spells", "item": { "index": "sample-echoes-wave", "name": "Wave" },
  "reason": "This content changed in a new version of its pack.", "code": "content-changed" }
```

- `content-changed` is informational: the owner player or a DM marks it as read with
  `POST /api/v1/systems/dnd5e/characters/{id}/content-notices/acknowledge` `{ "type": "spells", "index":
  "sample-echoes-wave" }`, without approval, and gets the character back. It answers `404` when the
  character has no notice for that element and `403` to other players. A changed feat or option can be
  acknowledged the same way instead of replaced.
- `content-removed` replaces the `catalogMissing` flag of that element (no double notice). It is fixed
  where the element is used: the DM changes race, subrace, background, class or subclass in the sheet
  editor, a spell is removed or replaced in the spell list, the companion is changed, the item is removed
  from the inventory. The notice goes away once the character no longer uses the element.

A later version that brings the old content back (same hash) clears either notice, and a rename moves it
to the new index.

**Deleting** removes all the pack's content from the catalog and its activation in campaigns (the packs
that require it must be deleted first). Characters keep the indices
they used and still load: the sheet marks `catalogMissing` on classes, subclasses and spells that
no longer exist (and `raceCatalogMissing`/`backgroundCatalogMissing`), and an unknown class counts as
d8 with no features. The pack's items that are in use are kept for those entries, but stop
appearing in the catalog. Reimporting the pack restores everything.

Catalog content indicates its origin in `source` (`srd`, `homebrew` for campaign items or
the pack `id`). Updating the SRD (a new server version) does not touch packs, and database
backups include them.

## Level choices and options

A pack can extend the **level-up wizard**: add options to the SRD sets
(feats to `feats`, styles to `fighting-styles`, invocations to `eldritch-invocations`...), create new
sets, declare the choices of its classes and subclasses (and of the classes it extends) and what
they grant.

### Fictitious example

It adds a feat to the SRD `feats` set and a fighter subclass with a level 3 choice from
a new set:

```json
{
  "formatVersion": 1,
  "id": "sample-lands",
  "name": "Sample Lands",
  "version": "2.0.0",
  "optionSets": [
    {
      "setId": "feats",
      "options": [
        {
          "index": "sample-lands-tireless-lookout",
          "name": "Tireless Lookout",
          "description": ["Sample text: you never let your guard down. You gain +1 to Wisdom and +2 to initiative."],
          "prerequisitesText": "Prerequisite: Wisdom 13 or higher",
          "prerequisites": { "abilities": { "wis": 13 } },
          "modifiers": [{ "kind": "InitiativeBonus", "value": 2 }],
          "abilityIncrease": { "amount": 1, "from": ["wis"] }
        }
      ]
    },
    {
      "setId": "sample-lands-oaths",
      "name": "Oaths of the Guard",
      "options": [
        {
          "index": "sample-lands-oath-of-the-wall",
          "name": "Oath of the Wall",
          "description": ["Sample text: while you wear armor, you gain +1 to AC."],
          "modifiers": [{ "kind": "ArmorClassBonus", "value": 1, "condition": { "not": { "armor": "None" } } }]
        },
        {
          "index": "sample-lands-oath-of-the-beacon",
          "name": "Oath of the Beacon",
          "description": ["Sample text: you know the light cantrip and can cast a flash a number of times equal to your proficiency bonus."],
          "grants": { "cantrips": ["light"] },
          "resource": { "key": "sample-lands-flash", "name": "Flash", "max": "prof", "recharge": "LongRest" }
        }
      ]
    }
  ],
  "classes": [
    {
      "extends": "fighter",
      "subclasses": [
        {
          "index": "sample-lands-guard",
          "name": "Guard of the Lands",
          "flavor": "Martial Archetype",
          "description": ["Fictitious guardians sworn to protect the roads of the Sample Lands."],
          "levels": [
            {
              "level": 3,
              "features": [
                {
                  "index": "sample-lands-oath",
                  "name": "Oath",
                  "description": ["Sample text: on joining the Guard you swear an oath."]
                }
              ],
              "grants": { "skills": ["perception"] }
            }
          ],
          "levelChoices": [
            {
              "level": 3,
              "key": "oath",
              "name": "Oath",
              "kind": "OptionSet",
              "setId": "sample-lands-oaths",
              "choose": 1,
              "note": "Choose the oath of your Guard."
            }
          ]
        }
      ]
    }
  ]
}
```

The tests import an equivalent pack: `server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests/Fixtures/content-pack-option-sets-example.json`.
On leveling up to fighter 3, the wizard offers the "Guard of the Lands" subclass alongside the SRD ones and,
if it is chosen, also the "Oath"; at level 4, the feat appears next to Grappler.

### `OptionSet`

| Field | Type | Rules |
| --- | --- | --- |
| `setId` | `string` | **Required**. If it already exists in the SRD or in another pack (`feats`, `fighting-styles`, `eldritch-invocations`, `metamagic`, `pact-boons`, `favored-enemies`...), the options are **added** to that set. Otherwise it is a new set and its id carries the pack prefix. |
| `name` | `string` | **Required** in new sets (≤ 200); ignored in existing ones. |
| `localized` | `object?` | Translations of `name` ([see below](#translations-localized)). |
| `options` | `Option[]?` | Options of the set. |

### `Option`

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix (also when adding to SRD sets). |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `description`, `trigger` and `prerequisitesText` ([see below](#translations-localized)). |
| `description` | `string[]?` | Paragraphs. |
| `trigger` | `string?` | One line, ≤ 160: when it activates. See [requirements and triggers](#requirements-triggers-and-normalization). |
| `sound` | `string?` | Index of a [sound](#sounds) of the pack itself or of a pack in `requires`, played when it is used (data only today). |
| `prerequisitesText` | `string?` | ≤ 2000. Literal text of the prerequisite. |
| `prerequisites` | `Prerequisites?` | Version that the app checks (see below). |
| `modifiers` | `Modifier[]?` | ≤ 10 numeric effects: those of items plus `condition`. |
| `triggers` | `Trigger[]?` | ≤ 5 effects fired by a target's roll (see [triggers](#triggers)). |
| `counters`, `counterSources`, `counterActions` | `Counter[]?`, `object[]?`, `object[]?` | Counters of the option, sources it adds to other counters and actions that add to a counter (see [counters](#counters)). |
| `abilityIncrease` | `AbilityIncrease?` | Feats: `{ "amount": 1-2, "from": ["str", "dex"] }`. Empty `from` = any ability; with only one, it is applied without asking; with several, the player chooses one when taking the feat. The cap of 20 is respected and the ability breakdown names the feat ("Sample Feat (level 4)"). |
| `grants` | `Grants?` | Proficiencies and spells it grants. |
| `resource` | `Resource?` | Limited-use resource that appears as an automatic resource of the character. |
| `cost` | `Cost?` | What it costs to **use** the option: `{ "resource": "ki", "amount": 2 }` (see below). |
| `choices` | `LevelChoice[]?` | Choices made **when taking** the option (without `level` or `after`; see below). Also in `feats[]`. |
| `levelChoices` | `LevelChoice[]?` | Choices the option adds to the choice's class at **later** levels (with `level`, a level of that class). |
| `parent` | `string?` | Index of another option **of this pack** that this option belongs under. Used by `within` linked choices (see `choices` below): the option is only offered when the linked choice's answer is that option. |

**`Prerequisites`** (all the given conditions must be met):

| Field | Meaning |
| --- | --- |
| `minLevel` | 1–20, level in the choice's class. |
| `pactBoon` | Index of the chosen pact boon (`pact-of-the-blade`). |
| `cantrip` | Index of a cantrip the character knows. |
| `abilities` | Minimum scores: `{ "str": 13 }` (1–30). Several abilities = all. |
| `races` | Race indices (from the SRD or a pack); being **one** of them is enough: `["elf", "half-elf"]`. |
| `proficiency` | `{ "armor": ["heavy"], "weapon": ["martial"] }`. Proficiencies the character must have, **all** of them. Armor: `light`, `medium`, `heavy`, `shields` or `exotic` (the fighter's and paladin's `all-armor` covers the three armors, not shields or exotic ones). Weapon: `simple`, `martial`, `exotic`, `bombs`, `simple-firearms`, `martial-firearms`, `exotic-firearms` or a weapon index (`longswords`). |
| `spellcasting` | `true`: being able to cast at least one spell (a casting class with slots or a spell from any source, racial cantrips included). |
| `characterLevel` | 1–20, **total** character level (unlike `minLevel`, which counts the choice's class). |
| `subclasses` | Subclass indices (from any class); having **one** is enough. |
| `options` | Indices of options from any set (feats included) that the character must have, **all** of them. Those chosen in the same level-up count. |
| `classFeature` | `spellcasting` (a character class casts spells without pact magic) or `pactMagic` (a class with pact magic). With `classes`, the class must be one of them. |
| `classes` | Class indices; the character must have a level in **one** (and, with `classFeature`, that feature in it). |
| `spellcastingAbilityMin` | 1–30: the spellcasting ability of any of its casting classes (of `classes`, if given) reaches that value. |
| `sizes` | Race sizes (`tiny`, `small`, `medium`, `large`, `huge`, `gargantuan`); **one** is enough. Without a race it is not checked. |
| `anyOf` | List of **at least two** alternatives with these same fields (no nested `anyOf`); meeting **one** in full is enough, in addition to the other fields. |

```json
"prerequisites": {
  "options": ["mypack-basic-signal"],
  "anyOf": [{"abilities": {"int": 14}}, {"abilities": {"wis": 14}}],
  "classFeature": "spellcasting",
  "classes": ["wizard", "mypack-echo-weaver"]
}
```

Unmet options appear in the wizard as not selectable, with the reason, which says what
is missing and what the character has ("Requires Strength 13; you have 10", "Requires being Elf or Half-Elf; you are
Human", "Requires proficiency with heavy armor; you do not have it"). If the option has no
`prerequisitesText`, the wizard shows one generated from these fields ("Strength 13,
proficiency with heavy armor").

In origin feats (`choices.feats` of a race, subrace or background) only `abilities`,
`races` and `sizes` count: the rest depends on classes the character does not have yet.

**`choices` and `levelChoices` of an option or feat.** They use the [`levelChoices`](#levelchoices) format
with the types `OptionSet`, `Skill`, `Expertise`, `Tool`, `Language`, `CantripsKnown`, `SpellsKnown`,
`Custom` and two more, only here:

| `kind` | Offers | On applying |
| --- | --- | --- |
| `SavingThrow` | The six abilities (or those in `from`); those already proficient are not selectable. | Proficiency in that saving throw. |
| `Weapon` | Weapon types from the campaign catalog (weapons without a rarity; magic weapons are never offered): `from` (indices) or `filter.weaponCategories` (`simple`, `martial`, `exotic`) and `filter.firearms` (`true` firearms only, `false` none). Each option describes the weapon (category, damage, versatile, range and properties) and carries its `itemId`. | Proficiency with that weapon (by index). |
| `Resistance` | Damage types: those in `from` (from the SRD or from the `reference.damageTypes` vocabulary) or the 13 of the SRD; those already resisted are not selectable. They are shown translated ("Cold"). | Resistance to that type, in the sheet's `resistances` with the option's name ("Elemental Endurance (level 4)"). |

Three more fields, only in these `choices` and `levelChoices` (`linkedTo`, below, is the third): `label` (`string?`, ≤ 200, shown on the
choice's card) and `fixed` (`string[]?`, only in `Skill`, `Tool`, `Language`, `SavingThrow`, `Weapon`
and `Resistance`): entries granted without asking when the choice is taken, validated like `from`.
They are shown as a read-only line, never offered as options and never replaced; a choice with
`choose: 0` and `fixed` grants only its fixed part.

**Linked choices.** `linkedTo` (`{ "choice", "rule" }`, only in these `choices` and `levelChoices`) ties a choice to another
choice of the same element:

| Field | Rules |
| --- | --- |
| `choice` | `abilityIncrease` (the ability the element's `abilityIncrease` raises; only in `choices`, and the element must declare `abilityIncrease`) or the `key` of another choice of the same list (in `levelChoices`, of the same `level`). Not the choice itself; links cannot form a cycle. |
| `rule` | `same`: the value **is** the linked answer. It is not asked: the server records it when the linked choice is answered and moves it when that answer changes later (retraining, a replacement at level-up or on a rest, an invalid choice replaced). Only for comparable values: `SavingThrow` linked to `abilityIncrease`, or a sibling of the same `kind`; `choose` must be 1 in both choices and `replace` is not allowed. `within`: the options are those whose `parent` is the linked answer. Both choices must be `OptionSet`; every option the choice offers must be in this pack and declare `parent`, and every `parent` must be an option the linked choice offers. |

In the level-up plan and in the origin choices (first class choices, with the `class.` prefix) the choice carries
`linkedTo: { "choiceKey", "rule" }` with the full key of the linked choice (`abilityIncrease` becomes the key of the
choice where the feat is taken, such as `asi`), and each option carries `parent`. A `same` choice comes with
`required: 0`: the wizard shows the value taken from the linked answer and sends nothing (an answer to it gives 400).
A `within` answer outside the linked answer gives 400. When the linked answer changes later, a `within` pick left
outside the new answer shows in `invalidChoices` with `code: "linked-choice-changed"`, and its replacement only offers
the options under the new answer. Errors point at `...linkedTo.choice`, `...linkedTo.rule`, `...choose`,
`...replace` and `...parent`.

```json
"feats": [
  {
    "index": "mypack-tenacious", "name": "Tenacious",
    "abilityIncrease": { "amount": 1, "from": [] },
    "choices": [
      { "key": "save", "name": "Saving Throw", "kind": "SavingThrow", "choose": 1,
        "linkedTo": { "choice": "abilityIncrease", "rule": "same" } }
    ]
  }
],
"optionSets": [
  { "setId": "mypack-schools", "name": "Schools", "options": [
    { "index": "mypack-tide-school", "name": "School of the Tide" },
    { "index": "mypack-ash-school", "name": "School of Ash" } ] },
  { "setId": "mypack-styles", "name": "Styles", "options": [
    { "index": "mypack-wave-style", "name": "Wave Style", "parent": "mypack-tide-school" },
    { "index": "mypack-ember-style", "name": "Ember Style", "parent": "mypack-ash-school" } ] },
  { "setId": "mypack-guilds", "name": "Guilds", "options": [
    { "index": "mypack-guild", "name": "Sample Guild", "choices": [
      { "key": "school", "name": "School", "kind": "OptionSet", "setId": "mypack-schools", "choose": 1 },
      { "key": "style", "name": "Style", "kind": "OptionSet", "setId": "mypack-styles", "choose": 1,
        "linkedTo": { "choice": "school", "rule": "within" } } ] } ] }
]
```

"Tenacious" raises the chosen ability by 1 and grants the saving throw proficiency of **that** ability; retraining the
feat to another ability moves the proficiency with it.

In the level-up plan, each `choices` choice appears with the key `<option index>/<key>` and
`requires: { "choiceKey", "index" }`: it is only asked (and only required) if that option is chosen in
that choice, also as the feat of an `AsiOrFeat` (`{"feat": "<index>"}`). Those in `levelChoices`
appear on reaching their class `level` if the character has the option, with the same key form.
The option index, the slash and the key cannot exceed 100 characters.
`replace` works as in class choices ([Replacing a choice](#replacing-a-choice)); the `onRest` choices of the
options the character has are offered at rests of that kind.

```json
{
  "index": "mypack-choir-signal",
  "name": "Choir Signal",
  "choices": [
    {"key": "tactic", "name": "Tactic", "kind": "OptionSet", "setId": "mypack-tactics", "choose": 1},
    {"key": "weapon", "name": "Exotic Weapon", "kind": "Weapon", "choose": 1, "filter": {"weaponCategories": ["exotic"], "firearms": false}}
  ],
  "levelChoices": [
    {"level": 5, "key": "choir-5", "name": "Choir Voice", "kind": "SpellsKnown", "choose": 1}
  ]
}
```

The choices of an origin feat (race, subrace or background) are not asked for at creation.

**`Modifier`**: `kind`, `target` and `value` as in items, plus an optional `condition` (a
[`Condition`](#conditions) object): without it the modifier always applies; with it, only while the condition holds.

Bonuses appear in the breakdowns with the option's name and the level: "Oath of the Wall (level 3)".

**`Grants`**: `skills` (skill indices), `armor`, `weapons`, `tools`, `languages` (texts ≤ 100),
`savingThrows` (abilities), `cantrips` (spell indices) and `spells`
(`[{ "index": "hold-person", "minLevel": 3 }]`, `minLevel` optional: the class level from which it is
granted, and `atWill` optional: `true` casts it without spending a slot). Proficiencies are added with origin
"Class"; spells are always prepared. Spells and
cantrips must exist in the SRD or in the pack. In races and subraces (`races[].grants`,
`subraces[].grants`) `spellcastingAbility` and `spells[].uses` are also accepted, and
`minLevel` is the total level ([see Race](#race-and-subrace-grants)). Those two fields are also valid in
options, feats and subclass levels ([granted spells](#granted-spells-with-their-ability)).

#### Sheet rule modifiers

In options, feats and class or subclass features (not in items), `value` can be a text
[formula](#formulas) without dice instead of a number, with the same names as the
[resource formulas](#resource-formulas) (`classLevel` is the level in the choice's or feature's class);
`Speed` values also take `speed:walk`. The breakdown shows each top-level term with its origin:
"Sturdy (level 4): character level". Formulas are not allowed in `AbilityBonus`,
`AbilitySet`, `AbilityMax`, `ArmorClassFormula`, `CriticalRange`, `DeathSaveFailures`, `HitDiceRecovery`, `SpellSaveAutoFail`,
`DamageResistance` or `AttacksPerAction`.

`value` can also be a **scaling table**, `{ "byLevel": { "3": 17, "5": 18 }, "scale"?: "classLevel:fighter" }`,
on every `kind` except `AbilityBonus`, `AbilitySet`, `AbilityMax`, `HitDiceRecovery`, `MartialArts` and `DamageResistance`. Every entry
follows the `kind`'s range; the entry for the [scale variable](#scaling-tables) (default: level in the class
of the feature or option) applies, and 0 below the first key. Fictitious examples:

```json
{"kind": "ArmorClassFormula", "value": {"byLevel": {"3": 17, "5": 18, "10": 19, "18": 20}, "scale": "classLevel:fighter"}, "allowShield": false}
{"kind": "CriticalRange", "target": "spell", "value": {"byLevel": {"5": 19, "14": 18}}}
{"kind": "SpellSaveAutoFail", "value": {"byLevel": {"1": 1, "14": 2}}}
```

In addition to the item types, these `kind` values are accepted:

| `kind` | `target` | `value` | Effect |
| --- | --- | --- | --- |
| `ArmorClassFormula` | — | Base, 0–30 | AC = base + modifiers of `abilities` (≤ 3 abilities) + shield if `allowShield` (default `true`). It competes with the armor's AC: the highest wins (on a tie, the normal one) and the breakdown says which. The SRD unarmored defenses are two of these (barbarian: `dex` + `con`, `{"armor": "None"}`; monk: `dex` + `wis`, `allowShield: false`, `{"all": [{"armor": "None"}, {"shield": false}]}`). |
| `CriticalRange` | `weapon`, `spell` or none (both) | 2–19 | Minimum critical roll. Attacks carry `criticalRange` and `criticalRangeSource`, and the app highlights the critical on rolling. On weapons (`weapon` or no target) it accepts attack atoms. |
| `SpellSaveDcBonus`, `SpellAttackBonus` | Class index or none (all) | −10 to 30 or formula | Adds to the spell DC or attack. With `{"cantrip": true}` in its condition only to cantrips: the sheet gives `cantripSaveDc` and `cantripAttackBonus` (breakdowns `spellSaveDc.<class>.cantrip`, `spellAttackBonus.<class>.cantrip`). |
| `PassiveBonus` | `perception`, `investigation` or `insight` | −10 to 30 or formula | Adds to that passive score (the sheet also computes passive Investigation and Insight). |
| `AbilityMax` | Ability | 1–30 | Maximum of that ability instead of 20 (the lowest wins if there are several). Ability score improvements respect it. |
| `Speed` | `swim`, `climb` or `fly` | 0–200 or formula (`"speed:walk"` is the walking speed) | Another speed, in the sheet's `speeds` (`{ "<mode>": { "value", "tags" } }`, the highest wins) with its `speed.<mode>` breakdown. Optional `tags` (≤ 5, same format as creature speed tags) travel with that speed; `tags` on any other `kind` is an error. |
| `DeathSaveFailures` | — | 3–10 | Death saving throw failures that kill (`deathSaveFailuresToDie`; the app draws those boxes). |
| `HitDiceRecovery` | `all` | — (no `value`) | A long rest recovers **all** hit dice instead of half. |
| `MartialArts` | — | — (no `value`) | Martial arts: `dieByLevel` (**required**, die per class level, `{ "1": "d4", "5": "d6" }`; highest entry not above the level; `scale` picks another [variable](#scaling-tables), such as `classLevel:ranger`), `weapons` (item indices that count, ≤ 20) and `simpleMelee` (`true`: also simple melee weapons that are neither heavy nor two-handed). Unarmed strikes deal the die; with those weapons the attack may use Dexterity and the weapon die is at least the martial arts die. With several, the largest die wins; a `condition` (sheet atoms, e.g. `{"armor": ["None", "Light"]}`) limits when it counts. These three fields are an error on any other `kind`. |
| `SpellSaveAutoFail` | — | 1–5 or a table | A creature's saving throw against the character's spells fails automatically on a natural roll from 1 to `value`. The highest wins; every spellcasting entry carries `saveAutoFail` and `saveAutoFailSource`, and the sheet shows "Saves fail on 1-2". No `condition`. |
| `DamageResistance` | Damage type (SRD, the pack or its required packs) | — (no `value`) | Resistance to that damage type, added to the sheet's `resistances` with the feature as `source`/`label` (an earlier resistance to the same type wins). Accepts sheet atoms in its `condition`. |
| `Sense` | `blindsight`, `darkvision`, `tremorsense` or `truesight` | 1–1,000 feet, formula or a table | The sheet's `senses` (`{ "<sense>": { "value", "breakdown" } }`, breakdown key `sense.<sense>`); the highest wins. |
| `AttacksPerAction` | — | 1–10 or a table | Attacks per Attack action: the sheet's `attacksPerAction` (default 1, the highest wins) and `attacksPerActionSource`. |
| `PowerAttack` | `heavy` (heavy melee weapons) or `ranged` (ranged weapons) | 1–10 or formula | Power attack: with a **proficient** weapon of that kind, the player can subtract `value` from the attack roll to add double to the damage (5 → −5/+10, like Great Weapon Master or Sharpshooter; `"prof"` → −PB/+2·PB). Attacks carry `powerAttack` (`attackPenalty`, `damageBonus`, `source`) and the app shows a switch on the attack. Accepts attack atoms in its `condition`. |

```json
"modifiers": [
  {"kind": "ArmorClassFormula", "value": 10, "abilities": ["dex", "wis"], "condition": {"armor": "None"}},
  {"kind": "HitPointsMaxBonus", "value": "level"},
  {"kind": "CriticalRange", "target": "weapon", "value": 19},
  {"kind": "SpellSaveDcBonus", "value": 1, "condition": {"cantrip": true}},
  {"kind": "PassiveBonus", "target": "investigation", "value": 5},
  {"kind": "AbilityMax", "target": "con", "value": 22},
  {"kind": "Speed", "target": "swim", "value": "speed:walk"},
  {"kind": "DeathSaveFailures", "value": 4},
  {"kind": "HitDiceRecovery", "target": "all"},
  {"kind": "PowerAttack", "target": "heavy", "value": 5},
  {"kind": "DamageResistance", "target": "necrotic", "condition": {"state": "mypack-fury"}},
  {"kind": "Sense", "target": "darkvision", "value": {"byLevel": {"1": 30, "6": 60}}},
  {"kind": "AttacksPerAction", "value": {"byLevel": {"5": 2, "11": 3}}},
  {"kind": "MartialArts", "dieByLevel": {"1": "d4", "5": "d6", "11": "d8", "17": "d10"}, "weapons": ["shortsword"], "simpleMelee": true}
]
```

Errors with a path: `...modifiers[0].value` (invalid or unsupported formula), `...modifiers[0]` (target
or value out of range), `...modifiers[0].condition` and `...modifiers[0].condition.all[1].grip` (see
[Conditions](#conditions)) and
`...modifiers[0].abilities[1]`.

#### Sheet grants

`grants` (of options, feats, races, subraces and subclass levels) also accepts:

| Field | Effect |
| --- | --- |
| `resistances`, `immunities` | Damage types (SRD or `reference.damageTypes`). They appear in the sheet's "Defenses" section with their origin. |
| `conditionImmunities` | SRD conditions (`charmed`, `poisoned`...), or from the `conditions[]` of the pack itself or its required packs. |
| `removeSkills` | Skill indices (`["athletics"]`) whose proficiency is lost even if another source gives it. The sheet lists them in `lostSkills` (with their origin) and the skill is left without proficiency. Fixed list: there is no "to choose". |
| `size` | `tiny`, `small`, `medium`, `large`, `huge` or `gargantuan`: replaces the race's size (the last one wins). It changes carrying capacity (×½ tiny, ×2 large, ×4 huge, ×8 gargantuan) and warns when using heavy weapons while small or tiny. |
| `removeSavingThrows` | `{ "choose": 1-6, "from": ["str", "dex"] }`: saving throw proficiencies that are lost. If `from` has exactly `choose`, they are lost without asking; otherwise the player chooses (in origin feats, see [Starter feats](#starter-feats), and in level-up ones). The sheet lists them in `lostSavingThrows`. |
| `skillChoicesDelta` | −10 to 10: change in the class skills chosen when creating the character (−1: one fewer). Applied by the creation wizard. |
| `naturalWeapons` | Natural weapons: `{ "name", "damage"?, "damageByLevel"?: {"5": "1d8"}, "scale"?, "damageType", "finesse"?, "reach"?: 5-30, "uses"?, "condition"? }` (`damage` or the per-level table, dice `NdM` or fixed; the table reads the character level unless `scale` names another [variable](#scaling-tables)). They appear as proficient attacks (`natural: true`), using Strength or, if finesse, the better of Strength and Dexterity, and their `attackBreakdown`. With a [`uses` block](#uses-block) the weapon also creates an automatic resource named after it (key `naturalWeapon.<name in lower case, spaces as ->`, source `naturalWeapon`). With a `condition` ([sheet atoms](#conditions), e.g. `{"state": "<panel state>"}`) the attack line exists only while it holds; the resource stays. |
| `ignoreArmorStrength` | `true`: the walking speed is not reduced by worn armor whose Strength requirement (`strengthMinimum`) the character does not meet (the SRD dwarf: "Your speed is not reduced by wearing heavy armor"). The speed breakdown then has no armor line. Any other value is ignored. |

A `Resistance` to choose is declared as a choice of the option or feat (`choices`, see above).

```json
"grants": {
  "resistances": ["fire"], "immunities": ["poison"], "conditionImmunities": ["charmed"],
  "size": "small",
  "removeSavingThrows": {"choose": 1, "from": ["str", "con"]},
  "skillChoicesDelta": -1,
  "naturalWeapons": [{"name": "Sample Claws", "damage": "1d4", "damageByLevel": {"5": "1d6"}, "damageType": "slashing", "finesse": true}]
}
```

`grants.options` (options, feats and subclass `levels[].grants`; not in races, subraces or
backgrounds): indices of options from **any** set that the character receives without spending a
choice. They are registered as `granted` choices of the origin's class (the level at which the
option or the subclass was chosen) while the origin remains active, apply their effects and grants, are not
offered again and are not invalidated by their prerequisites. A granted option can grant
others. Classes have no per-level `grants`: what a class gives everyone is modeled as a feature.

```json
{"index": "mypack-double-signal", "name": "Double Signal", "grants": {"options": ["mypack-flash"]}}
```

**`Resource`**: limited-use resource that the app creates as an automatic resource of the character.

| Field | Type | Rules |
| --- | --- | --- |
| `key` | `string` | **Required**. Index, no required prefix. If it matches another automatic resource of the character, the one with the higher maximum is kept. |
| `name` | `string` | **Required**, ≤ 100. |
| `max` | `int`, `string` or object | Maximum uses (see below). |
| `recharge` | `string?` | One of the [recharge values](#recharge-values) (default `LongRest`). |
| `rechargeText` | `string?` | ≤ 200. **Required** when `recharge` or any `rechargeByLevel` value is `Custom`; an error otherwise. Shown to the player as the recharge. |
| `localized` | `object?` | Translations of `name` and `rechargeText`; the sheet and the class catalog answer the resolved name with `originalName` ([see below](#translations-localized)). |
| `rechargeRoll` | `object?` | `{ "dice": "d6", "min": 5 }`: fully recovered when the player rolls `min` or more on that die (see [recharge by die](#recharge-on-initiative-and-by-die)). |
| `dice` | `string?` | What each use rolls, a [resource formula](#resource-formulas): `"1d6"`, `"2d6"`, `"1d8+mod:wis"`. |
| `diceByLevel` | `object?` | Formula per class level: `{ "3": "1d8", "10": "1d10", "18": "1d12" }`. The highest entry not above the level applies; below the first, `dice` (or none). |
| `rechargeByLevel` | `object?` | Recharge per class level, same values as `recharge`: `{ "5": "ShortRest" }` (the SRD Bardic Inspiration, which recovers on a short rest from level 5). The highest entry not above the level applies; below the first, `recharge`. |
| `scale` | `string?` | The [scaling variable](#scaling-tables) of `diceByLevel` and `rechargeByLevel` (default `classLevel`). |
| `regain` | `string?` | How much a recharge recovers: `All` (default), `Half` (half of the maximum rounded down, at least 1) or a [resource formula](#resource-formulas) (`"1"`, `"1d6"`, `"1d4+mod:wis"`), rolled by the server at each recharge. |
| `spend` | `object?` | Variable spend: `{ "max": "5*prof", "onMiss": "Spend" \| "Keep" }` (see [variable spend](#variable-spend)). |
| `rollOnRest` | `object?` | Dice rolled when resting (see below). |
| `timing` | `string?` | When it is spent (see [timing and allows](#timing-and-allows)): `Any` (default), `OutOfTurn` or `Reaction`. |
| `allows` | `string[]?` | What one use lets the character do: `OwnAction` and/or `AllyAction`, no repeats, at most 2. |
| `playerRestore` | `bool?` | `true` lets the player give uses back by themselves (default `false`: see below). |

**Restoring uses.** `POST /api/v1/systems/dnd5e/characters/{id}/resources/{resourceId}/restore` restores uses
of a manual resource for anyone who may edit the character; an automatic resource is restored by the DM, or by
the player only when its `Resource` has `playerRestore: true` (403 otherwise). The SRD sorcery points carry it;
a trigger [`RestoreResource`](#triggers) effect needs it. The character's resources carry `playerRestore`.

**`max`** accepts five forms:

| Form | Example | Value |
| --- | --- | --- |
| Integer | `2` | 1–999. |
| Formula | `"prof"`, `"2*classLevel+mod:int"`, `"5*classLevel"` | A [resource formula](#resource-formulas) without dice; minimum 1. |
| Formula with minimum | `{ "formula": "mod:wis", "min": 0 }` | The formula; minimum `min` (0–999). |
| Table by level | `{ "byLevel": { "3": 4, "7": 5, "15": 6 }, "scale"?: "..." }` | The highest entry not above the class level, or the `scale` [variable](#scaling-tables) (values 0–999). Below the first entry, the character does not have the resource yet. |
| Table plus formula | `{ "byLevel": { "3": 2, "6": 3 }, "formula": "mod:con", "min": 1 }` | The table entry plus the formula; `min` defaults to 0. Below the first entry, no resource. |

The formula follows the [resource formulas](#resource-formulas): `"classLevel-1"`, `"ceil(level/2)"` and
`"max(1, mod:wis)"` are valid; dice are an error.
A formula with only constants must sum to 1–999 (0–999 with `min: 0`). The maximum never exceeds 999.

The sheet explains the maximum term by term: `"2*classLevel+mod:int"` at level 6 with Intelligence 16
is shown as "2 × Class level 12" + "Intelligence 3"; constants and the table entry
carry the name of the feature or option and its level ("Tactical Edge (level 3), table from level 7");
if the minimum is applied, the line "Minimum 1" appears. The character's resource includes `source` (feature or
option and level), `dice` (the evaluated text at the current level, such as `1d8+3`), `diceBreakdown`
(`{ text, parts: [{ label, text }] }`, one part per term) and `breakdown`; the Combat tab offers **Roll**
with that text, which spends a use and rolls it as is. The SRD's bardic inspiration uses the same
mechanism (1d6, 1d8 at 5, 1d10 at 10, 1d12 at 15). `regain` (`null` for `All`) and `spend` (`{ max, onMiss }`
with `max` evaluated) are also sent.

#### Variable spend

`spend: { "max": "<formula>", "onMiss": "Spend" | "Keep" }` lets the player spend several uses at once:

- the sheet asks how many, from 1 to the lower of `max` (evaluated, at least 1) and the uses left; the server
  rejects a larger amount;
- when the resource has no `dice`, the amount spent is shown as the roll result (damage equal to the points);
- with `onMiss: "Keep"` the dialog also asks whether the linked attack hit: a miss spends nothing (default
  `Spend`: the amount is spent either way).

Fictitious example, a pool of 5 × class level spent up to 5 × proficiency bonus and kept on a miss:

```json
{ "key": "sample-watch-touch", "name": "Sample Touch", "max": "5*classLevel", "recharge": "LongRest",
  "spend": { "max": "5*prof", "onMiss": "Keep" } }
```

**`rollOnRest`**: `{ "dice": "d20", "count": 2, "rest": "long" }` for features whose values are rolled when
resting (omen style). After that rest (`long`: long only; `short`: short and long) the
resource is left pending (`rollsPending`) until the player enters their physical rolls with
`POST /api/v1/systems/dnd5e/characters/{id}/resources/{resourceId}/rolls` (`{ "values": [14, 3] }`); the values are
stored in the resource (`rolls`). `dice`: `d4`, `d6`, `d8`, `d10`, `d12`, `d20` or `d100`; `count` 1–20.

Errors carry the exact path: `...resource.max`, `...resource.max.formula`, `...resource.max.min`,
`...resource.max.byLevel.3`, `...resource.max.scale`, `...resource.dice`, `...resource.diceByLevel.10`,
`...resource.scale`, `...resource.regain`, `...resource.spend.max`, `...resource.spend.onMiss`.

**`Cost`**: uses of a character resource that are spent **each time** the option is used (techniques
that cost ki, metamagic that costs sorcery points...).

```json
"cost": { "resource": "ki", "amount": 2 }
```

| Field | Type | Rules |
| --- | --- | --- |
| `resource` | `string` | **Required**. Key of an SRD class resource (`rage`, `bardic-inspiration`, `channel-divinity`, `wild-shape`, `second-wind`, `action-surge`, `indomitable`, `ki`, `lay-on-hands`, `sorcery-points`, `arcane-recovery`, `natural-recovery`) or the `key` of a `resource` of an option or of a subclass feature (from the pack or the catalog). |
| `amount` | `int` | **Required**, 1–20. |

Validation on import: if the option's set is used by choices of specific classes (from the pack or
the catalog), an SRD class resource must belong to one of those classes ("`rage` belongs to barbarian") and the
resource of a subclass feature, to a subclass of those classes. Resources of the pack's
options are always valid. If the set is not tied to a class (`feats`, or a set that no
choice uses yet), it is enough for the key to exist: an SRD class resource or a `resource` of the pack
or the catalog. Errors: `...cost.resource` (missing, not a valid index, does not exist or belongs to another
class) and `...cost.amount` (missing or outside 1–20).

In the app:

- **Level-up wizard**: the option's card shows "Cost: 2 Ki" (`cost` in the plan's
  options: `{ resource, resourceName, amount, label }`; the name is that of the character's resource, the SRD's
  or that of the `resource` that declares it).
- **Sheet**: the sheet's `optionCosts` lists the chosen options with a cost
  (`[{ index, name, resource, resourceName, amount, label }]`) and the "Choices" section shows them
  as "Calm Strike (2 Ki)".
- **Combat**: each resource carries `options` (the chosen options that spend it); the Combat tab
  lists them under the resource with their cost and a **Use** button that spends `amount` uses with
  `POST /api/v1/systems/dnd5e/characters/{id}/resources/{resourceId}/spend` (`{ "amount": 2 }`), without approval,
  like any resource use. The button is disabled if there are not enough uses left.

### `levelChoices`

In `classes[].levelChoices` (choices of the class, complete or extended with `extends`) and in
`classes[].subclasses[].levelChoices` (of the subclass). Each one:

| Field | Type | Rules |
| --- | --- | --- |
| `level` | `int` | **Required**, 1–20: class level at which it is chosen. |
| `key` | `string` | **Required**, lowercase letters, numbers and hyphens, ≤ 100. Unique per class, subclass and level; it cannot match a choice from the SRD or another pack (e.g. the fighter 4 `asi`). |
| `name` | `string` | **Required**, ≤ 200. |
| `localized` | `object?` | Translations of `name`, `note` and, in the `choices` of an option, `label` ([see below](#translations-localized)). |
| `kind` | `string` | **Required**: `Subclass`, `OptionSet`, `AsiOrFeat`, `Expertise`, `Skill`, `Language`, `Tool`, `CantripsKnown`, `SpellsKnown`, `SpellbookSpells` or `Custom`. |
| `setId` | `string?` | Set the options come from; **required** in `OptionSet`. It can be from the SRD, from another pack or from the pack itself. |
| `choose` | `int` | **Required**, 0–20: how many choices this level gives. In `SpellsKnown`/`CantripsKnown` of a subclass with `spellcasting` it can be omitted: the increase of its `spellsKnown`/`cantripsKnown` table over the previous level is used. |
| `from` | `string[]?` | Allowed options or, in `Language`/`Tool`, the possible values. Without `from`, the whole set: in `Language`, the catalog languages (SRD and the packs' `reference.languages`), with those the character already speaks not selectable; in `Tool`, free text. In `Tool`, each value is the **index** of a catalog item (`thieves-tools`, `lute`; from the SRD, from the pack itself or from another installed one), never its name: the import rejects other values. The option carries the item's name, description and `itemId`, and the choice a `note` that explains once what the proficiency gives. In `OptionSet` and `Custom` with `setId`, the indices can be from **any** set of the catalog or the pack: a set can reuse options from another (SRD fighting styles alongside its own). |
| `alsoFrom` | `string[]?` | `AsiOrFeat` and `OptionSet` only: other sets whose options are offered **as well**. In `AsiOrFeat`, the player can take an option from those sets instead of the improvement or the feat (sent as `{"feat": "<index>"}`). |
| `replace` | `Replace?` | When a choice already made with this key can be replaced ([see below](#replacing-a-choice)). Absent: never. |
| `cumulative` | `bool?` | Added to what was chosen at earlier levels. |
| `note` | `string?` | ≤ 2000. Clarification for the interface. |
| `filter` | `Filter?` | Spells: `spellList` (class or `any`), `spellLevels` (`[1, 2]`), `maxSpellLevelBySlots`, `source` (`list`, `spellbook` or `known`), `cantripsOnly`, `schools`, `schoolsExceptAt`, `ritualOnly` (only rituals and the class's `treatAsRitual`). `Expertise`: `tools` (item indices, ≤ 20: tool proficiencies the choice also offers, like the SRD rogue's `["thieves-tools"]`). |
| `after` | `string?` | Key of another choice of the same class and level (from the pack, from the base class or from the same subclass, or from the catalog) that is resolved **before** this one. See "Order of choices". |

**Level 1 choices of the starting class.** The `levelChoices` with `level: 1` of the class (not those
of a subclass or of type `Subclass`) do not go through level-up: the character answers them
at creation in `GET`/`PUT /api/v1/systems/dnd5e/characters/{id}/origin-choices` with the key
`class.<key>` and the same answer format as in `.../level-up` (`{ "class.estilo": { "options":
["fighting-style-defense"] } }`). They are stored as level 1 choices of the class, count toward the
sheet (modifiers, proficiencies, expertise, spells) and toward invalid choices, and a character with any
unanswered cannot be activated (400, `code: origin-choices-incomplete`). Once active,
only the DM can change them. `GET .../catalog/classes/{index}` indicates with `hasLevelOneChoices` whether the
class has any, and the creation wizard then adds the class choices step. Their `name` and `note` come
translated like in level-up, and a `Tool` choice without `from` asks for free text (`freeText`). An existing
character that never answered them receives them on their next level-up: if the new
level has a choice with the same key, their `choose` values are added together; otherwise it is added to the plan.

`AsiOrFeat` always offers the ability score improvement and the feats of the `feats` set (plus the
options from `alsoFrom`; each plan option carries its `setId` so the app groups them). `Custom`
choices are validated by count only. In `Expertise`, `from` limits the skills that can
be chosen (`["arcana", "nature"]`).

**Order of choices.** The wizard presents and the server resolves the choices of a level in
dependency order: those that can give skill proficiencies (`Skill`, `Subclass`, `OptionSet`,
`Custom` and `AsiOrFeat`, because their options can bring `grants.skills`) come before `Expertise`, and
each choice with `after` comes after the one it names. This way, expertise also offers the skills
gained at that same level:

- those chosen in a `Skill` choice of the level;
- those of the subclass's `levels[].grants.skills` (the one the character already has, or the one chosen at that
  level: a level 1 cleric domain that grants two skills and asks for expertise in them, which a
  character created without a subclass receives on choosing it at the next level-up);
- those of the `grants.skills` of the options and feats chosen at the level.

In the plan (`GET .../level-up`) those skills carry `requires: { "choiceKey", "index" }`: the option
is only valid if `index` is chosen in the choice `choiceKey` of the same level, and the app hides it until
then. On applying, the server recomputes the options with all the answers together and applies the
proficiencies before expertise; expertise in a skill that was not chosen gives 400.

`after` serves to fix the order when it is not the implicit one (a language after a skill, an
expertise before another choice...). Errors at `...levelChoices[0].after`: invalid key, the choice itself,
no choice with that key in the same class and level, or a cycle among the pack's choices.

```json
"levelChoices": [
  { "level": 3, "key": "scholar-language", "name": "Language", "kind": "Language", "choose": 1, "after": "scholar-skill" },
  { "level": 3, "key": "scholar-expertise", "name": "Expertise", "kind": "Expertise", "choose": 1 },
  { "level": 3, "key": "scholar-skill", "name": "Skill", "kind": "Skill", "choose": 1, "from": ["arcana", "history"] }
]
```

The wizard shows them in the order skill → language → expertise, and expertise offers the skill
chosen in the first step.

```json
"levelChoices": [
  { "level": 4, "key": "asi", "name": "Improvement or signal", "kind": "AsiOrFeat", "choose": 1, "alsoFrom": ["mypack-signals"] },
  { "level": 2, "key": "tactics", "name": "Tactics", "kind": "OptionSet", "setId": "mypack-tactics", "choose": 1,
    "from": ["mypack-fog-tactic", "fighting-style-defense"] }
]
```

An explicit `AsiOrFeat` at an improvement level replaces the one generated by the class.

#### Replacing a choice

`replace` (`{ "policy", "levels"?, "rest"?, "count"? }`) says when picks already made with the choice's key can
be swapped for other options, and how many each time:

| `policy` | Meaning |
| --- | --- |
| `everyLevel` | At every later level-up in that class (and at the level of the choice itself). |
| `whenGainingNew` | Only at a level-up where the same key grants new picks (`choose` > 0 at the new level). |
| `atLevels` | Only at a level-up to one of the class levels in `levels`. |
| `onRest` | Never at level-up: one replacement per rest of kind `rest` that the DM approves. |

- `levels` (`int[]`, class levels 1–20) is **required** with `atLevels` and not allowed with any other policy.
- `rest` (`short` or `long`) is **required** with `onRest` and not allowed with any other policy.
- `count` (1–5, default 1): how many picks can be replaced on each occasion (a level-up, or a rest of that kind).
- The policy of the choice at the new level applies; a key that has no choice at the new level uses the policy of
  its latest earlier choice that has one.
- The SRD declares `everyLevel` on the warlock's invocations and spells known and on the spells known of
  every class that knows its spells; the generated `SpellsKnown` choices carry it too.

```json
{ "level": 2, "key": "signs", "name": "Signs", "kind": "OptionSet", "setId": "mypack-signs", "choose": 1,
  "replace": { "policy": "atLevels", "levels": [6, 10] } },
{ "level": 3, "key": "songs", "name": "Songs", "kind": "OptionSet", "setId": "mypack-songs", "choose": 1,
  "replace": { "policy": "onRest", "rest": "long", "count": 2 } }
```

In the level-up plan (`GET .../level-up`) each choice carries `replace` (`{ policy, levels, rest, count }`) only when a
replacement is allowed at that level-up, with `known` filled with the picks that can be replaced; otherwise
`replace` is `null` and `known` is empty. A key with no choice at the new level appears only when its policy
allows a replacement there, with `choose: 0` and no `note` (the note of the earlier level is not repeated). The answer replaces with `replaced: ["<index>", ...]` (at most `count`
entries) and adds one new option to `selected` for each.

**Replacing on a rest.** `GET /api/v1/systems/dnd5e/characters/{id}/rest-replacements?kind=Short|Long` (owner or
DM) returns `{ choices: [choice] }`: one per `onRest` choice of that rest kind that the character has, with
`choose: 0`, `known` filled and the options eligible now. The rest request
(`POST /api/v1/characters/{id}/rest-requests`) accepts `replacements: [{ "key", "selected": ["<new>", ...],
"replaced": ["<old>", ...] }]` (optional; at most `count` replacements per choice); they are validated like level-up answers
when the request is created and applied when the DM approves it, before the rest itself. The request and the
character's `pendingRest` show them as `replacements: [{ key, name, selected: [{ index, name }], replaced:
[{ index, name }] }]`. Rests the DM runs directly (`/rest/short`, `/rest/long`, party rest) carry no
replacements.

**School filter.** `filter.schools` (`["abjuration", "evocation"]`, lowercase SRD school indices:
`abjuration`, `conjuration`, `divination`, `enchantment`, `evocation`, `illusion`,
`necromancy`, `transmutation`) limits spells to those schools; `filter.schoolsExceptAt`
(`[3, 8, 14, 20]`, class levels 1–20) are the levels at which a spell of
any school can be chosen, and it is only valid together with `schools`. The wizard shows the other spells as not
selectable with the reason ("Abjuration or evocation only, except at levels 3, 8, 14 and 20"). At an
exception level all the spells in the list are selectable: the wizard does not count how many of the
chosen ones are from another school. Errors: `...filter.schools[0]` (unknown school),
`...filter.schoolsExceptAt[0]` (outside 1–20), `...filter.schoolsExceptAt` (without `schools`).

### `subclasses[].spellcasting`

A subclass of a class that does **not** cast spells (fighter, rogue, barbarian, monk), or that only knows cantrips
(`spellcastingAbility` with no `spellSlots` at any level and `multiclassSpellcasting: "none"`, or a progression
without slots), can give it spellcasting. In a class that already knows cantrips, the class keeps its ability
and its cantrips (from level 1) and the subclass adds the slots and the spells known:

```json
"spellcasting": {
  "progression": "third",
  "ability": "int",
  "fromLevel": 3,
  "spellList": "wizard",
  "cantripsKnown": { "3": 2, "10": 3 },
  "spellsKnown": { "3": 3, "4": 4, "7": 5, "8": 6 }
}
```

| Field | Type | Rules |
| --- | --- | --- |
| `progression` | `string` | **Required**: `third` (third), `half` (half), `full` (full), `pact` (pact magic: slots of a single level that return on a short rest; without `slots`, the warlock table by class level) or `table` (own table in `slots`). `pact` and `table` do not add to the multiclass caster level. |
| `slots` | `{ "<level>": int[] }?` | **Required** with `table`, allowed with `pact`: slots of level 1 to 9 per class level (the highest key not above the level applies). |
| `ability` | `string` | **Required**: `str`, `dex`, `con`, `int`, `wis` or `cha`. Ability for the spell DC and attack. |
| `fromLevel` | `int?` | 1–20, default 1: class level from which it casts spells. |
| `spellList` | `string` | **Required**: catalog class whose spell list it uses (`wizard`). |
| `cantripsKnown` | `{level: int}?` | Cantrips known per class level (0–10); the highest entry not above the level applies. |
| `spellsKnown` | `{level: int}?` | Spells known per class level (0–30), likewise. |

With that subclass, the class becomes a caster for the character from `fromLevel`:

- **Slots**: in a single class, the progression's table (third: 2 level 1 slots at 3, 3 at 4,
  4 at 7; level 2, 2 at 7 and 3 at 10; level 3, 2 at 13 and 3 at 16; level 4, 1 at 19; half and
  full, the paladin and wizard tables). In multiclassing it adds `floor(level / 3)` (or `/ 2`, `/ 1`)
  to the shared caster level, like the other classes.
- **Sheet**: the spells block lists the class with its DC and attack computed with `ability` (and its
  breakdown) and the maximums known (`spellsKnownMax`, `cantripsKnownMax` in `sheet.spellcasting`).
- **Wizard**: the subclass's `SpellsKnown`/`CantripsKnown` choices without `choose` ask for the
  increase of the table; `spellList` is the default list of their filters and `maxSpellLevelBySlots` uses
  the progression's slots.

Errors: `...spellcasting` (the base class already casts spells with slots), `...spellcasting.progression`, `...spellcasting.slots`,
`...spellcasting.ability`, `...spellcasting.fromLevel`, `...spellcasting.spellList`,
`...spellcasting.spellsKnown.3` (a key that is not a level 1–20 or a value out of range) and
`...levelChoices[0].choose` when it is missing and the subclass does not have the corresponding table.

### `subclasses[].expandedSpellList`

A subclass can **expand its class's spell list** (warlock patrons): the listed spells
count as part of the class list **only for characters with that subclass**.

```json
"expandedSpellList": [
  { "index": "faerie-fire", "level": 1 },
  { "index": "sleep", "level": 1 }
]
```

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**: spell from the SRD, from another pack or from this same pack. No repeats within the list. |
| `level` | `int` | **Required**, 0–9: must match the spell's level (0 for cantrips). |

- **They are not granted**: unlike `levels[].grants.spells` (domain spells that are always
  prepared), the character can only choose them.
- **Level-up wizard**: they appear as candidates for `SpellsKnown`, `SpellbookSpells` and, if they are
  level 0, `CantripsKnown`, when the choice uses the class list (without `filter.spellList` or with
  the class's own, or the subclass's `spellcasting.spellList`). The other
  filters apply (levels with slots, schools). The subclass the character already has counts: if it is chosen
  at the same level, the expanded list applies from the next level-up.
- **Preparing spells**: classes that prepare from their list (cleric, druid, paladin) offer them
  as candidates; the wizard still prepares only from their book.
- **Compendium**: the spell carries `expandedBy` in the list and in the catalog detail
  (`[{ "subclassIndex", "subclassName", "classIndex", "source" }]`) and the app shows the label
  "Expanded list: <subclass name>".

Errors: `...expandedSpellList[0].index` (missing, invalid index, the spell does not exist in the
catalog or the pack, or is repeated), `...expandedSpellList[0].level` (missing, outside 0–9 or
different from the spell's level).

### `levels[].grants`

Each level of a subclass can carry `grants` (same format): they apply on reaching that class level with
the subclass chosen (domains with always-prepared spells, extra proficiencies,
options granted with `options`...), and also when a sheet edit sets the class or subclass. A spell in
`grants.spells` is always prepared, counts for neither the prepared maximum nor the spells known, and with
`minLevel` arrives at that class level: one level can carry a whole domain table. The class detail
(`GET /api/v1/systems/dnd5e/catalog/classes/{index}`) sends each subclass level's `grants`. The SRD Life
Domain grants `"armor": ["heavy-armor"]` at level 1 (Bonus Proficiency); no other SRD subclass grants armor,
weapon or tool proficiencies (the Lore college's three skills are a level choice).

### `levels[].features[].resource`

Each feature of a class or subclass level can carry a `resource` (the same `Resource` as in
options): the character receives it as an automatic resource on reaching that class level (with that
subclass, if it belongs to a subclass), with no choice in the wizard, and loses it if they change subclass or drop a
level. `classLevel` is the level in that class. The `resources` of a complete class work the same way
from level 1. The resource's origin is the feature with its level ("Tactical Edge (level 3)").

```json
{
  "level": 3,
  "features": [
    {
      "index": "sample-tactics-tactical-edge",
      "name": "Tactical Edge",
      "description": ["Sample text: you spend a tactics die to add it to the attack."],
      "resource": {
        "key": "sample-tactics-dice",
        "name": "Tactics Dice",
        "max": { "byLevel": { "3": 4, "7": 5, "15": 6 } },
        "recharge": "ShortRest",
        "dice": "1d8",
        "diceByLevel": { "10": "1d10", "18": "1d12" }
      }
    },
    {
      "index": "sample-tactics-shield",
      "name": "Sample Shield",
      "resource": { "key": "sample-tactics-shield", "name": "Shield", "max": "2*classLevel+mod:int" }
    }
  ]
}
```

### `levels[].features[].modifiers`

Each feature of a class or subclass level can carry `modifiers` (and [`triggers`](#triggers), from the same
level on): up to 10
`Modifier` with the same shape and validation as those of options (`kind`, `target`, `value` and
optional `condition`, see [`Option`](#option)). They apply to the sheet while the character has that
subclass and their level in the class reaches the feature's, and are lost on changing subclass or dropping a
level. In the breakdowns they appear with the feature's name and its level ("Light Feet (level 3)"), just like
those of chosen options.

```json
{
  "level": 3,
  "features": [
    {
      "index": "sample-realms-light-feet",
      "name": "Light Feet",
      "description": ["Sample text: you move before anyone else."],
      "modifiers": [
        { "kind": "InitiativeBonus", "value": 1 },
        { "kind": "SpeedBonus", "value": 10 },
        { "kind": "ArmorClassBonus", "value": 1, "condition": { "not": { "armor": "None" } } }
      ]
    }
  ]
}
```

It is meant for passive features that add numbers (AC, initiative, speed, saving throws,
skills, maximum HP). A bonus with a floor is a formula: the SRD Aura of Protection is
`{ "kind": "SaveBonus", "value": "max(1,mod:cha)" }` (Charisma modifier, minimum +1, on every saving throw). Its
class panel row shows the same value with the same formula (`"bonus": "max(1,mod:cha)"`). **Known limit:** whatever requires a player decision at the moment
(reactions, situational advantage, single-use effects) stays in the feature description.

Errors with a path: `...features[0].modifiers` (more than 10),
`...features[0].modifiers[0].kind`, `...modifiers[0].value`, `...modifiers[0].condition` and
`...modifiers[0]` (target not valid for the type).

### `levels[].features[].companion`

A class or subclass feature can grant **companions**: on reaching that class level (with that subclass), the
sheet asks to choose a creature from the catalog, and stores it with its name, its current HP and the choices
the feature asks for. Every stat is a [formula](#formulas) with `owner:` (the character, the values of the
class that grants the feature) and `self:` (the creature's stat block).

```json
{
  "index": "sample-companions-familiar",
  "name": "Sample Familiar",
  "description": ["Sample text: a familiar comes with you."],
  "companion": {
    "creatures": { "filter": { "types": ["beast"], "maxChallengeRating": 0.25, "sizes": ["Small", "Medium"] } },
    "abilityChoice": { "key": "focus", "from": ["int", "wis"] },
    "stats": {
      "hitPoints": "self:hp+2*owner:classLevel",
      "armorClass": "self:ac+owner:prof",
      "attackBonus": "owner:spellAttack",
      "damageBonus": "owner:mod:$focus",
      "saves": "owner:prof",
      "saveDc": "8+owner:prof+owner:mod:$focus",
      "speed": { "walk": "self:speed:walk+10" }
    }
  }
}
```

| Field | Type | Description |
| --- | --- | --- |
| `creatures` | `object` | **Required**: exactly one of `indexes` or `filter`. |
| `creatures.indexes` | `string[]` | Closed list of creatures of any type (from the base catalog, required packs or this pack; companion-only creatures only this way). Up to 50. |
| `creatures.filter.types` | `string[]?` | Creature types allowed (`beast`, `undead`, `humanoid`...; default `["beast"]`). |
| `creatures.filter.maxChallengeRating` | `number?` | Maximum CR, 0 to 30 (`0.25` for 1/4; default 30). |
| `creatures.filter.sizes` | `string[]?` | `Tiny`, `Small`, `Medium`, `Large`, `Huge`, `Gargantuan`. Empty or absent: any. |
| `abilityChoice` | `object?` | `key` (lowercase letters, digits, hyphens) and `from` (two or more abilities). The player picks one when choosing the companion; it is stored on the companion and every formula reads it as `mod:$<key>` (`owner:mod:$focus`, `self:mod:$focus`). |
| `stats.hitPoints` | `string?` | Formula of the maximum HP (default `self:hp`). The only stat that may roll dice: see below. Minimum 1. |
| `stats.armorClass` | `string?` | Replaces the creature's AC. |
| `stats.attackBonus` | `string?` | Replaces the attack bonus of every creature attack. |
| `stats.damageBonus` | `string?` | Added to every damage entry of every action. |
| `stats.saves` | `string?` | Added to every saving throw (non-proficient ones start from the creature's modifier). |
| `stats.saveDc` | `string?` | Replaces the DC of the creature's actions that call for a save. |
| `stats.speed.<mode>` | `string?` | Replaces (or adds) that speed: `walk`, `swim`, `fly`, `climb`, `burrow`. |
| `growth`, `group` | `object?` | Growth and group limits, see [companions: growth and groups](#companions-growth-and-group-limits). |
| `turn`, `command`, `sharedPerRound`, `withoutOrders`, `spellChannel` | `string?`, `object?`, `object[]?` | How the companions act, see [companions: turn, orders and spell channel](#companions-turn-orders-and-spell-channel). |

Every stat formula takes the names of the [formula table](#formulas) in the `owner:` and `self:` scopes, plus
`mod:$<abilityChoice.key>`; only `stats.hitPoints` may have dice. Each stat travels with its breakdown, one line
per top-level term ("Character proficiency", "Character spell attack", "Beast AC", a constant as "Feature
bonus", any other term as its text).

**Hit points with dice.** `"self:hp+(owner:classLevel-1)d(self:hitDie)+(owner:classLevel-1)*self:mod:con"`
gives one more hit die of the creature per owner level after the first. The owner's hit point mode decides
the dice part, as on level-up:

- `Fixed`: each die counts as fixed level-up hit points do: half the die plus one (d8: 5).
- `Roll`: the owner enters the rolled total of the dice part (`hitDiceRolled`) when choosing the companion
  and again whenever the dice count grows; until then the new dice count as their average and the companion
  shows `hitDice.pending`.

Errors with a path: `...companion.creatures`, `...creatures.indexes[0]`, `...creatures.filter.types[0]`,
`...creatures.filter.maxChallengeRating`, `...creatures.filter.sizes[0]`, `...abilityChoice.key`,
`...abilityChoice.from`, `...stats.<stat>` and `...stats.speed.<mode>` (an unknown name, a scope the field
does not take, or dice outside `hitPoints`).

In the API:

- The character detail carries `companionFeature` (the feature reached: `featureIndex`, `featureName`,
  `classIndex`, `classLevel`, `creatures` (`indexes`, `filter` with `maxChallengeRatingText`, `options[]`:
  index, name, type, size and CR of the listed creatures), `abilityChoice`, `stats` (formula texts by stat:
  `hitPoints`, `armorClass`, `attackBonus`, `damageBonus`, `saves`, `saveDc`, `speed.<mode>`),
  `abilityImprovements`, `archetypes[]` (`key`, `name`, `features[]`), `group` (`maxCount`, `maxCountText`,
  `challengeBudget`, `challengeBudgetText`), `features` (common texts reached), `turn`, `command`, `sharedPerRound`,
  `withoutOrders` and `spellChannel`), `companionPending`
  (feature reached and no companion), `companions[]` (oldest first) and `companion` (the first): `beastIndex`,
  `beastName`, `name`, `type`, `hitPointsCurrent`, `hitPointsMax`, `armorClass`, `speeds`, `abilities` (with
  the improvements), `savingThrows`, `skills`, `attacks[]` (`attackBonus`, `attackBreakdown`, `damage[]` with
  the bonus added, `damageBreakdown`, `save` with the DC), `ability`, `archetype`, `abilityBonuses`,
  `hitDiceRolled`, `hitDice` (`text`, `count`, `max`, `rolled`, `rolledCount`, `pending`), `improvements`
  (`earned`, `used`), `features` (common and archetype texts reached) and `breakdowns` (`armorClass`,
  `hitPointsMax`, `save.<ability>`, `skill.<skill>`, `speed.<mode>`, `saveDc`).
- `PUT /api/v1/systems/dnd5e/characters/{id}/companion` and `PUT …/companions/{companionId}`
  (`{ "beastIndex": "wolf", "name": "Ash", "ability": "wis", "archetype": "guardian", "hitDiceRolled": 9 }`):
  the owner or a DM. `ability` is required with `abilityChoice` (one of `from`), `archetype` with
  `growth.archetypes`; `hitDiceRolled` counts only in `Roll` mode and must be between the dice count and its
  maximum. The first companion, a rename and a new dice roll apply directly; if a player changes the creature,
  the ability or the archetype of an active character, a `Companion` request is created (202, with `before`;
  the payload carries the same fields) that the DM approves; the DM/Owner changes it directly. A creature
  outside the list or filter gives 400 on `beastIndex`; without the feature, 409.
- `POST …/companion/hp` and `POST …/companions/{companionId}/hp` (`{ "delta": -5 }` or `{ "current": 7 }`):
  self-tracking without approval, between 0 and the maximum. A long rest returns it to the maximum.
- `DELETE …/companion` (DM/Owner) and `DELETE …/companions/{companionId}` (the owner or a DM).
- Each change emits `character.updated` through the campaign hub.

The Combat tab (and the sheet) offers "Choose companion" with the creatures allowed, the ability and archetype
pickers and the hit dice roll in `Roll` mode, and shows the companion block with AC, HP (with damage and
healing controls), saving throws, skills and attacks with roll buttons; each value opens its breakdown.

## Extensions: resources, companions and items

All the examples are fictitious. The new fields are validated on import with the exact path of the error
(`...resource.rechargeRoll.dice`, `...companion.group.maxCount`, `...itemEffects.damageStep`...).

### Resource maximum with table and formula

`max` accepts a table by level **plus** a formula: `{ "byLevel": { "3": 2, "6": 3 }, "formula": "mod:con" }`
(with optional `min`, 0 by default). The breakdown shows the table entry and each term of the
formula separately.

A feature, option or feat can extend a resource's maximum with the `ResourceMaxBonus` modifier,
whose `target` is the resource `key` (from the SRD or from a pack): the bonus appears in the breakdown with the
feature's name and its level.

```json
{
  "index": "sample-verve-path",
  "levels": [{
    "level": 3,
    "features": [
      { "index": "sample-verve-verve", "name": "Verve",
        "resource": { "key": "sample-verve-verve", "name": "Verve", "max": { "byLevel": { "3": 2, "6": 3 }, "formula": "mod:con" } } },
      { "index": "sample-verve-reserve", "name": "Reserve",
        "modifiers": [{ "kind": "ResourceMaxBonus", "target": "sample-verve-verve", "value": 1 }] }
    ]
  }]
}
```

### Recharge values

`recharge`, `rechargeByLevel` values and `uses.recharge` are case-sensitive (PascalCase only):

| Value | Recovered by |
| --- | --- |
| `TurnStart` | the start of the character's turn in a fight (`POST …/encounter/turn` with `next` that makes it the active combatant), rolling initiative, the end of a fight, any rest. |
| `RoundStart` | the start of each new round of a fight (`next` past the last combatant, for every character in it), rolling initiative, the end of a fight, any rest. |
| `Initiative` | rolling initiative, the end of a fight, any rest. |
| `Scene` | the end of a fight (`POST …/encounter/end`, for the characters in it; clearing the fight recovers nothing), any rest. |
| `ShortRest` | a short or long rest. |
| `LongRest` | a long rest. |
| `Dawn`, `Day` | the DM's **New day** (`POST /api/v1/systems/dnd5e/campaigns/{campaignId}/party/new-day`, `{ "characterIds"? }`, event `party.newDay`). Rests do not recover them. |
| `Session` | the first start of a game session. |
| `Never` | nothing automatic (spend and restore by hand). |
| `Custom` | nothing automatic; `rechargeText` (required, ≤ 200) says when. |

Resources added by hand on the sheet accept every value except `Custom`.

### `uses` block

`{ "max": 1-20, "recharge"?: <recharge value, default LongRest>, "rechargeText"?: ≤ 200, "regain"? }`, accepted on
`grants.spells[]`, `grants.naturalWeapons[]`, `items[]` and the `itemEffects` of item upgrade options. `rechargeText`
follows the same rule as on resources: required with `Custom`, an error otherwise. On spells, natural weapons and
upgrade options it creates an automatic resource with that maximum and recharge; on items, the uses live on the
inventory entry.

`regain` is the partial recharge, as on resources: `All` (default), `Half` (half of the maximum rounded down, at
least 1) or a [resource formula](#resource-formulas) rolled at each recharge (`"1"`, `"1d6"`). On items it takes
numbers and dice only (`"1d4+mod:wis"` is an error there: an item has no character values when it recovers).
Every recharge path applies it: rests, end of a fight, initiative, turn and round, new day and session start.

#### Item uses

An inventory entry of an item with `uses` starts with `charges` = `chargesMax` = `max` when it reaches the inventory
(added, bought, taken from the stash with no charges yet, or approved by the DM). Such items never stack: each unit
is its own entry. The entry carries `uses: { current, max, recharge, rechargeText? }`; using it
(`POST /api/v1/characters/{id}/inventory/{itemId}/use`) or editing `charges` spends them, and the [recharge
values](#recharge-values) refill them exactly like a resource (rests, end of a fight, initiative, turn and round,
new day, session start).

### Timing and allows

Both are case-sensitive (PascalCase only), accepted on every resource (options, feats, features, traits, class
resources) and only change how the app shows the resource; the server computes nothing from them.

| `timing` | Meaning |
| --- | --- |
| `Any` | Default: used on the character's own turn. |
| `OutOfTurn` | Spent at the end of another creature's turn. |
| `Reaction` | Spent as a reaction. |

| `allows` | One use lets… |
| --- | --- |
| `OwnAction` | the character take an action of its own. |
| `AllyAction` | an ally who can hear or see the character take an action (the ally uses its own features, such as extra attacks). |

The combat view shows `OutOfTurn` and `Reaction` resources in a **Between turns** group, also during other creatures'
turns, with what `allows` gives on each row. The character's resource (and the catalog class resource) carries
`timing` and `allows`.

```json
{ "key": "sample-verve-relay", "name": "Relay", "max": 1, "recharge": "RoundStart", "timing": "OutOfTurn", "allows": ["OwnAction", "AllyAction"] }
```

### Recharge on initiative and by die

- `"recharge": "Initiative"`: the resource is fully recovered on rolling initiative (and on any rest).
  `POST /api/v1/systems/dnd5e/characters/{id}/resources/initiative` recovers all the character's `Initiative`
  (and `RoundStart` / `TurnStart`) resources, without approval; the app offers it as **Recover on rolling initiative**.
- `"rechargeRoll": { "dice": "d6", "min": 5 }` (`dice`: `d4`, `d6`, `d8`, `d10`, `d12`, `d20` or `d100`; `min` between 1 and the die's faces):
  the player rolls the physical die and enters the result with
  `POST /api/v1/systems/dnd5e/characters/{id}/resources/{resourceId}/recharge-roll` (`{ "value": 5 }`). The response
  is `{ character, recharged }`: with `min` or more the resource is fully recovered. A value outside the die or a
  resource without `rechargeRoll` gives 400. The app shows **Roll recharge** next to the resource (`rechargeRoll` in the
  character's resource).

```json
{ "key": "sample-verve-breather", "name": "Breather", "max": 1, "recharge": "Never", "rechargeRoll": { "dice": "d6", "min": 5 } }
```

### Resources in race traits

Race traits (in `races[].traits` or in the [shared traits](#shared-traits)) accept
`resource`, with the same shape as that of an option; `classLevel` is the character's total level. The
resource's origin is "Trait (race)". They also accept [`triggers`](#triggers), listed with the trait's name as
`source`.

```json
{ "index": "sample-verve-tenacity", "name": "Tenacity", "description": ["Fictitious trait."],
  "resource": { "key": "sample-verve-tenacity", "name": "Tenacity", "max": "prof" } }
```

### Granted spells with their ability

`grants.spellcastingAbility` and `grants.spells[].uses` are also valid in options, feats and
subclass `levels[].grants`. Granted spells and cantrips form a spellcasting group of their own in
the sheet (`spellcasting[]` with `name` = the name of the option, feat or subclass and `classIndex` = its index),
with its DC and attack computed with that ability. Each spell with `uses` creates an
automatic resource `<option index>.<spell>`.

```json
{ "index": "sample-verve-spark", "name": "Arcane Spark",
  "grants": { "cantrips": ["light"], "spells": [{ "index": "magic-missile", "uses": { "max": 1, "recharge": "LongRest" } }], "spellcastingAbility": "int" } }
```

`grants.spells[].atWill` (`true`; in options, feats, races, subraces and subclass levels) makes a granted spell
castable at will: casting it at its own level spends no slot, use or HP, even with none left (cast endpoint `cost`
`atWill`), and the character's spell carries `atWill: true`. A spell with `atWill` cannot have `uses`
(`...spells[0].atWill`: "An at-will spell is cast without spending anything: use "atWill" or "uses", not both.").
The SRD invocations that cast a spell at will (Armor of Shadows, Beast Speech, Mask of Many Faces, Eldritch
Sight...) carry it.

```json
{ "index": "sample-beast-tongue", "name": "Beast Tongue", "grants": { "spells": [{ "index": "speak-with-animals", "atWill": true }] } }
```

### Spell tags

Vocabulary in `reference.spellTags` (`{ index, name, description?, spells? }`). A spell carries them in
`spells[].tags`; the entry's `spells` tags spells of the SRD or of other packs without redefining them (the
tag belongs to the pack that declares it and is deleted with it). They are used in:

- `filter.tags` of a spell choice (`levelChoices`): only spells with any of those tags;
- subclass `expandedSpellList`: entries `{ "tags": ["..."] }` that add all the tagged spells;
- the compendium: `GET /api/v1/systems/dnd5e/catalog/spells?tag=<index>`; the summary and the detail of a
  spell carry `tags`.

```json
"reference": { "spellTags": [{ "index": "sample-verve-radiance", "name": "Radiance", "spells": ["light", "magic-missile"] }] },
"spells": [{ "index": "sample-verve-flash", "name": "Flash", "level": 1, "tags": ["sample-verve-radiance"], "...": "..." }]
```

### Repeatable feats

`feats[].repeatable: true`: the ability score improvement offers it again even if the character already has it, and each
choice counts separately (two times `InitiativeBonus: 1` add up to +2, with two lines in the breakdown).

### Overridden spellcasting ability

The DM can change the spellcasting ability of a sheet group with the override
`spellcastingAbility.<key>` (the group's class, option or subclass) and a value from 1 to 6
(`str`, `dex`, `con`, `int`, `wis`, `cha`). The DC, attack and prepared spells are recomputed with
it and the group carries `abilityOverridden: true`, which the app flags.

```json
{ "overrides": [{ "field": "spellcastingAbility.wizard", "value": 5, "note": "Table rule" }] }
```

### Companions: growth and group limits

`levels[].features[].companion` also accepts (all optional):

| Field | Type | Description |
| --- | --- | --- |
| `growth.abilityImprovements` | `"withOwner"?` | Each ability score improvement choice the owner takes after choosing the companion (taken as an improvement or a feat) gives the companion one improvement: +2 to one ability or +1 to two, chosen by the owner on the companion card. |
| `growth.archetypes` | `object[]?` | Up to 10 `{ "key", "name", "featuresByLevel", "localized"? }` (`localized`: `name` and `featuresByLevel` by level key; the API adds `originalName`). The player picks one when choosing the companion; its texts show from those owner class levels on. Keys are unique. |
| `growth.featuresByLevel` | `object?` | Texts every companion gains per owner class level (`{ "6": "Text..." }`). `growth.localized` translates them by level key (only keys of the original). |
| `group.maxCount` | `string?` | How many companions at a time: a [formula](#formulas) with `owner:` names only, no dice (1–20; default 1). |
| `group.challengeBudget.byLevel` | `object` | Total CR of all companions (`{ "2": 0.5, "6": 1 }`; the highest key not above the value applies, below the first key the budget is 0). |
| `group.challengeBudget.scale` | `string?` | The owner value that picks the entry: `classLevel` (default), `level` or `prof` (keys 1–20, or 0–999 for `prof`). |

`maxCount` and `challengeBudget` apply alone or together.

```json
"companion": {
  "creatures": { "indexes": ["sample-verve-puppet", "sample-verve-dusk"] },
  "abilityChoice": { "key": "focus", "from": ["int", "wis"] },
  "stats": { "attackBonus": "owner:prof+owner:mod:$focus", "damageBonus": "owner:mod:$focus" },
  "growth": {
    "abilityImprovements": "withOwner",
    "archetypes": [{ "key": "squire", "name": "Squire", "featuresByLevel": { "2": "Sample text.", "6": "Sample text." } }],
    "featuresByLevel": { "3": "Sample text." }
  },
  "group": { "maxCount": "owner:prof", "challengeBudget": { "byLevel": { "2": 0.5, "6": 1 } } }
}
```

Errors with a path: `...growth.abilityImprovements`, `...growth.archetypes[0].key`, `...growth.archetypes[0].name`,
`...growth.featuresByLevel.21`, `...group.maxCount`, `...group.challengeBudget.byLevel`,
`...group.challengeBudget.byLevel.0` and `...group.challengeBudget.scale`.

In the API:

- `POST …/characters/{id}/companions` (`{ beastIndex, name, ability?, archetype?, hitDiceRolled? }`): adds one
  without approval; 409 if it already has `group.maxCount` and 400 on `beastIndex` if the total CR would exceed
  the budget or the creature is not allowed.
- `PUT …/companions/{companionId}/improvements` (`{ "bonuses": { "str": 2, "con": 1, "dex": 1 } }`): the whole set
  of the companion's ability bonuses, positive whole numbers with an even total of at most 2 × the improvements
  earned (`improvements.earned`). The owner adds points without approval; taking points back is for a DM (403
  for a player). 409 without `abilityImprovements`.

### Companions: turn, orders and spell channel

`levels[].features[].companion` also accepts (all optional). Turn, command cost, behaviour without orders and spell
channel are declared data: the app shows them as labels and text; nothing changes the encounter order or the attacks.

| Field | Type | Description |
| --- | --- | --- |
| `turn` | `string?` | `ownerTurn` (acts on the owner's turn) or `beforeOrAfterOwner` (just before or just after the owner, as the owner chooses). |
| `command.cost` | `string` | **Required** with `command`: what commanding them costs the owner: `none`, `bonusAction` or `ownerActionForReactionAttack` (an action or bonus action of the owner lets the companion attack with its reaction). |
| `command.oncePerTurn` | `bool?` | The command works once per turn (default `false`). |
| `sharedPerRound` | `object[]?` | Up to 5 `{ "key", "label", "count"? }` shared by every companion of the group (one reaction and one bonus action per round...). `key`: lowercase letters, digits and hyphens, unique; `label` ≤ 100; `count` 1–20 (default 1); `localized` translates `label`. |
| `withoutOrders.when` | `string[]` | **Required** with `withoutOrders`, 1 or 2 of `ownerIncapacitated` and `ownerAbsent`. |
| `withoutOrders.text` | `string` | **Required**, ≤ 2000: what they do without orders. `withoutOrders.localized` and `spellChannel.localized` translate `text`. |
| `spellChannel.excludeTouch` | `bool?` | The owner's spells can be cast through a companion; `true` leaves out spells whose range starts with "Touch". |
| `spellChannel.text` | `string?` | ≤ 2000, shown with the channel. |

Each `sharedPerRound` entry is a real resource of the owner while the feature is reached (even before any companion is
chosen): an automatic resource with key `companion.<feature index>.<key>`, name `label`, maximum `count` and
recharge `RoundStart` (see [recharge values](#recharge-values)). It is spent and restored through the usual resource
routes and recovered by a new round of a fight the owner is in, by rolling initiative, by the end of a fight and by
any rest. `withoutOrders` applies (`active`) for `ownerIncapacitated` while the owner is at 0 HP or has the condition
`incapacitated`, `paralyzed`, `petrified`, `stunned` or `unconscious`. `ownerAbsent` has no state on the server: it
is shown as text and never makes `active` true.

```json
"companion": {
  "creatures": { "filter": { "types": ["undead"], "maxChallengeRating": 0.25 } },
  "group": { "maxCount": "owner:prof" },
  "turn": "beforeOrAfterOwner",
  "command": { "cost": "none" },
  "sharedPerRound": [
    { "key": "reaction", "label": "Retinue reaction", "count": 1 },
    { "key": "bonus", "label": "Retinue bonus action" }
  ],
  "withoutOrders": { "when": ["ownerIncapacitated"], "text": "Sample text: they guard your body without attacking." }
}
```

```json
"companion": {
  "creatures": { "filter": { "maxChallengeRating": 0, "sizes": ["Tiny"] } },
  "stats": { "attackBonus": "owner:spellAttack" },
  "turn": "beforeOrAfterOwner",
  "command": { "cost": "ownerActionForReactionAttack", "oncePerTurn": true },
  "spellChannel": { "excludeTouch": true, "text": "Sample text: you cast through the familiar." }
}
```

Errors with a path: `...companion.turn`, `...command.cost`, `...sharedPerRound` (more than 5),
`...sharedPerRound[0].key` (pattern or repeated), `...sharedPerRound[0].label`, `...sharedPerRound[0].count`,
`...withoutOrders.when`, `...withoutOrders.when[0]`, `...withoutOrders.text` and `...spellChannel.text`.

In the API, `companionFeature` carries `turn`, `command` (`cost`, `oncePerTurn`), `sharedPerRound[]` (`key`, `label`,
`count`, `used` and `resourceId`: the owner's resource to spend), `withoutOrders` (`when`, `text`, `active`) and
`spellChannel` (`excludeTouch`, `text`). The companion block shows the turn and command labels, the counters with a
spend button and the text without orders while it applies; the owner's spell rows get a "Through <companion>"
toggle per companion while the feature has `spellChannel`.

### Vehicles and forms (`entity`)

`levels[].features[]` (class or subclass) and `Option` accept `entity`: a **vehicle** the character builds once and
anyone in the campaign can sit in, or a **form** the character takes and leaves. Formulas use the shared grammar
(see "Formulas"): stat block formulas take `owner:` (the character who holds the feature) and `self:` (the
entity's own block); `control.attacks` also takes `pilot:` (`prof`, `mod:<ability>`, `attacksPerAction`: the
character in the pilot seat, or the owner while nobody pilots); `repairs.shortRest.perDie` also takes `die`.

```json
"entity": {
  "key": "sample-clockwork-walker", "kind": "vehicle", "name": "Clockwork Walker", "types": ["construct"],
  "statBlock": {
    "size": "Large", "armorClass": "12+owner:mod:int", "hitPoints": "8*owner:classLevel",
    "speed": { "walk": 30 }, "abilities": { "str": 16, "dex": 12, "con": 16 },
    "damageImmunities": ["poison"], "conditionImmunities": ["poisoned"], "senses": { "darkvision": 60 },
    "attacks": [ { "name": "Sample Pincer", "range": "5 ft", "damage": [ { "dice": "1d10", "type": "bludgeoning" } ] } ]
  },
  "seats": [
    { "key": "cockpit", "role": "pilot", "sizes": ["Small", "Medium"], "enter": { "cost": "halfMovement" }, "exit": { "cost": "halfMovement" },
      "cover": "total", "whileInside": { "merge": { "abilities": { "str": "entity" } }, "suspend": { "armor": true } } },
    { "key": "seat", "role": "passenger", "fromLevel": 9, "enter": { "cost": "action" }, "cover": "total" }
  ],
  "sharedDamage": [ { "role": "pilot", "fraction": "1/2" } ],
  "control": { "turn": "pilot", "moveWithoutAction": true, "reaction": "pilot", "attacks": "pilot:attacksPerAction",
               "convertedActions": ["attack", "dash", "useObject"], "attackAbility": { "from": "pilot", "choose": ["str", "int"] } },
  "withoutPilot": { "orders": ["wait", "follow"], "followMaxDistance": 30 },
  "onZero": "inactive",
  "repairs": { "quick": { "time": "1 minute", "speedFraction": "1/2" }, "shortRest": { "hitDice": "owner", "perDie": "die" }, "longRest": "full" },
  "replacement": { "cost": { "amount": 250, "currency": "gp" } },
  "slots": [
    { "key": "arm", "name": "Arm", "count": 2, "allowed": { "kinds": ["weapon"], "categories": ["martial"] }, "wieldAs": "twoHanded", "proficient": true,
      "reload": [ { "actionKind": "action" }, { "actionKind": "action", "count": 2, "whenProperty": "heavy" } ] }
  ],
  "slotLimits": [ { "range": "ranged", "max": 1 } ],
  "changeWindow": "longRest"
}
```

| Field | Type | Description |
| --- | --- | --- |
| `key` | `string` | Pack-prefixed key, unique in the pack. |
| `kind` | `vehicle` \| `form` | A vehicle persists between uses; a form exists only while the character is in it. |
| `name` | `string?` | Default: the feature or option name. |
| `localized` | `object?` | Translations of `name`. Attacks, slots and toggles translate their `name`; `control`, `withoutPilot`, `replacement` and an upgrade's `installedEnhancement` translate their `text`, each with its own `localized` ([see below](#translations-localized)). |
| `types` | `string[]?` | Creature types (`aberration` … `undead`). `construct` and `undead` refuse normal healing. |
| `statBlock` | `object` | Required for vehicles (with `hitPoints`); a form needs it or `forms.creatureIndexes`. `size`, `armorClass`, `hitPoints` (formulas), `speed` and `senses` (feet), `abilities` (1–30), `damageResistances`, `damageImmunities`, `conditionImmunities`, `attacks[]` (`name`, `range?`, `damage[] { dice, type? }`). |
| `seats` | `object[]` | Vehicles only, at least one. `key`, `role` (`pilot`, at most one seat with `count` 1, \| `passenger`), `count` (1–8), `sizes`, `fromLevel` (owner class level), `enter`/`exit.cost` (`none`, `halfMovement`, `movement`, `action`, `bonus`, `reaction`: a label, nothing is spent), `cover` (`none` \| `total`: not a valid target from outside), `whileInside`. |
| `forms.creatureIndexes` | `string[]` | Forms only: the creatures it may take (fixed HP from the creature). With several, taking the form names one (`formIndex`); with one, it is the default. |
| `whileInside` | `object` | Per seat for vehicles, at the top for forms. `merge` (below), `suspend { features[], modifierKinds[], armor }` (the occupant's modifiers of those features or kinds, and worn armor and shield, stop applying), `modifiers[]` (option modifiers, conditions included, applied to the occupant while inside). |
| `sharedDamage` | `object[]` | Vehicles: `{ role, fraction: "n/d" }`; each occupant of the role takes that part of the incoming damage. |
| `control` | `object` | Vehicles: `turn`/`reaction` (`pilot`), `moveWithoutAction`, `convertedActions` (`attack`, `dash`, `disengage`, `dodge`, `hide`, `help`, `search`, `useObject`, `ready`), `attacks` (attacks per Attack action), `attackAbility { from: "pilot", choose[] }`, `text`. Shown as labels; the server tracks no action economy. |
| `withoutPilot` | `object` | Vehicles: `orders` (`wait`, `follow`), `followMaxDistance` (feet), `text`. |
| `onZero` | `string?` | `inactive` for vehicles, `revert` for forms (the only values). |
| `repairs`, `replacement` | `object?` | Vehicles: quick repair, short-rest repair with the owner's hit dice (`hitDice: "owner"`), `longRest` (`full` \| `none`); replacement `cost { amount, currency }` (currency `cp`, `sp`, `ep`, `gp` or `pp`) and `text`. |
| `slots` | `object[]?` | Vehicles: equipment slots for the owner's inventory items. `key`, `name?` (the label shown; default the key), `count` (1–8), `allowed { kinds[] (`weapon`), categories[] (`martial`, `simple`), range? (`melee` \| `ranged`) }`, `wieldAs` (`twoHanded`: versatile damage and the two-handed property), `proficient` (the pilot's proficiency bonus applies), `reload[] { actionKind (a seat cost but `none`), count (1–10), whenProperty? }` (labels on ranged lines, naming the property by its `weaponProperties` reference name in the request language; an entry whose property the item has replaces the plain ones). |
| `slotLimits` | `object[]?` | Vehicles: `{ range, max }`, items of that range installed at most. |
| `changeWindow` | `string?` | Vehicles: when installed items change: `longRest` (default), `shortOrLongRest` or `any`. |

`merge` sets, per field, what the occupant's sheet shows while inside: `armorClass`, `speed` (`entity` \| `owner` \|
`best`), `hitPoints` (`entity` \| `owner`: which pool a set or heal on the occupant changes), `size` (`entity` \|
`owner`), `abilities` (per ability: `entity` \| `owner` \| `best`), `savingThrows`, `skills` (`entity` \| `owner` \|
`best`), `resistances` (`entity` \| `owner` \| `both`), `attacks` (`entity` \| `owner` \| `both`), `spellcasting` (`keep`
\| `suspend`). `entity` replaces the owner's value and its bonuses; every changed point shows a breakdown line
"<entity> (inside)". Defaults: pilot seat and form take AC, HP pool, speed, size and attacks from the entity (a form
also Str/Dex/Con, the best saves and skills, and suspends spellcasting); a passenger keeps its own sheet.

**Installed items.** The owner (or a DM) installs an item of the owner's inventory in a slot; it stays in the
inventory, unequipped, and cannot be equipped, sold, stashed or removed until it is uninstalled. Changes happen while
the window is open: when the vehicle is built and after an approved rest of the window's kind (the DM's direct and
party rests too); the first damage to the vehicle, joining an encounter or `slots/close` close it. A DM may change
installed items at any time. Each installed weapon adds an attack line for the pilot (its active mode, the chosen
attack ability, proficiency if `proficient`, installed enhancement bonuses). Replacing a lost vehicle frees them.

**Upgrades by level.** An option with `entityUpgrade` changes a vehicle or form of the same pack once the character
picks it in a `levelChoices` set of the class or subclass that grants the entity; upgrades apply in the order of the
level they were picked at:

```json
{ "index": "sample-clockwork-folding-legs", "name": "Folding Legs",
  "entityUpgrade": { "entity": "sample-clockwork-walker",
    "statBlock": { "speed": { "climb": 20 } },
    "modifiers": [ { "kind": "ArmorClassBonus", "value": 1 } ],
    "toggles": [ { "key": "folded", "name": "Folded", "size": "Medium", "blocksEntering": true } ],
    "resource": { "key": "sample-clockwork-boost", "name": "Boost", "max": 1, "recharge": "ShortRest" } } }
```

| Field | Type | Description |
| --- | --- | --- |
| `entity` | `string` | **Required**. Key of a vehicle or form of this pack granted by the class or subclass that chooses the option. |
| `statBlock` | `object?` | `size`, `speed`, `abilities`, `senses` (replace per key), `attacks` (added), `damageResistances` (added). |
| `modifiers` | `object[]?` | Option modifiers. Plain `ArmorClassBonus` and `SpeedBonus` change the entity (breakdown line "<option> (level N)"); the rest apply to the pilot while inside. |
| `seats`, `slots` | `object[]?` | Added passenger seats and slots, with new keys. |
| `toggles` | `object[]?` | `{ key, name, size?, speed?, blocksEntering? }`: the owner switches them; while on, `size` and `speed` replace the entity's and `blocksEntering` refuses new occupants (it cannot be switched on with someone inside). |
| `installedEnhancement` | `object?` | `{ modifiers[] (`AttackBonus`, `DamageBonus`), properties[], text? }` applied to one installed item the owner picks while the window is open. The vehicle needs slots. |
| `resource` | `object?` | Uses of the upgrade, the same shape as an option `resource` (not both). |

Errors carry the exact path, for example `levels[0].features[1].entity.seats[0].role`,
`….entity.sharedDamage[0].fraction`, `….entity.control.convertedActions[2]` or `….entity.statBlock.armorClass`
(`pilot:` is not allowed there); slots and upgrades report `….entity.slots[0].allowed.categories[0]`,
`….entity.slotLimits[0].range`, `….entity.changeWindow`, `optionSets[0].options[0].entityUpgrade.entity` (unknown or
not granted by the class or subclass that chooses the set), `….entityUpgrade.toggles[0].key` and
`….entityUpgrade.installedEnhancement` (the vehicle has no slots).

### Specific item upgrades

A class or subclass feature with `itemEnhancement` lets the character upgrade **a specific entry**
of their inventory (a weapon, armor or shield) with the options of some sets:

```json
{ "index": "sample-verve-expert-hand", "name": "Expert Hand",
  "itemEnhancement": { "optionSets": ["sample-verve-upgrades"], "maxPerItemByLevel": { "3": 1, "5": 2 } } }
```

| Field | Type | Description |
| --- | --- | --- |
| `optionSets` | `string[]` | **Required**. Sets (from the pack or the catalog) whose options the feature applies. Up to 10. |
| `maxPerItemByLevel` | `object` | **Required**. Options per item according to the class level (1–20). |
| `scale` | `string?` | The [scaling variable](#scaling-tables) of `maxPerItemByLevel` (default `classLevel`). |

The options of those sets describe their effect in `itemEffects` (and, if they wish, `modifiers` of item
types, which count while the item is active; `prerequisites.minLevel` is the level of the feature's class
and `prerequisites.options`, upgrades that the same item must have):

| Field | Type | Description |
| --- | --- | --- |
| `appliesTo` | `string[]?` | `weapon`, `armor` and/or `shield`; empty: any of the three. |
| `attackBonus`, `damageBonus` | `int?` | −10 to 10: to that weapon's attack and damage. |
| `armorClassBonus` | `int?` | −10 to 10: to AC while the armor or shield is equipped. |
| `addProperties` | `string[]?` | Properties the item gains (weapon ones or from `reference.armorProperties`). |
| `damageStep` | `int?` | −4 to 4: steps of the damage die on the scale 1 → 1d4 → 1d6 → 1d8 → 1d10 → 1d12 → 2d8 → 2d10 → 2d12 (2d6 counts as 1d12). |
| `damageType` | `string?` | Damage type the weapon starts dealing (from the SRD or `reference.damageTypes`). |
| `uses` | `object?` | A [`uses` block](#uses-block): each item with this option applied gives the character an automatic resource named after the option (key `itemEnhancement.<item id>.<option index>`, source `itemEnhancement`, origin the option), which recovers like any other resource and disappears when the option is removed. |

```json
{ "setId": "sample-verve-upgrades", "name": "Upgrades", "options": [
  { "index": "sample-verve-sharpened", "name": "Sharpened",
    "itemEffects": { "appliesTo": ["weapon"], "attackBonus": 1, "damageStep": 1, "addProperties": ["finesse"] } },
  { "index": "sample-verve-reinforced", "name": "Reinforced",
    "modifiers": [{ "kind": "SaveBonus", "target": "con", "value": 1 }],
    "itemEffects": { "appliesTo": ["armor", "shield"], "armorClassBonus": 1, "addProperties": ["sample-verve-lightened"] } },
  { "index": "sample-verve-coupling", "name": "Coupling",
    "itemEffects": { "appliesTo": ["weapon"], "attackBonus": 1, "uses": { "max": 1, "recharge": "ShortRest" } } }
] }
```

`PUT /api/v1/systems/dnd5e/characters/{id}/items/{itemId}/enhancements` (`{ "options": ["sample-verve-sharpened"] }`, empty
list to remove them):

- the owner of a character with the feature applies them **directly** (it is an operation of their feature), within
  the options per item of their level and the prerequisites;
- without the feature, on an active character, an `ItemEnhancement` request (202) is created that the DM approves;
- the DM (and the owner of a draft) applies them directly, without the feature's limits.

The sheet applies the upgrades: the weapon's attack carries each bonus with its origin ("Sharpened (Longsword)"), the changed die
and damage type and the added properties; AC and saving throws, the bonuses of the armor or
shield. The detail carries `itemEnhancements[]` (`itemId`, `itemName`, `options`, `damageDice`, `damageType`,
`properties` and `breakdowns` with `attack`, `damage` and `armorClass`) and `itemEnhancementFeature` (the feature
reached, `maxPerItem` and the options with `available`).

### Grafts

An item with `graft` occupies a body slot: only one graft per slot can be **equipped** (equipping
another in the same slot gives an error naming the one already occupying it). Slots are free text in
lowercase (≤ 40). To be equippable, the item must be equippable (`category: "MagicItem"`, or with
`effects` or `modifiers`). The character detail carries `grafts[]` (`itemId`, `name`, `slot`, `equipped`) and the
app shows them in the "Grafts" section.

```json
{ "index": "sample-verve-iron-arm", "name": "Iron Arm", "category": "MagicItem",
  "effects": ["Sample text."], "graft": { "slot": "arms" } }
```

### Additional notes

- `grants.removeSkills` (fixed list) and `grants.conditionImmunities` with conditions from required packs
  (see [Sheet grants](#sheet-grants)).
- A level-up feat with a `removeSavingThrows` to choose asks for the saving throw in the wizard: the plan's
  option carries `removeSavingThrows` and the answer, `{ "feat": "...", "removedSavingThrows": ["str"] }`.

## Sounds

A pack can bring short sounds for the app: `sounds` holds the files and `eventSounds` and the
`sound` field of elements point at them. Today this is **data only**: the server validates, stores
and serves the sounds; playing them is a later app feature.

```json
"sounds": [
  { "index": "sample-echoes-bell", "name": "Echo Bell", "format": "opus", "durationMs": 640,
    "data": "T2dnUwACAAAAAAAAAAD...", "attribution": "Echo Bell by a fictitious sound designer, CC0." }
],
"eventSounds": { "level-up": "sample-echoes-bell", "dice": "sample-echoes-bell" },
"feats": [ { "index": "sample-echoes-alert", "name": "Alert Ear", "sound": "sample-echoes-bell" } ]
```

### `Sound`

| Field | Type | Rules |
| --- | --- | --- |
| `index` | `string` | **Required**, with prefix, unique like any index. |
| `name` | `string` | **Required**, ≤ 200. Translatable in `localized` (`name`). |
| `localized` | `object?` | Translations of `name` ([see below](#translations-localized)). |
| `data` | `string` | **Required**. The file in base64 (no line breaks, no `data:` prefix). It must be **Ogg Opus**: `OggS` at the start and an `OpusHead` packet in the first page. |
| `format` | `string` | **Required**: `opus`, the only format accepted. |
| `durationMs` | `int` | **Required**, 1–5000. The server reads the real duration (granule position of the last page minus the pre-skip, at 48 kHz) and rejects a value more than 50 ms off. |
| `attribution` | `string?` | ≤ 10,000, plain text. Author and licence of the sound; **required** unless the pack has a root `attribution`. |
| `provenance` | `Provenance?` | [Provenance](#provenance), like any element. |

Limits: each sound ≤ 5 s and ≤ 128 KB once decoded; at most 50 sounds and 2 MB of sounds (decoded)
per pack. Errors point at the field (`sounds[2].data: The sound lasts 6000 ms and the maximum is 5000 ms: trim it.`).

To make one, export a mono clip and encode it with Opus, then put its base64 in `data`:

```sh
ffmpeg -i in.wav -c:a libopus -b:a 48k -ac 1 -ar 48000 -map_metadata -1 out.opus
base64 -w0 out.opus
```

### References

- `sound` on class and subclass features (`levels[].features[]`, `features[]`), feats, options,
  items and spells: the sound of that element when it is used.
- `eventSounds`: one sound per app event. The keys are the ids of the app's built-in cues:
  `level-up`, `rest`, `message`, `request`, `approved`, `rejected`, `turn`, `shop`, `activation`,
  `dice`, `spend`, `recover`, `damage`, `heal`, `down` and `concentration`; any other key is an
  error.

A reference must name a sound of the pack itself or of a pack in `requires` (the SRD has no sounds);
otherwise the import fails (`eventSounds.rest: The sound 'sample-echoes-gong' does not exist in this pack or in the packs it requires: …`).
The app is meant to choose the element's sound first, then the sound the campaign's active packs give
the event, then its built-in default.

### API

- `GET /api/v1/systems/dnd5e/catalog/sounds`: `[{ index, name, format, durationMs, sha256, url, source,
  attribution, provenance, language, original }]`, ordered by name.
- `GET /api/v1/systems/dnd5e/catalog/sounds/{index}`: the bytes as `audio/ogg` with a strong `ETag`
  (the quoted sha256); `If-None-Match` with that tag answers `304`.
- `GET /api/v1/systems/dnd5e/catalog/event-sounds`: `[{ event, sound, source }]`.
- The catalog DTOs of features, options and feats, and spells carry `sound` (index or `null`).

Like every catalog route, `?campaignId=<id>` limits the two lists to the packs active in that campaign; the
bytes, like every lookup by index, answer for any imported pack so an element a character already has keeps its sound.
Reimporting a pack replaces its sounds and event sounds; deleting it removes them.

## Conditions

A `Condition` is a JSON object with **exactly one key**: a combinator or an atom. It is accepted as the
`condition` of option, feat and class or subclass feature modifiers, of panel `state` modifiers and of
`grants.naturalWeapons[]`, and as the `when` of [triggers](#triggers). The schema has it as
`$defs/Condition`, and `GET /api/v1/systems` lists the atoms of each system in `conditions[]`
(`key`, `label`, `context` and, for closed values, `values[{ key, label }]`), in the request language.

**Combinators**: `all` and `any` (a list of 2–8 conditions) and `not` (one condition). At most 4 levels of
nesting and 12 atoms in total.

**Attack atoms** (`context: "Attack"`, checked on each attack line: weapon, natural weapon and unarmed strike):

| Atom | Value | Holds when… |
| --- | --- | --- |
| `attackRange` | `Melee` \| `Ranged` | the line is melee (natural weapons and unarmed strikes too) or ranged (ammunition or "Ranged" subcategory). |
| `attackWith` | `Weapon` \| `Spell` \| `Unarmed` \| `Natural` | the line is made with that. |
| `weaponProperty` | property index (`"firearm"`, `"finesse"`) | the weapon has that property. |
| `weaponCategory` | `Simple` \| `Martial` \| `Exotic` | first word of the weapon's subcategory. |
| `grip` | `OneHanded` \| `TwoHanded` | the weapon has (`TwoHanded`) or lacks the `two-handed` property; the two-handed damage of a versatile weapon counts as `TwoHanded`. |
| `otherWeapon` | `bool` | another weapon is equipped. |
| `attackAbility` | `str`…`cha` | the line uses that ability. |
| `offHand` | `true` | the line is the off-hand attack (no off-hand attack line is built, so it never holds). |
| `itemMode` | mode key | the line is made with an item whose active [mode](#item-modes-modes) has that key. |

**Spell atom** (`context: "Spell"`): `cantrip: true`, only in `SpellSaveDcBonus` and `SpellAttackBonus`. The
sheet then gives `cantripSaveDc` / `cantripAttackBonus` with the breakdowns `spellSaveDc.<class>.cantrip` and
`spellAttackBonus.<class>.cantrip`.

**Sheet atoms** (`context: "Sheet"`, checked on the sheet and on every attack line):

| Atom | Value | Holds when… |
| --- | --- | --- |
| `armor` | `None` \| `Light` \| `Medium` \| `Heavy` \| armor item index, or a list of 1–5 of them | the worn armor is any of them (`None`: no armor; a shield is not armor). |
| `shield` | `bool` | a shield is (or is not) equipped. |
| `state` | state key | the character has that panel state on (`state` effect of a class or subclass panel). |
| `hasCondition` | condition index | the character has that condition (SRD, the pack or its required packs). |
| `resource` | `{ "key", "min"?, "max"? }` (0–999, at least one bound) | the uses left of that resource are within the bounds. |
| `counter` | `{ "key", "min"?, "max"? }` (0–999, at least one bound) | the value of that [counter](#counters) is within the bounds (a counter without a value is 0). |
| `entity` | entity key \| `Any` | the character occupies a seat of that vehicle or form (`Any`: of any). |
| `entityKind` | `Vehicle` \| `Form` | the character is inside an entity of that kind. |
| `seatRole` | `Pilot` \| `Passenger` | the character holds a seat with that role (a form's own seat is `Pilot`). |

**Event atoms** (only in a [trigger](#triggers)'s `when`; the server never evaluates them):

| Atom | Context | Value | Meaning |
| --- | --- | --- | --- |
| `slotSpent` | `SlotSpent` | `{ "minLevel": 1–9 }` | the character spent a spell slot (or pact slot) of level `minLevel` or higher on a cast; the app fires it after the cast. |
| `targetRoll` | `TargetRoll` | `{ "roll"`{ "roll": "Save" \| "Attack", "against": "Spell" \| "Weapon" \| "Any", "natural": { "max": 1–19 or { "byLevel": { "<key>": 1–19 }, "scale"? } } }` | a creature's natural roll of 1 up to `max` on that roll against your spell, your weapon or anything of yours. `max` can be a [scaling table](#scaling-tables) (default `classLevel`). The server never evaluates it: nobody records the target's roll. |

Other systems and new features register their own atoms in the open atom registry
(`ConditionAtoms.Register`); they appear in the vocabulary and the schema without changes here.

**Where each atom is accepted**: attack atoms only in `AttackBonus`, `DamageBonus`, `PowerAttack`,
`CriticalRange` on weapons (target `weapon` or none) and panel state modifiers; `cantrip` only in
`SpellSaveDcBonus` and `SpellAttackBonus`; sheet atoms everywhere a condition is accepted. `AbilityBonus`,
`AbilitySet`, `AbilityMax`, `ResourceMaxBonus`, `DeathSaveFailures`, `HitDiceRecovery` and `SpellSaveAutoFail` take no condition.
References must exist: `state` in a panel of the pack or of a pack it reaches, `hasCondition` among the
conditions, `resource.key` among the resources of the pack or the catalog, `itemMode` among the mode keys of the items of the pack or of the packs it reaches, `counter.key` among the
counters of the pack or of the packs it reaches.

**Breakdowns**: a conditional bonus shows its line with `condition`, the text of the condition in the
request language ("while wearing no armor or light armor"); the app shows it under the line.

```json
{"kind": "MartialArts", "dieByLevel": {"3": "1d6", "5": "1d8", "11": "1d10", "17": "1d12"}, "condition": {"armor": ["None", "Light"]}}
{"kind": "DamageBonus", "value": 2, "condition": {"all": [{"attackWith": "Weapon"}, {"attackRange": "Melee"}, {"grip": "OneHanded"}, {"otherWeapon": false}]}}
{"kind": "AttackBonus", "value": 1, "condition": {"any": [{"state": "sample-echoes-fury"}, {"not": {"shield": true}}]}}
```

Errors carry the path inside the condition: `...condition` (not an object with one key, an atom not
accepted on that type, a missing reference), `...condition.all` (2–8 entries), `...condition.any[1].raining`
(unknown atom) and `...condition.all[0].grip` (invalid value).

### Triggers

Options, feats, class and subclass features and race traits accept `triggers` (at most 5): effects that fire
on an event, a target's roll (`targetRoll`) or a spent spell slot (`slotSpent`). The server lists them in the
sheet with the text of the condition and the resolved values; the app shows `targetRoll` triggers as chips
with roll buttons on the matching attack and spell rows, and `slotSpent` triggers as a prompt on the spell card
after a cast that spent a slot of that level or higher (title: the trigger's source). Nothing is applied
automatically.

```json
"triggers": [
  {"when": {"targetRoll": {"roll": "Save", "against": "Spell", "natural": {"max": {"byLevel": {"1": 1, "14": 2}, "scale": "classLevel:mypack-necromancer"}}}},
   "effects": [{"kind": "AutoFail"}, {"kind": "RepeatDamageDice"}]},
  {"when": {"all": [{"targetRoll": {"roll": "Attack", "against": "Weapon", "natural": {"max": 1}}}, {"state": "mypack-fury"}]},
   "effects": [{"kind": "ExtraDamage", "dice": "1d6+mod:str"}]},
  {"when": {"slotSpent": {"minLevel": 1}},
   "effects": [{"kind": "RollTable", "table": "mypack-spark-surge", "expr": "1d20", "compare": {"op": "<=", "value": "1"}},
               {"kind": "RestoreResource", "resource": "mypack-spark-tides", "amount": 1}]}
]
```

| Field | Type | Description |
| --- | --- | --- |
| `when` | `Condition` | **Required**. Exactly one [event atom](#conditions) (`targetRoll` or `slotSpent`), alone or as an entry of a top-level `all` whose other entries are [sheet atoms](#conditions) (the trigger is listed only while they hold). |
| `effects` | `object[]` | **Required**, 1–4: `{ "kind": "AutoFail" \| "AutoSucceed" \| "RepeatDamageDice" \| "ExtraDamage" \| "RollTable" \| "RestoreResource", ... }`. Each field belongs to one kind (an error on any other). |

| Kind | Fields | What the app offers |
| --- | --- | --- |
| `AutoFail`, `AutoSucceed` | none | the text. |
| `RepeatDamageDice` | none | rolls the damage dice of the line again. |
| `ExtraDamage` | `dice` (**required**, a [resource formula](#resource-formulas): `"2d6"`, `"1d6+mod:cha"`) | rolls the dice. |
| `RollTable` | `table` (**required**, the `key` of a [roll table](#rolltable) of the pack or of a pack it reaches), `expr` (resource formula), `compare` (`{ "op": "<=" \| "<" \| ">=" \| ">" \| "==", "value": formula }`, needs `expr`) | a button that rolls `expr` and, when the total meets `compare` (or always without it), opens the table; and a button that opens the table. |
| `RestoreResource` | `resource` (**required**, a resource of the pack or of a pack it reaches with `playerRestore: true`), `amount` (1–20, default 1) | a button that gives the uses back through the restore endpoint (see `Resource`, "Restoring uses"), shown when the character holds the resource and enabled while it has used uses. |

The sheet carries `triggers[] { source, event, whenText, naturalMax?, roll?, against?, minSlotLevel?, effects[{ kind, text, dice?,
table?, expr?, min?, max?, compareOp?, compareValue?, resource?, amount? }] }`: `event` is the atom key, `naturalMax` the
resolved `max` of a `targetRoll` (a table below its first key hides the trigger), `minSlotLevel` the `minLevel` of
a `slotSpent`, `dice` and `expr` the evaluated formulas (`"1d6+3"`, with `min`/`max`) and `compareValue` the evaluated
value. A `RestoreResource` effect is listed only while the character holds the resource. Errors: `...triggers` (more
than 5), `...triggers[0].when` (no event atom, two of them, or one under `any`/`not`), `...triggers[0].when.targetRoll`
and `...when.slotSpent` (invalid value), `...triggers[0].effects` (count), `...effects[0].kind`, `...effects[0].dice`,
`...effects[0].table` (missing or unknown table), `...effects[0].compare` and `...effects[0].compare.op`,
`...effects[0].resource` (unknown, or without `playerRestore`) and `...effects[0].amount`.

## Counters

A counter is a value of the character that goes up with what happens in play and unlocks rows of effects at
thresholds. Options, feats, class and subclass features and race traits (also shared traits) declare
`counters` (at most 5), can add sources to a counter declared elsewhere with `counterSources` (at most 5)
and can give the player buttons that add to a counter with `counterActions` (at most 5) while the character
holds them.

```json
"counters": [{
  "key": "mypack-fury", "name": "Sample Reserve", "max": "100",
  "sources": [{"on": "DamageTaken"}, {"on": "DamageDealt"}],
  "reset": {"idleRounds": 10, "on": ["Scene", "ShortRest", "LongRest"]},
  "thresholds": [
    {"at": 10, "until": 50, "label": "Awakening", "modifiers": [{"kind": "DamageBonus", "value": 2}],
     "naturalWeapons": [{"name": "Sample Claws", "damage": "1d6", "damageType": "slashing"}]},
    {"at": 20, "modifiers": [{"kind": "DamageResistance", "target": "bludgeoning"}]},
    {"at": 40, "modifiers": [{"kind": "Speed", "target": "climb", "value": "speed:walk"}, {"kind": "Sense", "target": "blindsight", "value": 10}]},
    {"at": 50, "modifiers": [{"kind": "DamageBonus", "value": 3}]}]
}],
"counterSources": [{"counter": "mypack-fury", "on": "DamagePrevented"}],
"modifiers": [{"kind": "AttacksPerAction", "value": 3, "condition": {"counter": {"key": "mypack-fury", "min": 51}}}]
```

| Field | Type | Description |
| --- | --- | --- |
| `key` | `string` | **Required**. Lowercase letters, digits and hyphens; unique among the counters of the pack and of the packs it reaches. |
| `name` | `string` | **Required**, at most 100 characters. Shown on the sheet and in the breakdown labels. |
| `localized` | `object?` | Translations of `name`; the sheet answers `originalName` when it differs ([see below](#translations-localized)). |
| `max` | `string?` | [Resource formula](#resource-formulas) without dice (`"100"`, `"10*prof"`); a constant must be 1–999. Without it the counter goes up to 999. |
| `sources` | `object[]` | **Required**, 1–4 without repeats: `{ "on": "DamageTaken" \| "DamageDealt" \| "DamagePrevented" }`. |
| `reset` | `object?` | `{ "idleRounds"?: 1–100, "on"?: [recharge values] }`. `on` takes the [recharge values](#recharge-values) except `Custom`. |
| `thresholds` | `object[]` | **Required**, 1–12 rows with `at` strictly ascending. |

A threshold row: `at` (**required**, 1–999), `until` (optional, greater than `at`), `label` (at most 60
characters; `localized` translates it), `modifiers` (the [sheet rule modifiers](#sheet-rule-modifiers), conditions included) and
`naturalWeapons` (the [natural weapons](#sheet-grants) of `grants`). A row applies while
`at ≤ value < until`; without `until` it applies from `at` on, so rows stack; an `until` equal to the next
row's `at` makes the row give way to the next one. While a row applies its modifiers and natural weapons feed
the sheet like those of a feature, labelled "<counter name>: <row label>" or "<counter name> (<at>+)".

**What adds.** The server counts `DamageTaken` on every damage path (the character's damage, the encounter's
hit points, the party adjustment, damage through a form or a vehicle's shared damage) with the incoming
amount, temporary hit points included. `DamageDealt` comes from the encounter's hit points when a change
names `sourceCharacterId` (a negative delta on any combatant) and, like `DamagePrevented`, from
`POST /api/v1/systems/dnd5e/characters/{id}/counters/events` `{ "on": "DamageDealt" | "DamagePrevented", "amount": 1-999 }`
(owner or DM, no approval; 400 if no counter of the character listens to it). A panel action adds with the
`counter` [effect](#class-panels). `PUT .../characters/{id}/counters/{key}` `{ "value" }` sets the value by
hand (0 to the maximum; owner or DM, no approval). Every change sends `character.updated`.

**Counter actions.** An action adds a formula to a counter when the player taps it, for example a feat or a
race trait that adds 4d6 as a bonus action once per short rest:

```json
"counterActions": [{
  "key": "mypack-surge", "name": "Sample Surge", "counter": "mypack-fury", "add": "4d6",
  "timing": "BonusAction", "uses": {"max": "1", "recharge": "ShortRest"}
}]
```

| Field | Type | Description |
| --- | --- | --- |
| `key` | `string` | **Required**. Lowercase letters, digits and hyphens; unique among the counter actions of the pack. |
| `name` | `string` | **Required**, at most 100 characters. The button text. |
| `localized` | `object?` | Translations of `name` (the sheet adds `originalName`); `uses` takes its own `localized` with `rechargeText` ([see below](#translations-localized)). |
| `counter` | `string` | **Required**. Key of a counter of the pack or of a pack it reaches. The button shows only while the character holds that counter. |
| `add` | `string` | **Required**. [Formula](#formulas) with the character names, dice allowed, and `counter:<key>`. |
| `timing` | `string?` | `Action`, `BonusAction`, `Reaction` or `Free`. A label only: nothing checks the action economy. |
| `uses` | `object?` | `{ "max", "recharge"?, "rechargeText"?, "regain"? }` like a [resource](#levelsfeaturesresource): `max` is a [resource formula](#resource-formulas) without dice (≥ 1), `recharge` a [recharge value](#recharge-values) (default `LongRest`; `Custom` needs `rechargeText`), `regain` as in resources. The uses become an automatic resource of the character (key `counterAction.<key>`), so rests and recharges restore them. Without `uses` the action has no limit. |

`POST /api/v1/systems/dnd5e/characters/{id}/counter-actions/{key}` `{ "value"? }` runs an action (owner or DM,
no approval): with dice the player sends the rolled total as `value`, checked against the formula's range
(400 outside it or when missing), like the panel `counter` effect. It spends one use (400 when none is left),
adds to the counter up to its maximum and returns `{ key, counter, value, total, dice, character }`; it sends
`character.updated`. 404 if the character has no such action.

**Reset.** `idleRounds`: inside an encounter, when a new round starts and that many rounds have passed since
the last event (the start of the encounter counts as round 1). Outside an encounter there are no rounds: use
`on` (`Scene` resets when the encounter ends and on any rest, following the [recharge values](#recharge-values))
or set the value by hand.

**Using the value.** The [condition](#conditions) atom `counter` (`{ "key", "min"?, "max"? }`) makes any
modifier depend on it, and `counter:<key>` is a [formula name](#formulas) and a `scale`.

**Sheet and combat summary.** `counters[] { key, name, value, max?, sources[], reset { idleRounds?, on[] },
thresholds[{ at, until?, label?, active }] }` and `counterActions[] { key, name, counter, add, expr, min, max,
timing?, resource?, uses? { current, max, recharge, rechargeText? } }` (`expr` is `add` resolved for the
character, `min`/`max` its range). Errors carry the path: `...counters[0].sources[1].on`,
`...counters[0].thresholds[1].at` (not ascending), `...counters[0].thresholds[0].until`, `...counters[0].max`,
`...counters[0].reset.on[0]`, `...counters[1].key` (taken), `...counterSources[0].counter` (unknown counter),
`...counterActions[1].key` (taken), `...counterActions[0].counter` (unknown counter), `...counterActions[0].add`,
`...counterActions[0].timing`, `...counterActions[0].uses.max`.

## Requirements, triggers and normalization

See [ADR 0010](ADR/0010-requirements-triggers-and-uses-in-core.md). The contract belongs to the
core and holds for any system; this section says how D&D 5e fills it in from the pack.

**Requirements.** Each field of [`Prerequisites`](#option) becomes a requirement with status
`met` (satisfied) or `unmet` (not satisfied, with what the character has: "You have 3"):

| Field | Requirement |
| --- | --- |
| `minLevel` | "Fighter level 5" (level in the choice's class) |
| `characterLevel` | "Character level 5" |
| `abilities` | One per ability: "Strength 13" |
| `anyOf` | A single one, "Strength 13 or Dexterity 13": satisfied by **any** of the alternatives |
| `options`, `pactBoon` | "Have “X”" / "“X”" |
| `cantrip` | "Know “X”" |
| `subclasses` | "Subclass X or Y" |
| `races`, `sizes` | "Be X or Y", "Size Medium" (without a race, the size is not checked) |
| `proficiency` | One per proficiency: "Proficiency with heavy armor" |
| `spellcasting` | "Cast at least one spell" |
| `classFeature`, `classes` | "The Spellcasting feature of X" / "A level of X" |
| `spellcastingAbilityMin` | "Spellcasting ability 13" |

`prerequisitesText` gives a `judged` requirement ("Up to the DM") when it is the element's only
condition: the app cannot evaluate it and never makes it not selectable. If there are also `prerequisites`, the
text is the literal version of those fields and is not repeated (in auxiliary levels, on the other hand, the
text is added). Character features also carry "Level N of Class" according to their level, and the
spells of a class that prepares, "Prepared".

**Trigger.** `trigger` (optional, a single line of up to 160 characters) summarizes when a
spell, feature, feat or option activates. The app shows it as "Triggers: …" under the title and never
truncates it. Without it there is no trigger line and the condition stays in the description. More than 160
characters or a line break is an import error (`spells[0].trigger: Cannot exceed 160 characters.`,
`… Must be a single line.`).

```json
{
  "index": "mypack-reflex",
  "name": "Sample Reflex",
  "trigger": "When a creature you can see hits you",
  "prerequisites": { "anyOf": [{ "abilities": { "dex": 13 } }, { "abilities": { "wis": 13 } }] },
  "description": ["Sample text."]
}
```

**Concentration and ritual.** It does not matter how the pack writes them: `concentration: true` or a duration
"Concentration, up to 1 minute"; `ritual: true` or a casting time "10 minutes (ritual)". The
server normalizes them on import and on read, and the catalog's `?concentration=` and `?ritual=` filters
use the same rule.

## The SRD as base pack

The SRD 5.1 is not loaded with dedicated code: it is a format 1 pack,
`server/src/Systems/Dnd5e/seed/srd-5.1.pack.json`, embedded in the server and imported at startup
as the base pack (`IsBase`). Differences from an instance pack:

- `id` `srd`, no prefix in the indices (`wizard`, `fireball`) and no `requires`. It is the only one that
  can declare `skills`. Its skills, its tools (items of category `Tool`), its races and its subraces carry
  their Spanish name in `localized` (`SrdSkillNames`, `SrdToolNames` and `SrdRaceNames` in the converter,
  which fail on a missing name; the names match the app glossary), so texts the server builds with those
  names follow the request language, and the catalog answers those tools and races in Spanish with
  `original`.
- It is imported only if the file's version (`5.1.<n>`) is not the one already imported; reimporting keeps
  the item ids and preserves the content of the packs that extend it.
- It is not generated by hand: `server/tools/SrdPack` produces it from the dataset in
  `server/src/Systems/Dnd5e/seed/srd/` (5e-database, CC-BY 4.0) plus `level-choices.json` and
  `option-sets.json`. After changing those files, regenerate the pack and commit it:

  ```bash
  cd server && dotnet run --project tools/SrdPack
  ```

  The converter bumps `<n>` only if the content changed, and fails if anything in the dataset cannot be
  expressed in the format. The creatures come from the monsters file (`5e-SRD-Monsters.json`, the 2014
  SRD); a `hover` speed becomes the `hover` tag of the fly speed, and extra armor classes (with a spell,
  with a shield, while prone) go into `armorClassType`. Action usage (recharge, per day), action options,
  spellcasting blocks and the links between a shapechanger's forms have no field: their text stays in
  the descriptions where the dataset has it. The `SrdPackEquivalenceTests` test compares what is imported with the capture of the
  catalog from before the pack.

The SRD domain and oath spells (Life, Devotion) come from the dataset's subclass `spells` as `grants.spells` of
the subclass's first level with `minLevel` (the Life Domain's heavy armor, which the dataset lacks, is added
there by the converter as `grants.armor`); the Land circle spells are `grants.spells` of each land option
(`druid-lands`), chosen at level 2.

The format extensions the SRD needed serve any pack: `attribution`,
[shared traits](#shared-traits), per-level spell tables (`spellcastingAbility`,
`spellSlots`...), `features` outside the levels with `level`, item `contents`, starting
equipment `name`, equipment category `items`, `damage` as a list, `healAtSlotLevel`,
`breathWeapon`, `{ "index", "name" }` options in `OriginChoices` and `hitPointsRoll`.

## Translations (`localized`)

Every element (classes, subclasses, features, races, subraces, traits, backgrounds, feats, option
sets and options, spells, items, conditions, rules, reference entries, creatures, optional rules and
their parameters, ability score methods, hit point modes, roll tables, level choices) and the pack
itself accept `localized`: an object from a language code to a subset of **that object's own text
fields**, with the same names and types. The main fields are the original; `language` at the root
says which language they are in (default `en`).

```json
{
  "index": "sample-steady-hand",
  "name": "Steady Hand",
  "description": ["You gain focus.", "| Roll | Effect |", "|---|---|"],
  "trigger": "When you aim",
  "localized": {
    "es": {
      "name": "Mano firme",
      "description": ["Obtienes concentración.", "| Tirada | Efecto |", "|---|---|"],
      "trigger": "Cuando apuntas"
    }
  }
}
```

A pack written in Spanish declares `"language": "es"` and may carry English translations:

```json
{ "formatVersion": 1, "id": "sample-shadow", "name": "Muestra Sombra", "version": "1.0.0", "language": "es",
  "localized": { "en": { "name": "Shadow Sample" } },
  "conditions": [{ "index": "sample-shadow-veiled", "name": "Velado", "description": ["No te ven bien."],
                   "localized": { "en": { "name": "Veiled" } } }] }
```

| Rule | Detail |
| --- | --- |
| Keys | Language codes `xx` or `xx-YY` (`es`, `es-AR`, `pt-BR`); at most 10; never the pack's own `language`. |
| Fields | Only the text fields of that object, listed in each type's table: names, descriptions, `trigger`, notes, labels. Indices, keys, formulas, dice and enums are never translated; any other field is an unknown property. |
| Limits | Every limit of a field applies to each translation (`name` ≤ 200 and one line, `trigger` ≤ 160, paragraphs ≤ 10,000). |
| Paragraph lists | A translated `description`, `body`, `higherLevel` or `featureDescription` replaces the whole list: the paragraph count may differ and Markdown table headers travel with it. |
| Label lists | `tags` are translated entry by entry: the same number as the original. |
| `extends` | A class or race with `extends` cannot carry `localized`; the classes, subclasses and traits it adds can. |
| Nested objects | Every nested object with text carries its own `localized` next to its texts: resources and `uses` (`name`, `rechargeText`), class save DCs (`name`), counters (`name`), threshold rows (`label`), counter actions (`name`), entities and their attacks, slots, toggles, control, replacement and enhancement texts, companion archetypes, growth texts, shared labels, `withoutOrders` and `spellChannel`, natural and breath weapons (`name`), grant groups (`label`), trait options, starting equipment, personality and optional table entries and names, roll table entries (`text`), creature actions, item modes and panel rows and effects. |
| Maps | Texts keyed by name (panel `labels`, companion `featuresByLevel`, creature `senses`) are translated key by key; a key the original lacks is an error. |

**How the API answers.** The server reads `Accept-Language` (with q-values; `es-AR` also tries `es`
after it). For each field it sends the first requested language that has a translation, or the
original. Every catalog element also carries `language` (the language its name came out in) and
`original` (`{ language, name, description?, … }` with the original fields) when some field differs,
or `null`. Nested objects resolve in place and add only `originalName` where a name differs (resources,
counters, counter actions, entities, companion archetypes, creature actions, item modes, starting items,
background tables, trait options, breath weapons, level-up options and features). A name copied onto a character
(an automatic resource, an entity) resolves from its source on read unless the player typed another name;
companions are always named by the player. Catalog link labels follow the same rule: `[[spell:sample-glow]]` reaches a Spanish request as
`[[spell:sample-glow|Resplandor]]` and an English one as `[[spell:sample-glow|Glow]]`, while the texts in
`original` keep the names in the original's language. Translations do not change the element's hash: adding one never marks characters as
changed nor shows the element as changed in the reimport report.

**Storage.** Catalog rows keep the translations of their own columns in `LocalizedJson`
(`{lang: {field: value}}`). Elements stored only as JSON inside another row (the `choices` of an
option, optional rule parameters and every nested object above) keep `localized` inline in that JSON.

**Search finds every language.** The item search (`GET /catalog/items?search=` and the campaign item
one), the spell search (`search=`), the creature search (`q=`) and the rule search (`q=`) match names
(rule titles and tags) in every language at once: the original, the inline `localized` texts and the
texts of every installed translation pack. Accents and case are ignored ("pocion" finds "Poción") and
any term length works. Rules also match their body text, in the original language only. The item
search still accepts `alsoIndexes=longsword,shortsword`, the indices the app adds when the term
matches its glossary ("espada larga").

## Translation packs

A translation pack carries no content: it translates the texts of packs that are already installed (the
SRD base pack `srd` included), so a translation can be published, versioned and enabled apart from
the content.

```json
{
  "formatVersion": 1, "system": "dnd5e", "id": "sample-echoes-es", "name": "Sample Echoes in Spanish", "version": "1.0.0",
  "kind": "Translation", "language": "es", "translates": ["sample-echoes", "srd"],
  "translations": {
    "feats": { "sample-echoes-keen-ear": { "name": "Oído fino", "description": ["Oyes más lejos."],
                                           "resource": { "name": "Ecos" } } },
    "classes": { "sample-echoes-bard": { "resources": { "sample-echoes-notes": { "name": "Notas", "rechargeText": "Al alba" } } } },
    "creatures": { "sample-echoes-bat": { "actions": { "Screech": { "name": "Chillido" } } } },
    "items": { "sample-echoes-staff": { "modes": { "tip": { "name": "Punta" } } } },
    "spells": { "acid-arrow": { "name": "Flecha ácida" } },
    "features": { "rage": { "name": "Furia" } }
  }
}
```

| Field | Rule |
| --- | --- |
| `kind` | `Content` (default) or `Translation`. Only a translation pack may use `translates` and `translations`. |
| `language` | **Required**: the language of the translations. It must differ from the language of every pack in `translates`. |
| `translates` | **Required**, at least one: installed content packs (or `srd`) whose elements it translates. They are also its requirements: a campaign enables it only with them enabled (`400 missing-requirement`), and they cannot be deleted while it is installed (`409 required-by`). |
| `translations` | **Required**: `{ "<type>": { "<index>": { ... } } }`. Types: `abilityScoreMethods`, `backgrounds`, `classes`, `conditions`, `creatures`, `feats`, `features`, `hitPointModes`, `items`, `optionalRules`, `options`, `optionSets` (by `setId`), `races`, `reference`, `rollTables` (by `key`), `rules`, `spells`, `subclasses`, `subraces`, `traits`. Skills are not translatable here. |
| Content | A translation pack has no content sections, `requires`, `localized`, `renames` or `defaultProvenance` (each is an error). Its `name` and `attribution` are plain texts. |

**Each entry** holds the same text fields that inline `localized` accepts for that element, with the
same types and limits (one line names ≤ 200, `trigger` ≤ 160, paragraph lists replaced whole, label
lists with the same count, map keys that exist in the original, Markdown checks and catalog links).
Nested objects go under their own name: a single object (`resource`, `entity`, `companion`,
`personality`, `startingEquipment`, `growth`) is an object; a list (`resources`, `counters`,
`counterActions`, `thresholds`, `modes`, `actions`, `traits`, `parameters`, `panel`, `effects`,
`optionalTables`, `archetypes`, `choices`, `options`) is an object keyed by the entry's `key`,
`index` or `id`, or by its original `name` when it has none (creature actions). Lists whose entries have
none of these (personality entries, starting equipment choices and their options, threshold rows, table
entries) are keyed by position (`"0"`, `"1"`). An element that is not in a `translates` pack, a nested key
the original lacks or a field that is not a text is an error with its path
(`translations.classes.sample-echoes-bard.resources.sample-echoes-nope: Not in the original element.`).

**How it applies.** For each field the server takes the first requested language that has it, looking
first in translation packs and then in the element's inline `localized`, and falls back to the original.
Outside a campaign (the global compendium) every installed translation pack applies; inside a campaign
(`?campaignId=`, sheets, planners) only the enabled ones, and only on elements of enabled packs or the
SRD. When two translation packs give the same field in the same language, the most recently imported
wins. `original`, `originalName` and `language` work as with inline translations.

**Import, reimport and removal.** The import replaces the pack's translations (delete then insert);
`counts` holds the translated elements per type. The dry run (`?dryRun=true`) answers the usual report
plus `kind`, `language`, `translates` and `translated` (`{ "<type>": count }`); a content pack's report
lists in `translationsWithoutTarget` the translated elements that its new version removes (class
features, reference entries and option sets included). Reimporting
a translated content pack keeps its translations; a translation whose element disappeared is ignored.
Deleting the translation pack removes its texts. Translations never change element hashes.

**From inline `localized` to a translation pack.** Remove the `localized` blocks from the content pack
and write each one under `translations.<type>.<index>`, with nested objects under their own key:

```json
{ "index": "sample-steady-hand", "name": "Steady Hand", "localized": { "es": { "name": "Mano firme" } },
  "resource": { "key": "sample-focus", "name": "Focus", "localized": { "es": { "name": "Concentración" } } } }
```

becomes the content element without `localized` plus, in the `es` translation pack:

```json
"translations": { "feats": { "sample-steady-hand": { "name": "Mano firme", "resource": { "name": "Concentración" } } } }
```
