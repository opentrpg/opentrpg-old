# D&D 5e module: session widgets

## Party roster (DM table)
- One row per active character: selection checkbox for the party actions, portrait in a resin
  ring, name and classes, a thin hit point bar and the hit points in tabular figures. Tapping
  the row opens the DM sheet.
- The bar paints current hit points in resin, or in `blood` at 25 % of the maximum or less
  (`HpBar.isLow`), then temporary hit points in the arcane colour over the missing track.
- The stats line wraps below the hit points when the row is too narrow (phones).
- Player characters come first. NPCs (no owner) stay behind the "NPCs (n)" link at the right of
  the header, which opens them in a second roster below; their rows select like any other.
- Reserved gold: inspiration is the player's resource of the turn (`GoldReason.turn`); a rest
  asked for waits for the DM (`GoldReason.pending`).

## DM sheet
- Bottom sheet with quick damage and healing, temporary and maximum hit points, conditions,
  the owning player and a link to the full sheet. Hit point and condition changes go through
  `party/adjust`.
- Damage to a concentrating character then asks for the Constitution save
  (`resolveDamageOutcome`).
- Exhaustion is not offered in the condition picker: it has levels, the full sheet handles it.
- "View full sheet" opens a new tab on the desktop shell and pushes the page on a phone; the
  host and router are resolved before the sheet closes, since its context goes with it.

## Player combat items
- The combat view of "My session" lists the inventory items that matter in a fight
  (`isCombatUsable`: weapons, shields, armor, consumables, items with charges or attack and
  damage bonuses) with a "Use" button for the ones that can be spent.

## DM party panel
- "Party" lists the roster; "Party actions" holds forced rests, level grants, secret messages,
  the fight screen and dice. Rests, levels and messages apply to the characters selected in the
  roster, or to every player character when none is selected (the server skips NPCs then, and
  the confirmation names "all player characters (n)"); an NPC is reached only by selecting it.
  The selection clears after a rest or a grant.
- Secret messages only offer player characters: the server rejects an NPC without a player, so
  a selected NPC is left out of the recipients.
- With a `PartyColumnsBuilder` (desktop table) the roster and the actions go to two columns and
  keep sharing the selection.
- The fight opens on the map table with the last map shown, or on the encounter page when the
  campaign has no maps. The button shows only from 840 dp wide: the fight needs room for the
  initiative and a sheet side by side.
- Action grid: every box has the same width and height whatever its label; one row when each box
  gets 140 dp, three columns from 600 dp (a desktop column), two on a phone. Labels shrink
  instead of overflowing.
- A level grant is chosen by each player from their session; a pending level does not stack.

## Party data
- `PartyController` reloads when the campaign's characters change (realtime events, resolved
  rest requests); every mutation rethrows errors for the UI and refreshes the sheets it touched.
  Errors are not retried silently: the UI shows a retry button.
- Endpoints under `/api/v1/systems/dnd5e/campaigns/{id}/party` (DM at least): list, `rest`,
  `new-day` (recovers `Dawn` and `Day` resources; event `party.newDay` reloads the sheets),
  `grant-level` (POST grants, DELETE withdraws a level not taken yet), `level-grants` (the delivery
  state of the granted levels, `levelGrantsProvider`, reloaded by `levelUp.granted`,
  `levelUp.seen`, `levelUp.completed`, a grant or revoke from this device and a sync gap; it feeds
  the DM's "Sent to the table") and `adjust`.
- `adjust` takes several characters at once; a negative `hitPointsDelta` is damage (temporary
  hit points first), a positive one healing; `temporaryHitPoints` replaces them;
  `hitPointsMax` 0 removes the override. The result carries each damage outcome for
  concentration.
- Party parsers are tolerant: missing fields fall back to neutral values. `ownerUserId` is null
  for NPCs.

## Campaign rules
- `/systems/dnd5e/campaigns/{id}/rules`: the Owner or a DM allows a starter feat at creation;
  the wizard offers the step only when some enabled content pack brings starter feats. The rules
  reload when the campaign's packs change.
- The switch shows under the content packs only while a pack brings starter feats, and nothing
  while loading or when the rules cannot be read.

## Player session
- A level granted by the DM is a "To do" entry ("Level up to N", with the wizard's step when it was
  started); nothing opens by itself.
- "Combat" of "My session" is the combat view of the player's own character; rests live in the
  "Session" sub-tab.
- While the character is in a fight without initiative, that view starts with a card to type
  the total (d20 plus the bonus it shows, -20 to 99). It never opens a screen or plays a sound by
  itself, and it leaves as soon as the initiative is set, by the player or by the DM.
