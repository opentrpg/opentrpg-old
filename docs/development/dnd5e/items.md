# D&D 5e module: item screens

## Item form
- `ItemFieldsForm` is the form with every item field. It serves homebrew templates
  (`templateMode`, which adds subcategory and cost) and the overrides of an inventory or shop
  item. The parent keeps a `GlobalKey<ItemFieldsFormState>` to validate and read an
  `ItemFormData`.
- `ItemFormModel` holds the controllers and flags of the form and builds the data; the field
  groups (basics, combat, armor, text) are lists of widgets spread into one column, so the
  layout is a single flow.
- Damage types, properties and the other API values typed in the form stay in English: they are
  the values the server stores.
- The template, when given, is an `ItemDetail`, or an `ItemSummary` converted from its raw
  JSON.

## Modifiers
- At most `maxItemModifiers` (10, the server limit) rows. Each row has a kind, a target when the
  kind has one (ability, saving throw or skill) and a value; a one-line summary under the row
  shows what it does.
- Changing the kind keeps the target only while it still makes sense for the new kind.
- The value is limited to 1..30 for a score (`AbilitySet`) and -10..30 for the rest.
- The modifiers apply to the character while the item is equipped, and attuned when it requires
  it.

## Attunement
- The server answers 409 with `attunement-limit` when the character is already attuned to three
  items (`maxAttunedItems`). `attuneWithReplacement` then asks which one to drop in a dialog and
  retries the request with the chosen item.

## Money
- Money is stored in copper and shown in gold (`formatGold`, `items/money_format.dart`): "15.5 gp" /
  "15,5 po", up to two decimals and only when needed, the decimal mark of the device language, and a narrow
  no-break space (U+202F) between thousands from 10 000 on (four-digit amounts stay together). Prices and the
  missing amount in shops use the same format.
- The coin breakdown is the canonical change in pp, gp, sp and cp: the server keeps one amount, not the
  coins a character holds.

## Units
- Distances and weights go through `ui/measure_format.dart`: `formatFeet`, `formatFeetRange` and `formatPounds` for
  structured numbers (speeds, senses, ranges, item weights, inventory load) and `convertMeasures` for texts that come
  from the server (creature senses, spell range and area). The table convention is used, not the exact factor:
  5 ft = 1.5 m (feet × 0.3, rounded to 0.5 m) and 1 lb = 0.5 kg.
- `convertMeasures` only rewrites a number followed by feet, foot, ft., pies, lb., pounds or libras; long rules texts
  (descriptions, traits, actions) are left as written. Height and weight of a character already show both units.

