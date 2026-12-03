# D&D 5e module: generic class panel renderer

Every class panel in the combat view is drawn from the server data by the renderer in
`characters/ui/combat/panel/`; the host in `panel_host/` wires it to the sheet. There are no
per-class Dart panels and no Dart rule tables for classes: a pack class declares its `panel` rows
(see "Class panels" in `docs/content-packs.md`) and needs no app code.

## Model
- The server resolves every row for the character (`combat.panels[]` = `{classIndex,
  subclassIndex?, level, rows[]}`). The app evaluates no formulas and resolves no level tables; it
  renders the rows it receives, in order (the server already sorts them in turn order). Hiding by level is
  the server's job. Absent values arrive
  as JSON `null` and read as missing.
- `PanelData` holds one entry. `PanelRow` is a sealed class with a `RowHeader` (`id`, `feature?`,
  `actionKind?`, `icon?`, `resource?`) and eleven kinds (`panel_rows.dart`, the eight blocks of the format in its
  part `panel_block_rows.dart`):
  - `CounterRow`: `uses` (`PanelUses`: `max`, `used`, `remaining`); − runs the row (one use), + restores one
    through the host when the player may.
  - `BoxesRow`: `uses`, `label?`, `die?`, `effects`. Up to 8 uses it draws one box per use (`PipRow`); a tap runs
    the row (one use plus its effects, with the choices of `panel_choice.dart`), a long press restores one. Above
    8 it draws as a counter.
  - `StateRow`: `label`, `available`, `active`, `effects` (its `state` effect: `modifiers`, `rounds`, `endsOn`),
    `costUses`. Off: a button with the label; on: `PanelStripe` (gold, `GoldReason.active`) and End.
  - `TargetRow`: `label`, `available`, `active`, `targetName`, `effects` (a `concentrate` effect when the target
    needs a spell). Choose target confirms the concentration, asks who (`PanelContext.pickTarget`) and sends
    `{name}`; on: `PanelStripe` (arcane), the name, the spell's critical roll and Remove (`end: true`).
  - `StoredRollsRow`: `rolls`, `pending`, `die?`, `uses?`. Each roll is a button that sends `{value}`; pending
    rolls point to the To do tray.
  - `HitPointCastRow`: `levels` (`CastLevel`: `level`, `hitPoints`), `fromLevel?`, `uses?`. One `blood` button per
    level ("Level 2", "−10 HP"), enabled with a use left and more hit points than the cost; it opens
    `CastConfirmSheet` (an optional prepared spell of that level, "HP 31 → 21 · uses 4 → 3", Cast) and sends
    `{slotLevel}`. Without levels it shows "Your spells arrive at level N".
  - `PoolRow`: `uses`, `spend` (`SliderSpend`, or `FixedSpend`), `targets` (self/other).
  - `DieRow`: `die` (`d8` is one die, `2d6` is rolled as written), optional `bonus`, `crit`,
    optional `uses`. With a `resource` the row also runs on the server (one use per run); without
    one (song of rest) it only rolls locally and the server would answer 400.
  - `ActionRow`: `label`, `available`, `active`, `cost`, `costUses` (remaining/max of the cost
    resource), `effects`, optional `uses`.
  - `NoteRow`: `text`, optional `values` (name to resolved text) with `valueLabels`.
  - `ListRow`: `source`, `filter?`, `values?` with `valueLabels`, `items` (`{id, name, detail?,
    prepared?, description?}` resolved by the server; `description` joins the option's paragraphs).
    A value without a label fails parsing (the contract requires labels).
- `PanelEffect` (`panel_effects.dart`) mirrors the resolved effect (closed set of kinds); a `state`
  effect also carries `modifiers` (`PanelModifier`: kind, value, condition from the server's `conditionText`).
- Icons: the contract names map to catalog icons in `panel_json.dart`.
- Pack texts (`label`, `text`, value labels, item names) are shown as given, values as
  `<label>: <value>`. Button labels, "uses", "CR n" and "Level n" come from the catalog (`panel*`).

## Parser rule
Every JSON field name and kind string lives in `panel_json.dart`, `panel_json_blocks.dart` (header, icons and
the eight blocks) and `panel_effects.dart`.
`panel_json_reader.dart` only holds name-free typed readers and `PanelParseException`. Unknown
kinds, icons, targets and sources, and missing required fields, fail with the path in the message;
nothing falls back. A row that fails is left out of its panel and logged (`debugPrint`) with that message, so one
unreadable row never hides the rest; a panel whose own fields fail (`classIndex`, `level`, `rows`) fails whole.
A row takes its title from its `feature`; an `action` or a `note` may omit it.
The host names the feature by the character's `features` (the server's resolved name), then by a
choice with that key, then by the glossary (`panelFeatureTitle`); the index is never the title.

## Executor contract
Widgets never call per-class endpoints. Each tap goes through
`ClassActionRunner.runClassAction(classIndex, row, params)`, which maps to the single
`POST .../characters/{id}/class-actions {classIndex, row, params}` and returns the typed results
(`kind`, `value`, `dice`, `target`, `success`, `key`, `total`), or `null` when the run failed. Results carry no
text: the messages are the client's (`panel_result_messages.dart`, catalog keys `panelResult*`):
roll success or failure with the value, heal and pool amount with the target, die dice, state
started, concentration started, and "ended" for a `state` or `concentrate` result after
`params.end` (shown once), a `counter` result as "<title>: +value (now total)", the hit points a
`hitPointCast` paid and the stored roll a `storedRolls` used. A `counter`
effect with dice is rolled locally like `heal`/`roll` and sent as `params.value`. Other kinds are silent.

A `die` row with a `resource` shows a spend button (`<id>-use`): it runs the row, then rolls the
`dice` of the result locally and shows them. Rows without a resource only show the roll button.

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
`PanelContext` carries `classIndex`, `canEdit`, the runner, `featureTitle`, `featureInfo`, `hitPoints`,
`restoreFor` (a restore action per resource key, null when the user may not restore it), `recharge` (the
recharge label of a resource, shown under the title), `pickTarget`, `castSpells` (the class's prepared spells),
`spellInfo` (info button of a `concentrate` effect's spell), `preparedMax` (the class's
`sheet.spellcasting[].preparedMax`), `slots`, `uses`, `openItem` and `confirmConcentration`. It
reads no providers. `PanelView(rows:, panel:)` draws one widget per kind with keys
`<row id>-<element>`: `-row`, `-uses`, `-use`, `-end`, `-active`, `-modifier-<n>`, `-slider`,
`-amount`, `-use-self`, `-use-other`, `-die`, `-roll`, `-critical`, `-text`, `-value-<name>`,
`-item-<id>`, `-description-<id>`, `-prepared-<id>`, `-prepared-count`, `-minus`, `-plus`, `-boxes`,
`-target`, `-roll-<n>`, `-level-<n>`, `-from`, `-pending`; the cast sheet uses `cast-spell-<n>`,
`cast-summary` and `cast-confirm`; roll tables are
`roll-table-open-<table key>`.

- While an action row is `active`, its state `modifiers` are listed under it (`+3 damage`). The
  attack rows draw nothing about them: the server applies them to `combat.attacks` (bonus, damage
  and a breakdown line labelled with the row), so the client has no rage rule.
- A `spellbook` list marks each item `prepared` and, when `preparedMax` is known, shows "x of max
  prepared". The host counts x as the prepare screen does: the class's prepared spells of level 1 or
  more, without cantrips or always-prepared (granted) spells. A `classFeatures` item with a `description` is an expandable tile.
- A `rollTables` list draws one button per item; the host opens the existing roll table sheet with
  the table's entries from the catalog (by the item id, the table key), or an entry-less table
  with the item's dice when the catalog has none.
- An action row with a `concentrate` effect shows an info button for its spell, and a critical hit
  roll when the effect carries `dice` (Hunter's Mark `1d6`). While the row is `active`, End sends
  `end: true` and ends the concentration, as it ends `state` effects.

## Look
Blocks draw nothing of their own; they compose the shared styled widgets, so the visual style
(Notebook or Signage) reaches them without panel code: the use boxes are `UseMarkers` laid out by
`PipRow` (48 dp tap target), the block row is `PanelFrame` (`panel/panel_frame.dart`, an adapter
over `CombatActionRow` with its `RowIcon`) and the active stripe is `PanelStripe`
(`panel/panel_stripe.dart`, a `StyledCard` with `stripe:`, gold under `ReservedGold` or arcane).

## Host (`panel_host/`)
- `combat.panels[]` is parsed in `CombatSummary` (`models/combat_panels.dart`). A malformed element
  (not a malformed row, which is only left out) becomes a `PanelLoadError` for its class, shown as an error row in that class's group
  (`class-panel-error-<class>`); the other panels still render. A class without a panel and
  without an error draws nothing.
- `ServerPanelGroup` builds the `PanelContext` (feature titles through `featureLabel`, info through
  `FeatureInfoButton`). `ControllerClassActionRunner` runs rows through `runCombat`.
- Items open the beast sheet (`beasts`), the spell detail (`spellbook`) or the roll table sheet
  (`rollTables`); option items (`classFeatures`) have no detail page because the item id is an
  option index.
- `critical_damage_roll.dart` (die rows with `crit`) and `lay_on_hands_target_sheet.dart` are
  generic pieces shared by the panels; `panel_targets.dart` opens that sheet for a target row (campaign
  characters, the character's companions, or a free name) and resolves `restoreFor` and `recharge` from the
  character's automatic resources (`canRestoreResource`).
