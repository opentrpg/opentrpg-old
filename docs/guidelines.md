# OpenTRPG guidelines

Rules for anyone changing this repository. How a change reaches `master` is in
[CONTRIBUTING.md](../CONTRIBUTING.md); topic notes per area live in [development/](development).

## Product

- OpenTRPG is a companion app for tabletop campaigns played **in person** (today the D&D 5e
  module). Self-hosted ASP.NET Core server with Docker; Flutter client for Android and Flutter
  desktop for the DM (Linux first, [ADR 0014](ADR/0014-flutter-desktop-client.md)).
- Rules: **SRD 5.1 (2014)**. Rules texts and content names (spells, features, feats) as the SRD or
  the pack gives them. System terms the UI shows often (classes, races, damage types, properties,
  mundane weapons and armor, conditions, schools, languages) and the SRD magic items come from a
  glossary indexed by the SRD `index` (`app/packages/dnd5e/lib/i18n/glossary.dart`,
  [ADR 0013](ADR/0013-spanish-glossary.md)), with the original shown dimmed in the detail; packs
  bring their own with `localized`. CC-BY 4.0 attribution is mandatory in the app and the
  README.
- **Semi-automatic sheet**: the app calculates from class, race and level; any calculated value can
  be overridden (`CharacterOverride`) and the UI marks it.
- **Origin of every point**: every value with a bonus travels with its breakdown (`breakdowns` in
  the sheet, `attackBreakdown` and `damageBreakdown` in attacks) and the UI shows it with a tap
  (`StatValue`). A `+X` is never shown without a way to explain it.
- **Real time only for campaign events** ([ADR 0006](ADR/0006-signalr-real-time.md)): SignalR hub
  at `/hubs/campaign` that notifies ids (`character.updated`, `party.rest`, `message.received`...),
  plus a small versioned delta for HP, temporary HP and resource uses that the client patches in place;
  anything else, and any version gap, is fetched again over HTTP. Private dice with local history.
- **Offline is read-only**: the app caches the last state; writes are disabled without network.
- **Connection state lives in the Server screen**, never in a constant bar: a band only when
  writes are blocked (offline, read only, session ended), never for a reconnection.
- **Never open a screen the user did not ask for**, and never block back. An event is told (sound,
  system notification) and what it leaves to do goes to the "To do" tray of My session, which the
  player opens when they want; wizards can be paused and resumed. The single exception is the
  Android alerts permission screen at start after signing in, offered twice at most. A sound is
  silent while its related screen is open, several events within 3 s give one sound, and what a
  reconnection recovers sounds once ([alerts](development/core/alerts.md)).
- Short and long rests are **requested** by the player and approved by the DM; levels are
  **granted** by the DM and the player completes the level-up wizard (HP by physical roll; feats
  always available).
- Distribution: APK, AppImage, desktop tarball and a single-file Flatpak bundle (no Flathub) in the
  public GitHub releases. Self-update is on by default: the app checks those releases at startup
  (at most once a day, the user can turn it off) and offers the new version, the single exception
  to no unrequested network; it updates the APK and the AppImage itself (inside Flatpak it only
  points to the release).
- Official documentation: **no document ships with the installation**. The administrator uploads
  PDFs to the instance library (the SRD 5.1 PDF is CC-BY and may be uploaded) and **content packs**
  in JSON ([ADR 0007](ADR/0007-private-content-packs.md), [content-packs.md](content-packs.md)) that
  live only in their database and are enabled per campaign. Nothing copyrighted by Wizards of the
  Coast in the repository; `content-packs/` is in `.gitignore` and examples are fictitious.
- No new game system without a concrete game to support; the system contract grows from what the
  existing modules need ([ADR 0009](ADR/0009-framework-and-game-systems.md)).
- The server address is chosen in the app (LAN, VPN or domain); plain HTTP is allowed on trusted
  networks.

## Permissions

- Global roles: `Admin` (creates users, manages the library), `User`.
- No public sign-up: an administrator creates each account and the user sets the password from an
  emailed link (a forgotten password is reset the same way).
- Campaign roles: `Owner` (single, transferable), `DM` (co-DMs named by the Owner), `Player`. On a
  transfer the outgoing Owner becomes DM or Player, as they choose.
- Only the DM creates sessions and writes the session summary; every member reads the journal.
- Homebrew items belong to the campaign, and so do a character's items. The player changes the
  latter only through **operations**: buy and sell in an open shop, equip, use a consumable,
  attunement.
- **Combat self-tracking without approval**: HP, temporary HP, death saves, slots, resource uses,
  conditions, concentration, short and long rest.
- Everything else (level up, editing stats, items by hand, custom items, gold outside purchases)
  creates a `ChangeRequest` that the DM approves or rejects. **The DM or Owner applies directly
  and never goes through approval in their campaign**; they also have party actions
  (`/systems/dnd5e/campaigns/{id}/party/*`) and secret messages to specific characters.
- A player only sees the sheets of their own characters. Their character list holds their own
  characters (drafts included) and the active characters of the other players; never NPCs (no
  owner) or other players' drafts. The server enforces it.
- The DM sees the delivery state of what they send: a granted level (sent, seen, completed) and
  their secret messages (sent, read). Only the character's player marks a level as seen and only
  the recipient marks a message as read; only DMs and the Owner read the list.
- Party actions without a selection (rests, levels, a new day, splitting the stash money) apply
  to the active player characters; an NPC only when the DM selects it.
- Campaign views: General (everyone), DM table (DM and Owner only) and My session (Player only).

## UI and design

- [DESIGN.md](../DESIGN.md) is the design guide: colours, typography, components, do's and
  don'ts. What it settles is not asked again; what it does not settle is decided with a sketch
  and then written into it. Every new screen is designed before it is built and reviewed with a
  real screenshot.
- "Dungeon notebook" identity: what is spent is crossed out and nothing disappears. Two styles over
  the same navigation, palettes and meanings, picked in Personalization: **Notebook** (default:
  faint grid, frame cards, 3 px corners, ink main button, small-caps section titles, crossed-out
  boxes) and **Signage** (filled cards, rounder corners, very large numbers, HP bar, use dots,
  filled row pictograms). Screens never branch on the style: they use the shared widgets of
  `app/packages/core/lib/core/theme/style_widgets.dart` (`StyledCard`, `UseMarkers`, `HpMeter`,
  `AmountMeter`, `RowIcon`, `BigNumber`, `StyleBackground`) and `SectionHeader`, the only ones that
  read the style tokens.
- Six palettes with dark and light variants (`app/packages/core/lib/core/theme/palettes.dart`,
  measured contrast checked by a test; Nebula by default, Onyx the sober one); damage, healing,
  magic and pending keep the same colour in every palette. Cinzel only for campaign and character
  names; every other title, and all text, in Atkinson Hyperlegible Next by default. The user picks
  mode (System by default), palette, style and fonts in Personalization. No colour outside the
  tokens; gold only for what awaits a decision or the turn (`ReservedGold`, or a stripe or edge on
  what waits); class colours only on the class stripe and icon.
- Bundled fonts and icons: Almendra, Cinzel and IM Fell English (names), Source Sans 3,
  Atkinson Hyperlegible Next and Lora (text), all SIL OFL with their license notice in
  `app/assets/licenses/`, and the project's **own** icons in `app/assets/icons/` (project license).

## Code

- **At most 200 lines per file.** Split by responsibility. Dart: keep the original path as the
  entry point that exports the parts (`export`; `part` only when privacy forces it). C#: keep
  namespaces and type names; split into files or partial classes. `scripts/check-rules.sh`
  enforces it (generated files and migrations excluded); its baseline only shrinks.
- **Material from `material_ui`.** Import `package:material_ui/material_ui.dart` (and
  `package:cupertino_ui/cupertino_ui.dart`), never `package:flutter/material.dart` or
  `package:flutter/cupertino.dart`: the framework copies are deprecated and their types differ.
  `scripts/check-rules.sh` fails on the legacy import anywhere but `core/ui/legacy_material_scope.dart`
  (see `docs/development/core/ui.md`, "Material library"). Host delegates come from
  `coreLocalizationsDelegates`, not from the generated `localizationsDelegates` getter.
- **No comments.** Only linter directives (`// ignore:`, `#pragma`). What a comment would explain
  goes, condensed, to `docs/development/<area>/<topic>.md` in English; drop what the code already
  says.
- **English everywhere**: identifiers, docs, commits. Every user-facing text lives in a catalog:
  - Dart: `gen_l10n` per package, `lib/l10n/<pkg>_en.arb` (template, source of truth) and
    `<pkg>_es.arb` with the Spanish translation; `CoreLocalizations` (core) and
    `Dnd5eLocalizations` (D&D 5e), registered in both hosts. Locale = device, fallback English.
    Keys grouped per screen (`<screen><Element>`). The app sends the language as
    `Accept-Language`.
  - C#: `Resources/Strings.resx` (English, neutral) and `Strings.es.resx` per project, read
    through the generated `Strings` class ([server localization](development/server/localization.md)).
    The UI culture comes from `Accept-Language`, fallback English. FluentValidation messages use
    the `WithMessage(_ => ...)` overload; no message in a `static readonly` field.
  - Tests assert English text (default locale); each package keeps a small test that loads `es`.
    Tests fail on loose user-facing strings and on unused catalog ids.
- Server: light Clean Architecture. `Domain` without dependencies; `Application` with use cases,
  DTOs and validation (FluentValidation); `Infrastructure` with EF Core/Npgsql, SMTP and files;
  `Api` only with endpoints, auth and hosting. EF entities are never exposed by the API. EF
  migrations with descriptive PascalCase names; idempotent SRD seed.
- Flutter: core in `app/packages/core/lib/core` (http, auth, cache, theme, i18n) and
  `app/packages/core/lib/features/<feature>/{data,domain,ui}`; D&D 5e code in
  `app/packages/dnd5e/lib/<feature>/...`, connected through the `GameSystemUi` contract. Between
  packages `package:opentrpg_core/...` and `package:opentrpg_dnd5e/...`; inside a package,
  relative imports. Riverpod for state, `dio` for HTTP, `drift` for the cache. One pub workspace
  at the root, one `pubspec.lock`.

## Testing

- xUnit on the server: sheet calculations in `OpenTrpg.Systems.Dnd5e.Domain.Tests`; integration
  with in-memory SQLite in `OpenTrpg.Core.Api.Tests` (and `OpenTrpg.Systems.Dnd5e.Api.Tests` for
  the module routes). `flutter test` in `app/` and `desktop/`.
- Run what you changed; the pull request runs everything. A failure seen only in the full run is
  narrowed to the smallest set that reproduces it.
- Every fix comes with a test that fails without it.
- No behaviour change hides inside a refactor: a bug found while splitting is reported, then fixed
  in its own change.

## Privacy

This repository is public. Never put in code, docs, seeds, tests, example logs, commits or issues:

- real emails, names or nicknames of real people;
- real domains, IPs, exposed ports or server paths;
- passwords, JWT keys, API keys, connection strings with credentials;
- local paths, user or machine names, concrete hardware models.

Use fictitious values (`admin@example.com`, `trpg.example.com`, `change-me`, documentation IPs
`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`) and keep them in `deploy/.env.sample`; real
values live only in `deploy/.env`, which is ignored. Images and binaries are committed without
metadata. The Android app trusts the device's user certificates (own CA) and can pin a
certificate fingerprint per host; email goes through the operator's SMTP (465 implicit TLS or 587
STARTTLS; own CA via `SSL_CERT_FILE`).

## Hosting

- Docker Compose with only `api` and `postgres`; the API listens on a host port and the operator
  puts their own reverse proxy with TLS in front. The public URL is the mandatory
  `App:PublicUrl` (`PUBLIC_URL` in `.env`), used by the links in emails. The first administrator
  is created at `https://<host>/admin` the first time. Details: [deploy/README.md](../deploy/README.md).

## Commands

```bash
# Server
cd server && dotnet build && dotnet test
cd server && dotnet run --project src/Core/OpenTrpg.Core.Api   # http://localhost:8080/swagger
dotnet tool restore   # dotnet-ef, pinned in .config/dotnet-tools.json
cd server && dotnet ef migrations add <Name> -c CoreSchemaContext -p src/Core/OpenTrpg.Core.Infrastructure -s src/Core/OpenTrpg.Core.Api -o Persistence/Migrations
cd server && dotnet ef migrations add <Name> -c Dnd5eSchemaContext -p src/Systems/Dnd5e/OpenTrpg.Systems.Dnd5e.Infrastructure -s src/Core/OpenTrpg.Core.Api -o Persistence/Migrations
PGHOST=... PGUSER=... PGPASSWORD=... PGDATABASE=<empty db> bash scripts/check-schema.sh update   # after a migration

# Client
cd app && flutter pub get && flutter analyze && flutter test   # analyze walks the 3 packages
cd desktop && flutter analyze && flutter test && flutter build linux   # apt: clang, cmake, ninja-build, libgtk-3-dev, libsecret-1-dev, libgstreamer1.0-dev, libgstreamer-plugins-base1.0-dev
cd app/packages/core && dart run build_runner build --delete-conflicting-outputs   # drift cache
cd app && flutter run   # the server URL is set inside the app ("Server" screen)
cd app && flutter build apk --release --dart-define=API_BASE_URL=https://trpg.example.com

# Rules and version
bash scripts/check-rules.sh
bash scripts/version.sh check

# Deployment
cd deploy && cp .env.sample .env && docker compose pull && docker compose up -d
```
