# D&D 5e module: generic class panel renderer

Scaffold in `characters/ui/combat/panel/`. Nothing is wired into the app yet and the Dart panels in
`combat/panels/` are untouched.

## Model
- The server resolves every row for the character (`combat.panels[]` = `{classIndex,
  subclassIndex?, level, rows[]}`). The app evaluates no formulas and resolves no level tables;
  it renders the rows it receives, in order. Hiding by level is the server's job.
- `PanelData` holds one entry. `PanelRow` is a sealed class with a `RowHeader` (`id`, `feature?`,
  `actionKind?`, `icon?`) and six kinds:
  - `CounterRow`: `remaining`, `max`.
  - `PoolRow`: `remaining`, `max`, `spend` (`SliderSpend` or `FixedSpend`), `targets` (self/other).
  - `DieRow`: `die` (resolved, e.g. `d8`), `rollable`, `crit`, optional `remaining`/`max`.
  - `ActionRow`: `label`, `available`, `active`, optional `remaining`/`max`.
  - `NoteRow`: `text`, optional `values` (name to resolved text).
  - `ListRow`: `source`, `filter?`; drawn by the host through `PanelContext.listBuilder`.
- Pack texts (`label`, `text`, values) are shown as given. Button labels and "uses" come from the
  catalog (`panel*` keys).

## Parser rule
Every JSON field name and kind string lives in `panel_json.dart`. `panel_json_reader.dart` only
holds name-free typed readers and `PanelParseException`. Unknown row kinds, icons, targets and list
sources, and missing required fields, fail with the path in the message; nothing falls back. A row takes its title from its `feature`; only an `action` may omit it and use its `label`.
Renaming a field in the final schema touches `panel_json.dart` only.

## Executor contract
Widgets never call per-class endpoints. Each tap goes through
`ClassActionRunner.runClassAction(classIndex, row, params)`, which maps to the single
`POST .../class-actions/run {classIndex, row, params}`. Params sent today: none for actions,
`{amount, target}` for pools, `{die, crit}` for dice rolls. Tests use a fake that records calls.

## Widget inputs
`PanelContext` carries `classIndex`, `canEdit`, the runner, `featureTitle` (feature index to
title), `listBuilder` and an optional `featureInfo` builder. It reads no providers.
`PanelView(rows:, panel:)` draws one widget per kind with keys `<row id>-<element>`: `-row`,
`-uses`, `-use`, `-active`, `-slider`, `-amount`, `-use-self`, `-use-other`, `-die`, `-roll`,
`-text`, `-value-<name>`.

## B2.A4b will wire
Parse `combat.panels[]` from the character DTO, build `PanelContext` (feature titles and info
button from the catalog, list builders for invocations, spellbook, tables and beast forms), a
runner on the characters repository, the target picker for `other` pools, and then delete each Dart
panel as its pack data lands.
