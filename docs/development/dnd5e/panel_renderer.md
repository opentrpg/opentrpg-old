# D&D 5e module: generic class panel renderer

Renderer in `characters/ui/combat/panel/`. The barbarian, fighter and monk are drawn from the
server data only; the other classes keep their Dart panel in `combat/panels/` until their rows
switch.

## Model
- The server resolves every row for the character (`combat.panels[]` = `{classIndex,
  subclassIndex?, level, rows[]}`, see "Class panels" in `docs/content-packs.md`). The app
  evaluates no formulas and resolves no level tables; it renders the rows it receives, in order.
  Hiding by level is the server's job. Absent values arrive as JSON `null` and read as missing.
- `PanelData` holds one entry. `PanelRow` is a sealed class with a `RowHeader` (`id`, `feature?`,
  `actionKind?`, `icon?`) and six kinds:
  - `CounterRow`: `uses` (`PanelUses`: `max`, `used`, `remaining`).
  - `PoolRow`: `uses`, `spend` (`SliderSpend`, or `FixedSpend` from a number or numeric string),
    `targets` (self/other).
  - `DieRow`: `die` (`d8`, or `2d6`), optional `bonus` (text, e.g. `3`), `crit`, optional `uses`.
  - `ActionRow`: `label`, `available`, `active`, `cost`, `effects`, optional `uses` (the server
    sends none for action rows).
  - `NoteRow`: `text`, optional `values` (name to resolved text).
  - `ListRow`: `source`, `filter?`, `items` (`{id, name, detail?}` resolved by the server).
- `PanelEffect` (`panel_effects.dart`) mirrors the resolved effect: `kind` (closed set), `expr`
  with `min`/`max`, `target`, `key`, `rounds`, `resource`, `amount`, slot fields.
- Icons: the contract names map to catalog icons in `panel_json.dart` (`rage` barbarian, `heal`
  heart, `fist` monk, `wind` fog, `star` sparkles, `music` bard, `paw` druid, the rest by name).
- Pack texts (`label`, `text`, values, item names) are shown as given. Button labels, "uses",
  "CR n" and "Level n" come from the catalog (`panel*` keys).

## Parser rule
Every JSON field name and kind string lives in `panel_json.dart` and `panel_effects.dart`.
`panel_json_reader.dart` only holds name-free typed readers and `PanelParseException`. Unknown row
kinds, effect kinds, icons, targets and list sources, and missing required fields, fail with the
path in the message; nothing falls back. A row takes its title from its `feature`; an `action` or
a `note` may omit it. An action takes its title from its `label`.

## Executor contract
Widgets never call per-class endpoints. Each tap goes through
`ClassActionRunner.runClassAction(classIndex, row, params)`, which maps to the single
`POST .../class-actions/run {classIndex, row, params}` with the contract params. Sent today: none
for actions, `end: true` for the End button of an active state, `{amount, target}` for pools
(`targetCharacterId` added by the host when the target is `other`) and `value` for actions with a
dice effect (`heal`/`roll` whose `min` differs from `max`): the host rolls the effect's `expr`
locally, records it in the dice history and sends the total. Actions whose effects need a slot
choice (`convert`, `recoverSlots`, `spendSlotForDice`, `spend` without `amount`) draw a disabled
button until a slot picker exists. Tests use a fake runner that records calls.

## Widget inputs
`PanelContext` carries `classIndex`, `canEdit`, the runner, `featureTitle` (feature index to
title), `listBuilder` and an optional `featureInfo` builder. It reads no providers.
`PanelView(rows:, panel:)` draws one widget per kind with keys `<row id>-<element>`: `-row`,
`-uses`, `-use`, `-end`, `-active`, `-slider`, `-amount`, `-use-self`, `-use-other`, `-die`, `-roll`,
`-text`, `-value-<name>`, `-item-<id>`.

## Host wiring (B2.A4b-1)
- `combat.panels[]` is parsed in `CombatSummary` (`models/combat_panels.dart`, `parsePanels` per
  element). A malformed element does not fail the sheet: it becomes a `PanelLoadError` for its
  class, shown as an error row in that class's group (no fallback to the Dart panel, so the server
  bug stays visible); the other panels still render. A non-list `panels` is one error with an empty
  class index.
- `ui/combat/panel_host/`: `ServerPanelGroup` builds the `PanelContext` (feature titles through
  `featureLabel`, info through `FeatureInfoButton`, `canEdit` from the combat view),
  `ControllerClassActionRunner` runs rows through `runCombat` and the controller's
  `runClassAction`, which posts `{classIndex, row, params}` to `class-actions/run` and applies the
  returned character like the other class actions.
- Pools with target `other` open the lay on hands target sheet in id mode and add
  `targetCharacterId` to the params.
- Lists: the renderer draws the server's `items` (name, with "CR n" for beasts and the spell level
  for the spellbook). The client-side sources (class feature list from the catalog, spellbook and
  wild shape widgets) are gone from the host. `rollTables` still opens the subclass tables
  (`PanelRollTables`) because the server sends no items for it yet.
- Temporary fallback: `class_panels.dart` draws the Dart panel only for classes without a server
  panel or error (`hasServerPanel`); it goes away with the Dart panels.
