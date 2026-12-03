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
- `adv` / `dis` exist only with a `DiceSyntax` that has advantage (the system's `diceSyntax`;
  D&D 5e: on a d20); without it they are not a valid part. The error and the note under the dice
  sheet segment come from the system, and the segment shows only when `supportsAdvantage`.
- `withAdvantage` turns the first plain one-die piece of the syntax's sides into `adv` / `dis`;
  `doubleDice` doubles every die (critical damage) and keeps constants and advantage rolls.

## Roll outcomes and kinds
- The kind of a roll is an opaque string (`plainRollKind` = `check` by default) that only the
  system interprets. `GameSystemUi.rollOutcome(result, kind:, criticalRange:)` gives the outcome
  (`key`, `tone`, `label`); without a kind it is the plain classification of the roll, used for
  the feed marker and the glitter. `rollBadges` are the lines (no tone) and chips (with tone)
  under the result.
- D&D 5e (`dice/d20_rolls.dart`): only attacks and death saves highlight a natural 20 or 1;
  `criticalRange` applies to attacks; the natural d20 exists only with exactly one d20 roll.

## History
- Local, in `shared_preferences`, newest first, at most `diceHistoryLimit` entries. A corrupt line
  is skipped and the rest stays.
- An entry stores no display text: its kind, the outcome key and tone for that kind, the system id
  and the badge lines without tone as data (`key` plus numbers, e.g. `natural: 7`). The tile
  renders them with that system's `rollBadgeLabel`, so they follow the current language. Rolls
  inside a campaign (an `ActivityScope`) use the campaign's system.
- `DiceController.record` also hands the roll to `diceThrowsProvider`, so every roll of the app is
  thrown across the screen.

## Activity protocol
- `rollAndShow` reports the roll to the campaign feed. Its `detail` is
  `total · [marker] · expression → breakdown`.
- The marker is the outcome key (D&D 5e: `critical`, `fumble`), protocol text stored in the roll
  detail. `RollDetail.parse` only takes it as a marker when it is one of the system's
  `rollOutcomes`, whose label is shown.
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
