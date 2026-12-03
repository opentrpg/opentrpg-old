# D&D 5e module: generic class panel renderer

Every class panel in the combat view is drawn from the server data by the renderer in
`characters/ui/combat/panel/`; the host in `panel_host/` wires it to the sheet. There are no
per-class Dart panels and no Dart rule tables for classes: a pack class declares its `panel` rows
(see "Class panels" in `docs/content-packs.md`) and needs no app code.

## Model
- The server resolves every row for the character (`combat.panels[]` = `{classIndex,
  subclassIndex?, level, rows[]}`). The app evaluates no formulas and resolves no level tables; it
  renders the rows it receives, in order. Hiding by level is the server's job. Absent values arrive
  as JSON `null` and read as missing.
- `PanelData` holds one entry. `PanelRow` is a sealed class with a `RowHeader` (`id`, `feature?`,
  `actionKind?`, `icon?`, `resource?`) and six kinds:
  - `CounterRow`: `uses` (`PanelUses`: `max`, `used`, `remaining`).
  - `PoolRow`: `uses`, `spend` (`SliderSpend`, or `FixedSpend`), `targets` (self/other).
  - `DieRow`: `die` (`d8` is one die, `2d6` is rolled as written), optional `bonus`, `crit`,
    optional `uses`. The row only rolls locally; the server has no endpoint for it.
  - `ActionRow`: `label`, `available`, `active`, `cost`, `effects`, optional `uses`.
  - `NoteRow`: `text`, optional `values` (name to resolved text).
  - `ListRow`: `source`, `filter?`, `values?`, `items` (`{id, name, detail?}` resolved by the
    server).
- `PanelEffect` (`panel_effects.dart`) mirrors the resolved effect (closed set of kinds).
- Icons: the contract names map to catalog icons in `panel_json.dart`.
- Pack texts (`label`, `text`, values, item names) are shown as given, values as
  `<name>: <value>`. Button labels, "uses", "CR n" and "Level n" come from the catalog (`panel*`).

## Parser rule
Every JSON field name and kind string lives in `panel_json.dart` and `panel_effects.dart`.
`panel_json_reader.dart` only holds name-free typed readers and `PanelParseException`. Unknown
kinds, icons, targets and sources, and missing required fields, fail with the path in the message;
nothing falls back. A row takes its title from its `feature`; an `action` or a `note` may omit it.

## Executor contract
Widgets never call per-class endpoints. Each tap goes through
`ClassActionRunner.runClassAction(classIndex, row, params)`, which maps to the single
`POST .../characters/{id}/class-actions {classIndex, row, params}` and returns `{character,
results}`. After a run the host applies the character and shows the `text` (or "Success."/
"Failure.") of every result except `state`, `concentrate` and `heal`, whose `text` is an
identifier, not a message.

`panel_choice.dart` gathers what the row's effects ask from the player before the single call:
- `spendSlotForDice`: `slot_dice_dialog.dart` (slot, Critical, `bonusVs`) sends `{slotLevel}` and
  rolls `baseDice + dicePerLevel x (level - 1)` capped by `cap`.
- `recoverSlots`: `ArcaneRecoveryDialog` (slots up to `maxSlotLevel`, sum within `budget`) sends
  `{slotLevels}`; wizard, druid and the recovery reminder share it.
- `convert`: `convert_dialog.dart` lists the levels of the effect's `table`, enabled by the slots
  of the sheet and the resource counter row (`PanelContext.uses`, by the row `resource`): slot to
  points needs an unspent slot and room for the points; points to slot needs a spent slot and
  enough points. Sends `{slotLevel}`.
- `concentrate`: asks to replace the current concentration (`confirmConcentration`) and sends
  no params.
- `spend` without `amount`: a number prompt, sends `{amount}`.
- Sent besides: `end: true` (End button), `{amount, target[, targetCharacterId]}` for pools, and
  `value` for `heal`/`roll` effects with dice (rolled locally and kept in the dice history).

## Widget inputs
`PanelContext` carries `classIndex`, `canEdit`, the runner, `featureTitle`, `listBuilder` (the
`rollTables` source, see below), `featureInfo`, `slots`, `uses`, `openItem` and
`confirmConcentration`. It reads no providers. `PanelView(rows:, panel:)` draws one widget per kind
with keys `<row id>-<element>`: `-row`, `-uses`, `-use`, `-end`, `-active`, `-slider`, `-amount`,
`-use-self`, `-use-other`, `-die`, `-roll`, `-critical`, `-text`, `-value-<name>`, `-item-<id>`.

## Host (`panel_host/`)
- `combat.panels[]` is parsed in `CombatSummary` (`models/combat_panels.dart`). A malformed element
  becomes a `PanelLoadError` for its class, shown as an error row in that class's group
  (`class-panel-error-<class>`); the other panels still render. A class without a panel and
  without an error draws nothing.
- `ServerPanelGroup` builds the `PanelContext` (feature titles through `featureLabel`, info through
  `FeatureInfoButton`). `ControllerClassActionRunner` runs rows through `runCombat`.
- Items open the beast sheet (`beasts`) or the spell detail (`spellbook`); option items
  (`classFeatures`) have no detail page because the item id is an option index.
- `rollTables` lists still use the client roll tables (`PanelRollTables`): the server sends no
  items for them yet.
- `critical_damage_roll.dart` (die rows with `crit`) and `lay_on_hands_target_sheet.dart` are the
  generic pieces kept from the old panels.
