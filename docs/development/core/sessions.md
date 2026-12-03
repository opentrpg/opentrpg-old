# Sessions (features/sessions)

- Endpoints: `/campaigns/{id}/sessions`, `/campaigns/{id}/journal`, `/sessions/{id}`, `/me/sessions`.
  Parsers are tolerant: missing optional fields fall back to empty values. Reminders are only
  present for DMs.
- Times: `startsAt` is the UTC instant, `startsAtLocal` the ISO text with the campaign offset.
  `localStart` reads the wall-clock fields of `startsAtLocal` (ignoring the offset) and falls back
  to the device time when it does not parse. The form takes date and time as on the clocks of the
  campaign zone and sends a UTC instant (`zonedToUtc`; a time skipped by a clock change moves
  forward). Dates are formatted with the date symbols of the device language (`es` for Spanish, `en`
  otherwise).
- A session without duration is assumed to last `assumedSessionMinutes` (240), mirroring
  `GameSession.AssumedDurationMinutes` on the server; `hasEnded` and the upcoming/past split use it.
- A session tile shows the attendance counters and "your answer" only until the session has ended
  (list and calendar alike); the session page keeps them.
- "Start session" (DM menu, scheduled sessions without `startedAt`) posts `/sessions/{id}/start`. The
  server sets `startedAt` and, only on the first start, asks the campaign's system to recover the
  active characters' `Session` resources (`IPartySystem.RechargeAsync`); a second start changes
  nothing and a cancelled session answers 409.
- `SessionPatch` sends only the fields that are set. `Clearable` tells an explicit `null` (clears the
  field on the server) from an absent field (leaves it unchanged).
- Controllers never retry silently: errors show a retry button. Every mutation of `SessionController`
  stores the server answer and invalidates the campaign list, the journal and `mySessions`.
  `sessionsClockProvider` is the clock of the tab; tests replace it.
- A 400 shows the ProblemDetails `detail` when the server sends one; other statuses use the
  `sessionsError*` texts through `describeSessionError`.
- Journal: all the pages (100 rows) are fetched so the search runs locally on title, summary and
  "session N". The server only returns sessions with a summary; a DM also sees the sessions that
  already started (or are done) and miss one, so they can write it. Cancelled sessions without a
  summary never appear.
- Journal list: newest first, each entry folded to one line (number, title, date) until tapped; the
  status, summary and the DM's edit button are inside. The search folds case and accents. "Go to
  session" (shown with two or more entries) asks for a number, clears a search that hides it, unfolds
  the entry and scrolls to it; an unknown number shows a message. The list is a plain scroll view so
  every entry exists to scroll to.
- Colours: yes is moss, no is the error colour, maybe is arcane blue (the gold is reserved for a
  turn or a decision that waits). The badge is hidden for scheduled sessions, uses the error container
  for cancelled ones and a neutral raised-surface tone for done ones.
- Calendar settings dialog: common IANA zones plus a free field, reminder offsets in hours or minutes
  (at most 10, at most 30 days, no duplicates). Pops `CalendarSettings` or null.
- `NextSessionCard` shows the soonest upcoming session of any campaign. The cached list can be stale,
  so it skips sessions already ended on the local clock and, once the campaigns list is loaded,
  sessions of campaigns that are gone. The action is "open the table" for a DM and the active
  character (else the first, else the campaign) for a player. It stays hidden on errors.
- Enum labels are methods that take the localizations (`status.label(strings)`); formatters
  (`formatMinutes`, `formatOffsetBefore`, `sessionHeading`) take them optionally and fall back to the
  device language.
- A time zone is never shown as its raw identifier: `timeZoneName` keeps the city ("Buenos Aires") and
  `timeZoneLabel` adds the current UTC offset ("Madrid (UTC+1)"), in the campaign settings, the calendar hint,
  the session header and form, and the time zone picker.
