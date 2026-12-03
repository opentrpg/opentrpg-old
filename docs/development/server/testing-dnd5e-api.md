# D&D 5e API tests

Integration tests of `server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests`. Large test classes are `partial`, split by topic
(`<Class>.<Topic>.cs`); private helpers stay in the main part and are shared by all parts.

## Campaign archive round trip

- The source campaign holds every kind of data (characters, inventory, shop with a purchase, stash, lore with cover and
  attachment, two maps with a linked pin and fog, a future session with RSVP, secret message and recommended library
  document, rest and change requests). It is built once per run (guarded by a semaphore) and exported as its owner.
- Two in-memory SQLite servers play source and target. Target variants: with the example pack, without it, and with a
  D&D 5e module that registers no archive contributor.
- Table names key the import id map: the core and the module never share a table name.
- Expected result: new ids with references rewritten, every user replaced by the importer (or by nobody), characters
  unassigned (the old player is only a hint, NPCs stay NPCs), reminders regenerated, no RSVP, invitation or transfer,
  pending requests left behind and resolved ones kept as history, files stored again with the same bytes.
- A missing pack stops the import unless the explicit option is given; its items become hand-made items and its feats
  are flagged for replacement. Pack contents never travel, only id, name, version and the indexes characters use.
- Library documents are imported only when the importer is an administrator.
- Assigning characters is a direct action of the owner or a DM, only to a player.

## SRD pack equivalence

- `Fixtures/srd-catalog-snapshot.json` is a snapshot of the SRD catalog the seeded pack produces: row count
  per catalog table, sample definitions and a digest of every row. JSON columns are compared by meaning (keys sorted;
  null, false, empty arrays and empty objects left out).
- Deliberate differences are listed with their reason in `SrdSnapshot.AcceptedDifferences`; rows added on purpose in
  `AcceptedAdditions`, and whole tables that grew on purpose in `AcceptedTableAdditions` (the count of new rows; the
  rows the capture has are still compared: the 247 SRD monsters beyond the 87 beasts).
- Keys added on purpose inside creature traits and actions (`usage`) are left out of every creature row before the
  digest by `AcceptedCreatureEntryFields`, with their reason; every other byte of the beasts is still compared.
- `UPDATE_API_FIXTURES=1` rewrites the fixture; `SRD_SNAPSHOT_DUMP=<file>` writes every row in full to diff two captures.
- The factory used loads the SRD only; no pack is imported into it.

## Level-up walkthrough

- Walks every SRD class from level 1 to 20 and checks that each choice the SRD grants is asked as a required,
  answerable choice (ASI, subclass and catch-up, cantrips and spells known, wizard spellbook, expertise, fighting
  styles, invocations, pact boon, metamagic, mystic arcanum, favored enemies and terrains).
- ASI levels follow the SRD text; the rogue table in the dataset is not monotonic.
- Characters created without a subclass (including level-1 subclasses) get it at the next level-up; a level-1 choice
  never answered is caught up at the next level-up.

## Routes

- All D&D 5e routes live under `/api/v1/systems/dnd5e` (there are no aliases elsewhere), and character and
  campaign routes answer 404 for a campaign of another game system.
- A path without endpoint answers a ProblemDetails without detail (or 405); a handler's own 404 carries a detail.

## Rules reminders used by assertions

- Temporary hit points do not stack (the higher stays), take damage first, and healing does not restore them.
- Concentration checks and Natural Recovery are forced decisions; an invalid feat (lost prerequisite) must be replaced.
- Origin and first-class choices block activation while missing; a DM can change them directly on an active character.

## Realtime measurement

- `Measurement/RealtimeMeasurementTests` plays a scripted table session and reports what the realtime flow costs. It is
  skipped unless `RUN_MEASUREMENTS=1` and carries `Category=Measurement`; CI never sets the variable. Run it with
  `RUN_MEASUREMENTS=1 dotnet test server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests --filter Category=Measurement`.
  The report goes to the test output and to `realtime-<mode>.md` and `.json` in `MEASUREMENTS_OUT` (default:
  `measurements/` next to the test assembly).
- Table: a DM and four players with an active level-3 fighter each, every one with a real `HubConnection` (JSON protocol,
  WebSockets through `TestServer.CreateWebSocketClient`) and an `HttpClient` behind `CountingHandler`. The handler sends
  `Accept-Encoding: gzip`, counts the body as received (gzip) and decompressed (raw); headers are not counted.
  `CountingWebSocket` counts every hub message with its WebSocket frame header and sorts it by event type, ping or
  control. The factory serves one HTTP request at a time (the in-memory SQLite connection cannot serve two), so latencies
  are in-process figures where queueing grows with the number of requests.
- Script: 30 HP changes (a third by the DM's party adjust, the rest by the owner), 20 second-wind uses (spent by the
  owner, restored by the DM), 5 conditions, 2 rests (request and approval), 1 level grant, 10 messages (4 to the whole
  party, 6 secret). The fourth player disconnects after the HP changes and rejoins with its last `seq` after the
  resource uses (replay); at the end the third player rejoins with `lastSeq` 1 (`sync.gap`, full refresh).
- Client policy (`RefetchPolicy`, `MeasurementMode.Refetch`) follows `CampaignRefresher` and the 5e
  `onRealtimeEvent`: each event invalidates resources, and only the ones the emulated screen watches are fetched. The
  player is on My session (character list, own sheet and inventory, inbox and unread count); the DM is on the DM table
  (party, pending rest and change requests, stash, shops, own sessions) and fetches the activity list on
  `activity.logged`. Invalidations in the same 16 ms frame share one request, a newer response wins over an older one.
  Duplicates by `seq` are dropped; a `prev` hole or `sync.gap` runs the full refresh.
- Each scripted action ends when every connected client holds the newest `seq` the server's `CampaignEventLog` logged
  for its user and the fetches those events started have finished (`MeasurementTable.IdleAsync`). No quiet-time window:
  a slow machine only makes the wait longer, never cuts an action short. A disconnected client only waits for its own
  fetches; it gets the missed events by replay when it rejoins.
- Modes: `Refetch` is the policy before list lines (every character event reloads the whole character list) and stays
  as the baseline; `LineRefetch` is the app's current policy (`CharacterListEntries`): an event about one character
  fetches that character's list line (`GET /campaigns/{id}/characters/{characterId}`) and patches the held list, and
  falls back to the whole list when several characters (or a full refresh) share the frame, the list is still loading,
  the line is not listed or was renamed. `Delta` is the app's policy with tracking deltas: a `character.updated` with a
  `delta` patches the party member, the list line and the own sheet (`Dnd5eDeltaPatch`, the same rule the server
  verifies) when the held version is the delta's `base` and nothing for that resource is scheduled or loading, and falls
  back to `LineRefetch` for that resource otherwise. Each mode is its own test, runs on its own factory (the two
  baselines remove `ICharacterDeltaSource`, so their hub messages carry no delta) and writes `realtime-<mode>.md`.
- `DeltaSessionTests` (not skipped) plays a short delta session: HP and resource changes cost no request, a condition
  still refetches, an outdated held version refetches the line, sheet, inventory and party, and nothing diverges.
- `PostgresDeltaSessionTests` plays a short delta session against PostgreSQL, where `updatedAt` keeps whole
  microseconds (SQLite keeps every tick): a DM and two players, HP changes by owner and DM, temporary HP, a second-wind
  spend and restore, a condition that must carry no delta, and an outdated held version. After every delta it checks
  that the delta's `updatedAt` equals the value read back from the database, and at the end that every held list,
  party and sheet equals a fresh GET. It uses `[PostgresFact]` (linked from the core API tests with `PostgresDatabase`),
  so it is skipped unless `OPENTRPG_TEST_POSTGRES` holds a connection string to a server where the user may create
  databases; each run creates a fresh database, migrates it with the real migrations and drops it afterwards. Run it with
  `OPENTRPG_TEST_POSTGRES="Host=localhost;Username=postgres;Password=change-me" dotnet test
  server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests --filter Category=Postgres`.
- The .NET client runs event handlers after the join's completion even though the replay comes first on the wire, so
  the emulated client takes the join's `seq` only on a fresh join.
- Latency of an event: from the start of the action that caused it to the end of the last request it triggered (or its
  arrival when it triggers none). Reconnect and gap latencies start when the reconnection starts.
- Correctness: after the session every client compares each resource it holds with a fresh GET (as JSON, since a
  patched list is re-serialized); the test fails on any difference.
