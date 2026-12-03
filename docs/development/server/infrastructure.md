# Core infrastructure

## Campaign archive

- `ArchiveRowCodec` writes an entity as a JSON row and reads it back from the EF model: every mapped
  property (owned types as nested objects) in camelCase, with the value after the configured
  conversion, so enums and JSON lists travel as text. Shadow properties are skipped. Reading checks
  what the database would (required values, maximum lengths, enum values, no NUL characters); a
  failure is an invalid archive. Values are set through backing fields without running domain logic.
  Only conversions configured in the model are used, never those a provider adds, so the archive is
  the same on any database. Instants are always UTC.
- `ArchiveTable` says which rows belong to the campaign, its key and how each column referring to
  something else is rewritten (`ArchiveColumnKind`: campaign, reference, required or optional user,
  item template). Every other mapped column travels as it is, so a table must account for every
  `Guid` column; a test checks it so a new reference cannot point at another campaign.
- Catalog items (SRD or content pack) travel by source and index (`$template`), never by content.
  When the target server lacks them the entry keeps its overrides and the item name.
- `CoreArchiveTables` lists the tables in build order. Not archived: members (they travel as names),
  invitations, ownership transfers, reminders (regenerated), RSVPs, pending change and rest requests
  (a DM of the new server would apply them without context), enabled content packs (named in the
  manifest), fog masks and files (their own sections). Only homebrew item templates travel and they
  come back as homebrew. A character without owner keeps the old owner name as a hint. Message senders
  stand for "the DM".
- `ArchiveTableSet.BuildAsync` first assigns a new id to every row (so references in any order,
  including a table to itself, resolve), then builds the rows; unknown tables are ignored.

## Content packs and catalog

- `ContentPackRegistry` keeps one `ContentPack` per pack. Import and delete run in one transaction
  in which the game system of the pack (the `system` JSON field, or the default system) validates it
  and writes or deletes its definitions. A new pack is enabled in no campaign; deleting one removes
  its activations.
- `CatalogScopeResolver`: the base sources of a system are its registered base packs plus
  `GameSystemInfo.BaseCatalogSources`, so an instance whose base pack is not loaded still sees its
  base content. `ItemQueries` hides items of deleted packs that are kept only because an inventory,
  shop or stash uses them.

## Persistence

- At runtime `AppDbContext` applies every `IModelConfigurator`: one context, one unit of work for
  the core and the game system modules. Each owner keeps its own schema and migrations (see
  `database.md`).
- Users are never deleted while they have history (they are deactivated), so user foreign keys do
  not cascade. References to `StoredFile` and item templates use NoAction so deleting a campaign can
  cascade over its files, homebrew templates and the rows using them in one statement; the
  application deletes a file or template only once nothing refers to it.
- Lists are stored as JSON text (`JsonListConversion`) so the same model works on PostgreSQL and
  SQLite; enums by name. Optional lists store null as SQL NULL.
- SQLite cannot order or compare `DateTimeOffset`, so repositories sort and filter by date in
  memory (campaigns have at most a few hundred sessions). Emails are stored lower-case.
- Campaign stash money uses value-based concurrency; characters use a version bumped by the domain.
- Token hashes are SHA-256 lower-case hex. Reminders are looked up by send time among unsent,
  not abandoned ones.

## Email and links

- Email text lives in `Resources/Strings.resx`; HTML structure stays in `Email/Templates`.
  SMTP certificate validation is never disabled; a private CA is trusted by installing it for the
  process (`SSL_CERT_FILE` or `SSL_CERT_DIR`). Revocation checks are off by default.
- `Smtp:Security` is `Auto` (465 implicit TLS, otherwise STARTTLS if offered), `None`, `StartTls` or
  `SslOnConnect`; the legacy `UseStartTls` flag makes `Auto` behave as `StartTls`.
- `SessionLinkTokens`: `{userId as 32 hex}.{base64url(HMAC-SHA256(Jwt:Secret, "{sessionId}:{userId}"))}`.
  It does not expire; it only allows seeing one session and answering attendance, and stops working
  when the user leaves the campaign or the session is deleted.
- `App:PublicUrl` is the origin of every emailed link: absolute http(s) URL without path.

## Files

- `DiskFileStorage` stores under `FileStorageOptions.RootPath` as `yyyy/MM/<id><ext>`; stored paths
  are relative and checked to stay inside the root. `SystemDocumentSeeder` registers the freely
  licensed system documents found at `<RootPath>/system/<FileName>`; idempotent, and a no-op without
  the file.
- Import limits come from the `Import` section (`Import__MaxCampaignArchiveMb` and related).
