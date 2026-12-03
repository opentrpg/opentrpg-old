# ADR 0009 — Tabletop framework and game systems as modules

**Status**: accepted (2026-10-10). Product name: **OpenTRPG**.

## Context

The application started as a D&D 5e companion: the character domain (abilities, saving throws,
proficiency, spell slots, death saves, rests, levelling up), the catalogue (classes, races,
backgrounds, spells, items) and a good part of the Flutter app (sheet, wizard, combat, class
panels) assume the 5e rules. The rest (users, campaigns, roles, sessions, journal, lore, maps,
library, messages, shop and transactions, change requests, dice, real time, releases) does not
depend on any system.

The goal becomes a **framework for building tabletop experiences** where D&D 5e (SRD + PHB) is the
first system and other 5e supplements are added later as packs.

Measured on `master` on 2026-10-10:

| Layer | Generic (core) | Depends on 5e |
|---|---|---|
| `Dnd.Domain` | Users, Campaigns, Sessions, Lore, Maps, Library, Files, Messages, Releases, Common, Rules (dice) | Characters (47 files), Catalog (33), Items (10: template with damage, AC, rarity, attunement) |
| `Dnd.Application` | campaigns, sessions, lore, maps, library, messages, shop, requests, admin | Characters, Catalog, Party (rests, level), part of Items |
| `Dnd.Infrastructure` | persistence, SMTP, files, SignalR | `Catalog/SrdDataset`, SRD seed, content packs, catalogue and sheet migrations |
| Flutter app (~60 k lines) | `core` (10 k), campaigns, session, sessions, lore, maps, library, admin, auth, home, settings, server (~14 k) | characters (23 k), catalog (4 k), items (5.6 k, partial), dice (1.2 k, generic except labels) |

A third-party **5e-compatible** supplement (new classes, subclasses, feats, spells, items): it is
not another system, it is content of the 5e system. What the pack format lacks today is support
for complete classes, feats and the mechanics specific to those classes.

## Decision

1. **A core and game systems as modules.** The server and the app are split into a generic core
   (everything in the left column) and system modules. Each campaign declares its system
   (`Campaign.SystemId`); the server exposes `GET /api/v1/systems` and loads the registered
   modules. A single deployment (one API, one app) serves several systems.
2. **System contract on the server** (`IGameSystem`): sheet schema (what a character stores),
   sheet computation with breakdowns, creation and levelling up, combat summary, rests and
   recovery, catalogue (definition types, pack import) and validation of choices. The core only
   knows `Character` as an entity with identity, campaign, owner, status, portrait, notes and a
   sheet document that the module interprets.
3. **System contract in the app** (`GameSystemUi`): sheet tabs, creation wizard, level-up flow,
   combat view, catalogue pages, DM party panel. The core provides navigation, theme, cache, dice,
   real time, campaigns, sessions, lore, maps, library, messages, shop and change requests.
4. **D&D 5e is the first module** (`Systems/Dnd5e` on the server and `packages/dnd5e` in the app)
   and is moved as is: same rules, same endpoints under the system prefix, same screens. The SRD
   5.1 stops being an embedded seed and becomes the module's **base pack** (CC-BY, bundled with
   it); the PHB remains a private pack of the instance (ADR 0007).
5. **Content packs belong to a system and are activated per campaign.** The 5e format (ADR 0007,
   `docs/content-packs.md`) grows to cover everything a rulebook brings: complete classes with
   their tables and resources, feats, conditions, optional rules and tables. Each campaign chooses
   which packs imported into the instance are active (the system's base pack always is): one
   campaign can play with a supplement and another without it. A supplement is integrated as a
   private pack of the 5e system, like the PHB.
6. **No invented rules.** The 5e module implements what the SRD, the PHB and, in its pack, that
   supplement say; what a pack cannot express is documented as a limit, not improvised.

## Consequences

- A large but mechanical restructuring: move, do not rewrite. Each step leaves `master`
  deployable and the tests green; the app keeps working for 5e at all times.
- Names: the solution, the packages and the image become `OpenTrpg.*` once the core is separated;
  the repository is renamed to `OpenTRPG` at that moment (GitHub redirects the previous name).
- A second real system will validate the contract once a concrete game exists; until then the
  contract is designed from what 5e needs.
- A single repository (monorepo: `server/`, `app/`, `docs/`) remains enough. Private packs (PHB or
  other supplements) cannot enter it (ADR 0007); if they are to be versioned, they go in a
  separate private repository of the owner.
- A single `AppDbContext` with a composite model (the core and each module contribute their
  configurations) and a single migration history: 11 of the 32 existing migrations touch tables on
  both sides and cannot be split (amended later).
