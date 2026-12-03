# API integration tests (OpenTrpg.Core.Api.Tests)

## Host and factories

- `ApiFactory` boots the API against in-memory SQLite (one open connection per factory, schema from `EnsureCreated`) and a fake email sender. The initial admin is created through `POST /api/v1/setup/admin` on first use of `CreateAdminClientAsync`, unless a subclass disables it (`ApiFactoryWithoutInitialAdmin` keeps the first-boot state).
- The SRD catalog import is off by default; `CatalogApiFactory` turns it on and is shared through `CatalogCollection` so the import runs once.
- Login rate limits are raised by default (all clients share one address and helpers log in often); a factory overrides `RelaxLoginRateLimits` to keep the real ones. The hub limit always keeps its default.
- `RemoteIpAddress` gives the test server a client address so forwarded-header logic can judge it. `PublicUrl` is mandatory and decides the origin of every emailed link.
- The background `ReminderDispatcher` is off by default; tests call the processor directly. `DispatcherApiFactory` runs it, polling every second.
- Specialised factories: `ContentApiFactory` (1 MB upload limit), `SmallImportLimitsApiFactory` (small archive limits), `MapEventsApiFactory` (records campaign events instead of sending them), `BrokenHubApiFactory` (hub context throws on every send).

## Users and scenarios

- `TestUsers` inserts users straight into the database and mints the access token with `ITokenService`: much faster than `CreateUserAsync` (admin API plus password setup). The first user of an instance is its admin, so the admin must exist before direct inserts.
- `CampaignScenario` is a campaign with an Owner, a DM, a Player and an authenticated outsider.
- `EnablePacksAsync` activates imported packs in a campaign as its DM; imported packs start inactive.

## Helpers

- File, lore, map and library tests share `ContentTestHelpers` (byte builders for PNG, JPEG, WebP, PDF and APK; a real PNG with valid CRCs and all five filters for the fog decoder).
- Item, inventory and shop tests share `ItemTestHelpers`. Activating a character requires answering the level-1 class choices first; `AnswerClassChoicesAsync` picks the first eligible options, preferring ones without numeric effects, so the sheet stays predictable.
- `ArchiveTestHelpers` exports and imports archives through the API and builds hand-made hostile archives.
- `Dnd5eReadModels` reads the D&D 5e fields that travel at the same level as the core ones in character responses.
- Session instants are truncated to whole minutes so JSON and database round trips are exact.

## Conventions worth knowing

- Realtime tests use long polling; WebSockets work only through `TestServer.CreateWebSocketClient` given to the client as `WebSocketFactory` (the D&D 5e realtime measurement does it); every test joins the campaign before triggering the change. A connection is only considered started once the hub registered it, because the shared SQLite connection must not serve two requests at once.
- The campaign archive is hostile input: every malicious case answers 400 (or 413) and leaves no campaign, file row or file on disk.
- Library tests that edit the seeded SRD document restore it afterwards because the class shares the factory and tests run in any order.
- The attribution test compares against fixed exact bytes; they must not change.
- Large test classes are split into `partial` classes by topic (`Class.Topic.cs`); the primary constructor and fixture interface live in the file named after the class.
