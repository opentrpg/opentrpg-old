# D&D 5e module: session widgets

## Party roster (DM table)
- One row per active character: selection checkbox for the party actions, portrait in a resin
  ring, name and classes, a thin hit point bar and the hit points in tabular figures. Tapping
  the row opens the DM sheet.
- The bar paints current hit points in resin, or in `blood` at 25 % of the maximum or less
  (`HpBar.isLow`), then temporary hit points in the arcane colour over the missing track.
- The stats line wraps below the hit points when the row is too narrow (phones).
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
