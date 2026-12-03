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
- The stash items (`StashItemsList`) have one chip per category when there are two or more, and a
  search on name, category and notes from `StashItemsList.searchFrom` items.
- Secret messages: the DM gets the ones sent, a player the ones received, newest first (page of 50).
  A failed refresh after sending keeps the previous list because the message was sent. Opening an unread
  message marks it as read (a failure only leaves it unread) and breaks its wax seal. The unread count
  is 0 for DMs.
- The inbox (`MessagesList`) shows the unread messages first ("Unread · n"), then the read ones, each
  newest first. Chips: "Unread" while there is one, and one per character when the messages are for
  more than one (a player with several characters, a DM who wrote to many). The search field shows from
  `MessagesList.searchFrom` messages and reads character, sender and body.
- `describeTableError` shows the server's reason for a 400 or 409 when it sends one; 403 and 404 use the
  `sessionError*` texts. `runTableAction` is `runAction` with those texts. `pickCharacters` lets the DM
  choose several characters (all checked by default) or exactly one.
- Every character picker shows class and level with the name: under it in a list (stash, secret
  messages, adding to a fight; the shop's buyer shows the roster line), after it in a drop-down
  (the player's active character).
  `TableCharacter.detail` carries it for the table; `GameSystemUi.characterClassLevel` gives it for
  a `CharacterSummary`; `characterOptionLabel` joins name and detail.
- DM table, top to bottom: pending approvals (only with something waiting; the first 3 rows, the rest
  unfold in place; approving a rest plays its celebration), the party panel, "Sent to the table", roll
  history, stash, shops with their open/closed switch and the next session. From 1200 dp it is two columns: what waits and the
  party on the left, the party actions and the rest on the right. The pending card is the only surface
  with a golden frame and title on the DM table: the gold marks what waits for a decision (as do
  unread messages and the player's "To do" tray).
- "Sent to the table" (`DmSentCard`, `tableDeliveriesProvider`): the last 10 things the DM sent,
  newest first, one line each, "<what> → <character>" over "Sent 11:03 · Seen 11:03 · Completed
  11:04" (a secret message says "Read"; today shows the time only, older days the date too, in the
  device's local time). Core adds the DM's sent secret messages (`messagesControllerProvider`, read
  state from `readAt`) and the system adds its own (`GameSystemUi.tableDeliveries`, a
  `TableDelivery` per line; D&D 5e gives the granted levels). It updates live: `message.read`
  reloads the messages and the system's events reload its part. The envelope icon is `arcane`,
  everything else muted; no gold, nothing here waits for the DM.
- Player view: finds the active character (a selector when there are several, which remembers the
  campaign's last character) next to the switch
  between combat and detail; it never links to the sheets of other players. Nothing opens by itself:
  what waits for the player is listed in "To do" (below). A character that is down darkens the edges of the view. "Detail" is the sheet tabs with a first
  session tab holding the system cards, the open shops, the stash and the messages inbox.

## To do
- The game system lists what waits per character (`GameSystemUi.pendingItems(ref, character)` returns
  `PendingItem`s: stable `key`, `kind`, icon, title, character, optional `detail` or `step`/`steps`, and a
  `route` or an `open` callback). The core adds one entry per unread secret message (it opens the message
  in place and marking it read removes it). New kinds (events such as a rest or a new day) are more items
  of the same list.
- `campaignTodoItemsProvider` gathers the items of every active character of the user in the campaign
  (cached character details and the messages list); `complete` is false while one of them is loading.
- The tray (`TodoTray`) sits at the top of "My session" under the character selector: one row per item
  with the character and the progress, and "Open", which pushes the route (only on the user's tap) and
  reloads the character on return. It is hidden when empty and folds; the fold state is a device
  preference (`todoFolded`). A row leaves when the system stops listing it.
- Badges: the "My session" tab and the campaign card on the home list count items not opened yet.
  "Open" marks an item seen in a device preference per campaign (`todoSeen:<campaignId>`); seen keys of
  items that are gone are dropped once the list is complete, so an item that comes back counts again.
- The alert rows that leave something to do use these kinds: a party rest or an approved rest with
  hit dice to roll is the 5e rest rolls item, a new day with spells to prepare is the prepare spells
  item ([alerts](alerts.md)).
- Realtime notices with an action ("View") are not persistent snack bars: they leave after the usual
  duration (a persistent one stayed on screen after its matter was resolved).

