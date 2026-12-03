# Server errors

- Use cases throw `AppException`, entities throw `DomainException`. `AppExceptionHandler` maps both
  to a ProblemDetails (RFC 9457) whose status follows the kind: validation/rule 400, unauthorized
  401, forbidden 403, not found 404, conflict 409, precondition failed (`If-Match`) 412, payload too
  large 413.
- `code` in the ProblemDetails is a stable machine-readable case id (e.g. `attunement-limit`), null
  for most errors. Validation errors carry field errors keyed by camelCase field name; with several
  fields the detail is the first message.
- A changed optimistic concurrency token (two purchases of the last unit) and a unique index
  violation (PostgreSQL 23505, or the SQLite equivalent in tests) both become 409: the client
  retries.
- A body that cannot be read (broken JSON, a list where an id goes) is a 400 ProblemDetails with
  a generic detail, never a 500: `AppExceptionHandler` also maps a 400 `BadHttpRequestException`
  (thrown by minimal API binding when `ThrowOnBadRequest` is on, as in Development; it wraps the
  `JsonException`). A bare `JsonException` stays a 500: it is a server-side failure. The rule covers
  every endpoint; none checks it alone.
- Messages are user-facing and localized (see `localization.md`).

## Request fields
- `EnumNames` parses enum names strictly: exact, case-sensitive names only; numbers and undefined
  values are rejected. Catalog queries parse leniently (case, spaces, hyphens, underscores).
- `Optional<T>` tells an absent field from an explicit value, `null` included. Declare it with
  `[JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingDefault)]` so an unset value is also left
  out when the request is serialized again (change request payloads). On the wire it is a plain
  nullable value.
- `ContentVisibility` (lore, maps, pins): everyone in the campaign, or DMs only (players get 404 or
  no event).
