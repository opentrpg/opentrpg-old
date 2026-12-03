# D&D 5e module: combat view

## Layout
- `CombatView` is the combat screen of a character: the status header (`CombatStatusHeader`) over
  one row of tabs that scrolls sideways, the last tab chosen remembered per character in the local
  preferences (a convenience: without storage it is not kept).
- Tabs (`CombatSection`, keyed `combat-tab-<section>`): Actions (the class panels first, since
  what the class spends goes on top, then the entity's group, attacks and castable spells), Spells (slots, spells by level, class rows, "Prepare spells"), Resources (every limited
  use), Status (conditions, the six stats, inspiration), More (companions,
  consumables or combat items, class reminders, rests). A section with nothing to show loses its tab
  (`combatSectionsOf`).
- Portrait: header and tabs never scroll. On a short screen (`isShortScreen`) only the tabs stay
  pinned; the header scrolls away and snaps back (`FixedExtentHeader`, `MeasuredBox`). From
  `wideCombatWidth` the view has two columns: hit points and states fixed on the left
  (`sideColumnWidth`), tabs on the right. `CombatWide` tells the rows below which layout is in use.
- The state lives in mixins on the state class: `CombatViewSelection` (tab and header height),
  `CombatSectionChildren`, `CombatWideLayout`, `CombatNarrowLayout`.
- `canEdit` false disables every control that writes. `isDm` (a DM or the Owner) rests the
  character directly and may restore automatic resources. `inSession` is the player's own view of
  "My session": the granted level on top, combat items instead of quick consumables, no rests, and
  a dark vignette at 0 hit points.

## Shared pieces
- `CombatActionRow`: icon, name with its action cost chip and spend, a subtitle clamped to three
  lines with "View more" (`ClampedDescription`, `showRulesTextSheet`), info button and the main
  action. With large text or a narrow row the action moves to the wrap of extra buttons.
- `CombatGroup` is a titled card of rows; `CombatCard` a titled card with an optional feature info
  button; `PipRow` the tappable `UseMarkers` of slots and uses (spell slots in `arcane`), with a
  48 dp target.
- `runCombat` runs an action with the combat error texts (`describeCombatError`: network failures
  say nothing changed, a 400 shows the server's reason). Without a context the texts come from the
  device locale. `promptNumber` asks for a whole number.
- Rage, Wild Shape and Reckless Attack are server states of the class panel; the attack rows only
  draw what the server sends (a state's modifiers arrive in the attack bonus, damage and breakdown).
- Target-roll triggers (`sheet.triggers`, `TriggerChips`): a chip with the server's `whenText` (the
  source in the tooltip) on every attack row for triggers against `Weapon`/`Any`, and on spell rows
  with a save for `Save` triggers against `Spell`/`Any`. "Roll dice again" rolls only the dice of the
  row's damage (`damageDiceOnly`), "Roll extra" rolls the evaluated `dice`; `AutoFail` and
  `AutoSucceed` are plain text. Nothing is applied: the target's roll is never recorded.

## Hit points and states
- `HpStrip`: large tabular figures (" / max" edits the maximum as the `hitPointsMax` override,
  merged with the other overrides; a player's edit of an active character goes to the DM), the
  temporary hit points on the same line, then the `HpMeter` (`HpBar`). The current figure is a
  `BigNumber`. The band shakes with blood when hit points go down and pulses in moss when they go
  up. With `solid` (wide layout) damage, amount and healing are a compact block of solid buttons
  under the bar. In the narrow layout (phones) one "± HP" button sits beside the bar and opens
  `HpAdjustSheet`: a signed amount (`−7` damages, `+5` heals, Apply or Enter) and Damage, Heal and
  Temporary buttons that use the amount's size (1 when empty); the sheet keeps the dice button's
  clearance at the bottom.
- Damage goes through the server, which says what it meant for the concentration. Healing from 0
  clears the death saves. At 0 hit points `DeathSavesStrip` replaces the bar (success markers over
  as many failure markers as the sheet's `deathSaveFailuresToDie`, `UseMarkers(tally: true)`) and
  `DeathSaveBanner` asks for the save. A roll of 10 or more is a success, a 1 two failures and a 20
  brings the character back with 1 hit point.
- Reaching `deathSaveFailuresToDie` failures marks the character dead (`isDead`, stored by the
  server). A dead character takes no more death save marks nor hit points: the server refuses them,
  healing, rests and level ups leave it at 0, and the sheet hides the strip, the roll and the
  healing controls behind `DeadNotice`. Only the DM or Owner returns it to life
  (`POST .../revive`: 1 hit point, death saves cleared), from `DeadNotice` on the sheet or in the
  DM table's character sheet; the party row reads "Dead".
- `combatStatesOf` joins the concentration (as a spell or as the plain condition), the conditions
  and the exhaustion with its level. `StatesSummary` shows them on one line, `ConditionsPanel` as
  chips in the Status tab; removing the concentration chip ends the spell. `showConditionPicker`
  offers the catalog conditions not taken yet, one entry per index, with their rules.

## Undo
- `runUndoableCombat` shows for five seconds what a change did, with an Undo action that puts the
  previous state back with a single write (`planUndo`). Only what the change touched goes back; if
  something it touched changed again since (by this device or another one) the plan is a conflict
  and nothing is written. Every message undoes only its own change. The texts come from the
  localizations (`combat_undo_messages.dart`).

## Concentration
- `resolveDamageOutcome` handles a damage on a concentrating character: with a Constitution save
  to make it asks whether it was passed, "Roll save" rolls d20 plus the bonus against the DC, and a
  fail ends the concentration through the server; when the concentration ended by itself it only
  warns. `confirmReplaceConcentration` asks before concentrating on a second spell.

## Spells
- `SpellRow` casts through the server, which decides the cost: a use of the spell's own resource
  (`<classIndex>.<spellIndex>`), the hit points of a class that casts with them, a slot of the
  chosen level, or nothing for a ritual. A concentration spell then becomes the concentration.
  Rituals are the only way for a class without slots or a class that does not cast.
- The row is built from mixins: `SpellRowData` (cost, level, casting), `SpellRowRolls`,
  `SpellRowCasting`, `SpellRowFacts` (attack, save DC, damage, healing, each with its breakdown).
  Cantrips use their own DC and attack bonus when a feature changes them.
- A cast that spends a slot or pact slot keeps the spent level in the row (`spentSlotLevel`) and shows
  `SlotTriggerPrompt` for the sheet triggers whose event is `slotSpent` and whose `minSlotLevel` it reaches:
  the trigger source as title, a roll button per `RollTable` effect with `expr` (a total that meets the
  compare opens the table), a button that opens the table (fetched with `rollTablesProvider(null)` and
  matched by key) and a restore button per `RestoreResource` effect the character holds.

## Resources and rests
- `ResourceRow`: pips up to `maxPipResource`, a pool meter (`AmountMeter`) above it. A tap spends,
  a long press restores when allowed (`canRestoreResource`: automatic class resources only come back with rests
  or by the DM, except those whose pack resource has `playerRestore`). The origin button opens the feature,
  the spell or the text of the trait (never the whole race).
- A resource a class panel block spends (`panelOwnedResources`: the `cost` of a row with effects,
  a state or a target, and the resource of a `pool` row) is spent only from the panel, so its
  effects run: its `ResourceRow` keeps the uses and the restore but no spend control, and says
  "Spent from the class panel".
- Slot rows: a tap spends a slot, a long press or right click restores one; the pact slots go
  last (level 0 in the endpoints).
- `RestSection`: the DM rests the character directly; a player asks the DM, choosing the hit dice
  with the expected healing, and waits with a cancel button. When the character refreshes without
  the pending request and with other hit points, hit dice or exhaustion, the rest was approved and
  the campfire or the moon plays. `SlotRecovery` offers Arcane or Natural Recovery after an
  approved short rest.

## Companions
- `CompanionSection` shows the statblock of each companion with hit point controls, AC, saves,
  skills and attack rolls, every value with its breakdown, or the picker while none is chosen. The
  picker is filtered by the feature (challenge rating, size) or by its closed list of creatures
  (which may hold companion-only creatures the compendium hides), and disables the ones over the
  budget left; it also asks the feature's ability choice, the archetype and, in `Roll` mode, the
  rolled total of the hit dice. A player changing the creature, ability or archetype of an active
  character sends it to the DM. The card asks the new dice roll when `hitDice.pending` and offers
  the improvements dialog while `improvements.used` is below `earned`.
- `CompanionOrders` shows, once for the group, the declared turn, command cost and spell channel,
  the behaviour text while `withoutOrders.active`, and the counters shared per round with a spend
  button. The counters are the owner's resources (`sharedPerRound[].resourceId`): uses come from
  the resource list, so the resources section and the companion block stay in step.
- `SpellChannelToggle` adds a "Through <companion>" chip per companion to the owner's spell rows
  while the feature has `spellChannel`; with `excludeTouch` it is left out of spells whose range
  starts with "Touch". It only marks the spell; nothing is computed from it.

- Counters (`counter_row.dart`) sit above the resources: value over the maximum, a bar with a mark
  per threshold (`AmountMeter` with `marks:`), the active row labels and the reset rule; +/− and
  the set dialog send `PUT …/counters/{key}`. After a damage roll the attack row offers "Add to <counter>" when some
  counter counts damage dealt, and the HP block shows a "Prevented" field only when one counts
  damage prevented (`counter_events.dart`, both `POST …/counters/events`). Damage taken is counted
  by the server. The panel `counter` effect is the panel renderer's.
- Counter actions (`counter_actions.dart`) are buttons under their counter: name, timing label and
  uses left. A tap rolls `expr` locally when it has dice, sends the total as `value` to
  `POST …/counter-actions/{key}` (like the panel `counter` effect) and shows the result.

## Texts
- Everything the user reads is in `dnd5e_en.arb` / `dnd5e_es.arb`, keys grouped per screen
  (`combatView*`, `vitals*`, `resources*`, `spells*`, `attacks*`, `rest*`, `companion*`,
  `concentration*`, `conditionPicker*`, `slotTrigger*`, `recovery*`, `counter*`).
