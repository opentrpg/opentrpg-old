# Server hosting

Startup and middleware of `OpenTrpg.Core.Api` (`Program.cs`, `Hosting/`).

## Startup order
- `InitializeAsync` runs first: migrations (`Database:AutoMigrate`), the base pack of every game
  system (`Catalog:SeedOnStartup`, the SRD in D&D 5e).
- `UseForwardedHeaders` goes before everything else so logging sees the client's scheme and host.
- `UseAppLocalization` goes before the exception handler and the rate limiter, so their responses
  are already localized.
- `UseRateLimiter` sits after authentication (the hub limit is per user) and before authorization
  (anonymous attempts count per IP).
- `/health` is liveness (no checks); `/health/ready` checks PostgreSQL.
- `Program` is `public partial` so integration tests can host it with `WebApplicationFactory`.

## Logging
- Serilog writes compact JSON to the console outside Development, readable text in Development.
  The default console provider is removed so events are not printed twice; providers added later
  (tests) still receive them. `preserveStaticLogger` keeps one logger per host, so several hosts in
  one process (integration tests) do not silence each other.
- Default level: `Serilog:MinimumLevel:Default`, else `Logging:LogLevel:Default`, else Information.
  Category levels come from `Logging:LogLevel:<Category>`; `Serilog:MinimumLevel:Override` wins.
  Level names of both libraries are accepted; `None` maps to Fatal.
- Every event of a request carries `RequestId` and `TraceId`, to correlate it with the error body.
- Health probes log at Verbose; 5xx and exceptions at Error.
- `Logging:Http=true` logs every request and response with JSON bodies (64 KB max) for diagnosing
  the client. Headers are left out, so `Authorization` never reaches the logs.

## Network and limits
- Forwarded headers are accepted from any source: the API sits behind the operator's proxy. They
  only fix scheme, host and client address; link origins always come from `App:PublicUrl`.
- Rate limits (`RateLimits`), fixed windows without queue, rejected as 429 ProblemDetails with
  `Retry-After`:
  - `Hub`: hub connection attempts per user, or per IP when anonymous. Only new connections count
    (negotiate and the WebSocket/SSE connect); polls and sends of an established long-polling
    connection do not, or normal use would be throttled.
  - `Login`: per client IP.
  - `LoginAccount`: per normalized email (keys cut at 320 chars), applied after validation; it
    cannot be dodged by changing IP or forging forwarded headers.
- Upload limits of Kestrel and multipart follow `FileStorage:MaxUploadMegabytes` plus the
  multipart overhead.
- Data Protection keys persist next to the uploaded files so they survive container restarts.

## Compression
- `ResponseCompressionSetup` turns on response compression, HTTPS included: gzip only (level
  `Fastest`, no Brotli) and only `application/json` and `application/problem+json`. File downloads,
  pages, static files and the SignalR transports keep their own encoding; already compressed types
  are never touched.
- `UseResponseCompression` runs right after `UseForwardedHeaders`, so error ProblemDetails are
  compressed too and the HTTPS scheme is already resolved.
- Endpoints marked with `WithoutResponseCompression()` are never compressed, over HTTP or HTTPS
  (`AppResponseCompressionProvider` checks the endpoint metadata). Today that is the whole
  `/api/v1/auth` group: login and refresh return tokens and the rest takes secrets, and compressing
  a secret next to attacker-influenced input opens BREACH-style length leaks. A new route that
  returns a token or secret gets the same marker.

## Background work
- `ReminderDispatcher` wakes `ReminderProcessor` every `Reminders:PollSeconds` (off with
  `Reminders:Enabled=false`, as in tests). A failed tick is logged and the loop goes on.
- Open hub connections per user are capped by `Realtime:MaxConnectionsPerUser`; the tracker is also
  how removed members and deactivated users lose their connections.
- The replay ring keeps per campaign the last `Realtime:ReplayEvents` events (256) for at most
  `Realtime:ReplayMinutes` (60), in memory only: a restart empties it and clients refresh fully.
