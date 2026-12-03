# Change requests (features/change_requests)

- DMs see every request of the campaign and approve or reject it (a comment is optional on
  approval and required on rejection); players see their own and cancel the pending ones.
- A 409 on resolve means somebody else resolved it first: the list is reloaded as well as the
  error shown.
- The detail of a request depends on its type: a before/after table for sheet edits (the "before"
  column shows `—` when other fields have a snapshot and `?` when none has), a card for an item,
  the balance for money. The game system of the campaign describes its own types
  (`GameSystemUi.describeChangeRequest`); the core describes the rest.
