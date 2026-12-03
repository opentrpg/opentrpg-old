# Dice

## Expressions
- `NdM` (N optional), `kh<n>` / `kl<n>` keep the highest / lowest n, `r<n>` rolls again, once,
  the dice that show n or less, `adv` / `dis` equal `2d20kh1` / `2d20kl1` (also as a suffix of a
  single d20). Pieces are joined with `+` or `-`; plain numbers are constants.
- Limits: 100 dice per piece, 1000 sides, 20 pieces, constants up to 100000.
- A sign before the first term is allowed; an empty term anywhere else (two signs in a row, a
  trailing sign) is an error.
- Parse errors are `FormatException`s whose message is already localized. The parser has no
  context, so it resolves the catalog with the device locale.
- `breakdown` renders `[4 3 (1)] + 2`: kept dice plain, dropped ones in parentheses, rerolled ones
  as `1>5`.
- `withAdvantage` turns the first plain `1d20` into `adv` / `dis`; `doubleDice` doubles every die
  (critical damage) and keeps constants and advantage rolls.

## What a natural 20 or 1 means (`RollKind`)
- Only attack rolls have critical hits and fumbles; only death saves turn a 20 into 1 hit point
  and a 1 into two failures. Checks (initiative, abilities, skills, saves) and damage have neither.
- `DiceResult.d20Value` exists only when the expression has exactly one d20 roll. A critical range
  below 20 (19-20) is passed as `criticalRange` to `rollAndShow` and `DiceResultView`.
- A natural 20 always flashes with glitter, whatever the kind.

## History
- Local, in `shared_preferences`, newest first, at most `diceHistoryLimit` entries. A corrupt line
  is skipped and the rest stays.
- Entries saved before the kind was stored are classified from their label prefix
  (`legacyAttackLabelPrefix`, `legacyDeathSaveLabelPrefix`); both are stored data, not UI text.
- `DiceController.record` also hands the roll to `diceThrowsProvider`, so every roll of the app is
  thrown across the screen.

## Activity protocol
- `rollAndShow` reports the roll to the campaign feed. Its `detail` is
  `total · [marker] · expression → breakdown`.
- The markers (`rollCriticalMarker`, `rollFumbleMarker` in `domain/roll_markers.dart`) are protocol
  text stored in the roll detail and parsed by `activity/roll_history.dart`. They are never
  localized and writer and parser share the constants.
- `onResult` runs as soon as the dice are thrown, before the sheet closes, so callers can react to
  a critical at once; the future completes when the sheet is dismissed.
- `RollInputButton` rolls next to a field where the player types a physical roll. `announce`
  shows the breakdown in a snackbar; it is off by default because the field already shows the
  total and the snackbar would cover the buttons at the bottom.

## 3D dice
- A throw is computed whole before it is drawn: the die comes from the viewer at the bottom of the
  screen, falls on the table, bounces off the edges (walls once it is inside) and rolls to a stop.
  Its turning is integrated backwards from the face it must show, so it rolls with its motion and
  still lands on the result. With reduced motion the dice appear at rest.
- Built-in dice: d4, d6, d8, d10, d12, d20; faces come from the convex hull of the corners.
  Opposite faces add up to sides + 1 (no opposite on a d4) and the order is fixed (top to bottom,
  then around) so values never move. A d100 is two dice: the tens die and a d10 for the units,
  where 10 reads 0. Light comes from the upper left; 6 and 9 are underlined from the d8 up.
- A d4 read at a corner, seen from that corner, shows only dark slopes, so it is tilted a little.
- `DiceThrowLayer` sits over the whole app, never takes a tap and is off with "Dice in 3D".

## Dice packs
- Dice made by someone else, loaded from a file the user picks and never shipped with the app (the
  license is the author's). A copy is kept in the app support folder.
- JSON: `name`, `credit`, `texture` (PNG or JPEG in base64) and `dice` keyed by sides, each with
  `positions` (x, y, z per vertex), `uvs` (u, v), `triangles` (three indices, counter-clockwise
  seen from outside) and `reads` (`value` and `direction` of the face that faces the viewer). The
  tens die of a d100 reads 0, 10 ... 90 under the key `100`, the units under `10`.
- Positions are centered and scaled so the farthest vertex is at 1. Built-in dice stand in for
  whatever the pack lacks. Errors are localized `FormatException`s and nothing changes then.
