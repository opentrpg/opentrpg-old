# D&D 5e module: combat class panels

## Structure
- `ClassPanelSpec` gives a class three row builders for the combat view: `actions` ("Acciones",
  what it does on its turn), `more` ("Más", what it only needs to remember) and `spells`
  ("Conjuros", only the wizard's spellbook). Limited uses of the class are listed with the other
  resources ("Recursos"). A builder runs inside a widget's build, so `ref.watch` works there; an
  empty list hides the class on that tab.
- `ClassPanelContext` carries the character, the server's panel data (or an empty one built from
  the class level), `canEdit` and `isDm` (a DM or the Owner may also restore automatic resources).
- Rows that need text are built inside `PanelText`, which hands them the localizations of the
  context; the builders themselves have no `BuildContext`.
- `panel_support.dart` only re-exports the support files: data helpers (`panelInt`, `panelMap`,
  `panelUses`, `findResource`, `remainingOf`), resource spending, the shared rows and `PanelFact`
  / `FeatureReminder`.

## Shared rows
- `ClassResourceCountRow`: a resource shown as a count ("4 / 5", key `<prefix>-uses`). Below
  `minLevel` it says when the feature is gained (`<prefix>-locked`); without the resource it says
  so (`<prefix>-unavailable`). The use pips live in "Recursos".
- `ClassResourceActionRow`: a feature that spends one use of the resource found by `resourceKey`.
  `onUse` replaces the plain spend (Second Wind also heals, Wild Shape switches the local form).
  The button stays disabled without the resource; `actionKind` shows what the feature costs on the
  turn as the SRD says (null when it is not an action of its own).
- Resources with `max >= unlimitedUses` (999, rage at level 20) never run out and show an
  infinity sign.
- `spendClassResource` warns instead of calling the server when too few uses are left.
  `restoreClassResource` never goes above the maximum.

## Class notes
- Barbarian: rage and reckless attack are local switches (`rageControllerProvider`,
  `recklessControllerProvider`) that burn with a `FlameBorder`. Ending a round of rage also ends
  reckless attack, which only lasts until the barbarian's next turn.
- Bard: the inspiration die comes with the resource; older servers do not send it, so it falls
  back to the die by level.
- Cleric: Divine Intervention rolls 1d100 and succeeds on the class level or less.
- Druid: Wild Shape limits by level (`wildShapeRules`): challenge rating 1/4 at level 2, 1/2 at 4
  and 1 at 8; no flying below 8 and no swimming below 4. Circle of the Moon (subclass index
  mentions "moon", it comes from a content pack) raises it to CR 1 from level 2 and level / 3 from
  level 6. Natural Recovery only appears when the server sends its data (Circle of the Land) and
  reuses the Arcane Recovery dialog.
- Monk: the three basic ki actions spend one point and are bonus actions.
- Paladin: Divine Smite damage (`smiteDamage`) takes the server's dice for the slot (at most 5d8),
  adds 1d8 against undead and fiends (at most 6d8) and doubles on a critical hit; a base that is
  not "Nd8" is kept. A golden `RadialFlash` plays on every smite the server accepts.
- Ranger: Hunter's Mark sets the concentration; its slot is spent from "Conjuros".
- Sorcerer: Flexible Casting turns a slot into points (spend slot, restore points) and points
  into a slot (spend points, restore slot) up to level 5 (`sorcerySlotCost`).
- Warlock: invocations are the class features of the catalog whose index contains "invocation".
- Wizard: Arcane Recovery picks slots whose levels add up to at most half the wizard level, none
  above level 5.

## Critical damage
- `CriticalDamageRoll` shows a roll button and a "Crítico" chip; with the chip on, the dice of the
  expression are doubled and modifiers are kept (`criticalDamage`). Keys: `<prefix>-roll` and
  `<prefix>-critical`.
