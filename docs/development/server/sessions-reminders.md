# Sessions, reminders and settings

- Listing: ordered by start; by default only sessions that have not finished, `from` makes the lower bound explicit, `includePast` removes it. `To` is exclusive. Cancelled sessions in the journal are only visible to DMs; the journal is oldest first.
- Creating a session assigns `Number` = highest number + 1 in the same unit of work. On PostgreSQL two simultaneous creations can read the same maximum; the unique index (CampaignId, Number) rejects the second insert and the API answers 409 so the client retries (SQLite tests have no contention).
- Updating: absent fields unchanged; `durationMinutes`, `location` and `notes` accept explicit null; changing `startsAt` or `status` regenerates reminders. A blank summary removes it. Reminders are only shown to DMs.
- Changing campaign reminder offsets regenerates pending reminders of upcoming scheduled sessions.
- Emails: the link token authenticates a member on the public page and the public RSVP endpoint. Any token problem (missing, manipulated, other session, user no longer an active member) is 401 so nothing is revealed. Answering from the link keeps the comment written in the app. RSVPs of people who left the campaign are ignored.
- Notices: immediate email to members with notifications enabled; fails only if every delivery failed. `EmailFanOut` collects failures per recipient without stopping the others (cancellation is rethrown).

## Reminder processing

`ReminderProcessor` is called periodically by `ReminderDispatcher` and directly by tests. A reminder is due when pending, its send time has passed and, after a failure, five minutes have elapsed. It is emailed to every member with notifications enabled and marked sent. A thrown failure is recorded (`Attempts`, `LastError`) and the reminder is abandoned (`FailedAt`) at the third failure. Failures are per reminder: if only some recipients fail it counts as sent (failures are logged and kept in `LastError`), because retrying would email everyone else again; it fails only when no recipient received it.
