# ADR 0009 — Tabletop framework and game systems as modules

**Status**: accepted (2026-10-10). Product name: **OpenTRPG**.

## Context

Part of a tabletop companion depends on the rules of a game: the character domain (abilities,
saving throws, proficiency, spell slots, death saves, rests, levelling up), the catalogue (classes,
races, backgrounds, spells, items) and much of the app (sheet, wizard, combat, class panels). The
rest (users, campaigns, roles, sessions, journal, lore, maps, library, messages, shop and
transactions, change requests, dice, real time, releases) does not depend on any system.

OpenTRPG is a **framework for building tabletop experiences**; D&D 5e on the SRD 5.1 is its first
game system. A **5e-compatible** supplement (new classes, subclasses, feats, spells, items) is not
another system: it is content of the 5e system, delivered as a content pack.

## Decision

1. **A core and game systems as modules.** The server and the app are split into a generic core
   and system modules. Each campaign declares its system (`Campaign.SystemId`); the server
   exposes `GET /api/v1/systems` and loads the registered modules. A single deployment (one API,
   one app) serves several systems.
2. **System contract on the server** (`IGameSystem`): sheet schema (what a character stores),
   sheet computation with breakdowns, creation and levelling up, combat summary, rests and
   recovery, catalogue (definition types, pack import) and validation of choices. The core only
   knows `Character` as an entity with identity, campaign, owner, status, portrait, notes and a
   sheet document that the module interprets.
3. **System contract in the app** (`GameSystemUi`): sheet tabs, creation wizard, level-up flow,
   combat view, catalogue pages, DM party panel. The core provides navigation, theme, cache, dice,
   real time, campaigns, sessions, lore, maps, library, messages, shop and change requests.
4. **D&D 5e is the first module.** Its endpoints live under the system prefix
   (`/api/v1/systems/dnd5e/...`). The SRD 5.1 is the module's **base pack** (CC-BY, embedded in
   it, [ADR 0003](0003-srd-5-1-content.md)); any other 5e material is a private pack of the
   instance ([ADR 0007](0007-private-content-packs.md)).
5. **Content packs belong to a system and are activated per campaign.** The 5e format
   ([content-packs.md](../content-packs.md)) covers what a rulebook brings: complete classes with
   their tables and resources, feats, conditions, optional rules and tables. Each campaign chooses
   which packs imported into the instance are active (the system's base pack always is): one
   campaign can play with a supplement and another without it.
6. **No invented rules.** The 5e module implements what the SRD and, in its pack, a supplement
   say; what a pack cannot express is documented as a limit, not improvised.

## Layout

- Server: `server/src/Core/OpenTrpg.Core.{Domain,Application,Infrastructure,Api,Api.Abstractions}`
  and `server/src/Systems/Dnd5e/OpenTrpg.Systems.Dnd5e.{Domain,Application,Infrastructure,Api}`,
  with tests per side in `server/tests/`.
- App: `app/packages/core` and `app/packages/dnd5e`, used by both hosts (`app/` for Android,
  `desktop/` for Linux).
- Database: one runtime `AppDbContext` built from the core configurations plus each module's
  `IModelConfigurator`, and one migrations-only context per owner (`CoreSchemaContext`,
  `Dnd5eSchemaContext`), each with its own baseline migration and history table
  ([database.md](../development/server/database.md)).

## Consequences

- A second real system will validate the contract once a concrete game exists; until then the
  contract grows from what the existing modules need.
- A single repository (`server/`, `app/`, `desktop/`, `docs/`) is enough. Private packs cannot
  enter it (ADR 0007); if they are versioned, they go in a separate private repository.
