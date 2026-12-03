# Table (features/session)

- The table is the live side of a campaign: the DM table (`DmSessionPage`), the player view
  (`PlayerSessionPage`), the party stash, the DM rest/change approvals and the secret messages. The
  party panel itself belongs to the game system (`system.partyPanel`, `system.sessionCards`).
- Models are hand-written and tolerant: missing fields fall back to neutral values. The party seen by
  the DM is system specific (D&D 5e: `party_models.dart`).
- Controllers show errors with a retry button and never retry silently (`noSessionRetry`).
- Rest requests (`/campaigns/{id}/rest-requests`): resolving one reloads the list and refreshes the
  party, the sheet of its character and the changed-characters signal. The "pending approvals" count is
  the pending change requests plus the pending rest requests (0 while loading or on error).
- Stash (`/campaigns/{id}/stash`): adding, editing, removing and the gold are for DMs; taking and
  giving back are for any member with their own characters when the campaign allows it, and for DMs
  with any. Moving items or gold refreshes the inventory, the sheet (money) and the transactions of the
  characters involved; splitting the gold refreshes every character.
- Secret messages: the DM gets the ones sent, a player the ones received, newest first (page of 50).
  A failed refresh after sending keeps the previous list because the message was sent. Opening an unread
  message marks it as read (a failure only leaves it unread) and breaks its wax seal. The unread count
  is 0 for DMs.
- `describeTableError` shows the server's reason for a 400 or 409 when it sends one; 403 and 404 use the
  `sessionError*` texts. `runTableAction` is `runAction` with those texts. `pickCharacters` lets the DM
  choose several characters (all checked by default) or exactly one.
- DM table, top to bottom: pending approvals (only with something waiting; the first 3 rows, the rest
  unfold in place; approving a rest plays its celebration), the party panel, roll history, stash, shops
  with their open/closed switch and the next session. From 1200 dp it is two columns: what waits and the
  party on the left, the party actions and the rest on the right. The pending card is the only surface
  with a golden frame and title: the gold marks what waits for a decision (as do unread messages).
- Player view: finds the active character (a selector when there are several) next to the switch
  between combat and detail; it never links to the sheets of other players. While the game system has a
  page the player must complete (`pendingActionRoute`: level-up, replacement of unmet choices, spell
  preparation, dice rolls), it opens by itself and cannot be left; the character is reloaded after each
  one. A character that is down darkens the edges of the view. "Detail" is the sheet tabs with a first
  session tab holding the system cards, the open shops, the stash and the messages inbox.
