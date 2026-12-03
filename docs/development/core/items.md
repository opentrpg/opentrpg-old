# Items, inventory and shops

## Models and repositories
- Hand-written, tolerant parsers: missing fields fall back to neutral values. Enums travel as text
  ("Weapon", "VeryRare") and stay strings, except the transaction type.
- `ItemOverrides` carries the fields every system shares; the fields of the game system travel in
  `system` with their wire names. Only defined fields are sent. A defined empty `modifiers` list
  means "remove the template modifiers".
- An item source is "srd", "homebrew" (campaign) or the id of a content pack; no source counts as
  homebrew (editable).
- Search: `category` takes one category or several separated by commas, `subcategory` a prefix,
  `indexes` the dataset indexes (shop presets) and `alsoIndexes` are found along with the text (the
  game system maps the search in the interface language, ADR 0013).
- Status codes: 409 deleting a template still used; 404 a closed shop asked by a player; 400
  buying without money or stock, selling an attuned item or a bad quantity; 403 someone else's
  character; 409 trading in a closed shop. Inventory writes: 200/201/204 are applied, 202 is a
  change request the DM must approve (`InventoryPending`).
- Bulk add to a shop is all or nothing; a missing price takes the template list price.

## Controllers
- Errors are shown with a retry button instead of being retried silently (`noRetry`).
- Every inventory mutation refreshes the character sheet (armor class, money, pending requests).
- Homebrew changes invalidate every catalog list, as it may now contain, miss or rename the
  template. Trades refresh stock, inventory, sheet and transactions; a failed refresh after a
  successful trade keeps the previous state.

## Screens
- Texts in code have no Spanish: categories, groups, sources, transaction types and presets map
  their enums to catalog keys (`item_labels.dart`, `item_category_labels.dart`,
  `shop_catalog_labels.dart`). `itemCategoryLabel` without a catalog uses the device locale, for
  code without context.
- Every item row (inventory, search results, shop, shop catalog, stash, compendium, combat items)
  starts with `RowIcon(system.itemCategoryIcon(category, subcategory: ...))`; D&D 5e maps the nine
  categories and ammunition (by subcategory), anything else is `itemOther`.
- Item search filters come from the server (`GET /systems`, `items` block, read through
  `campaignSystemItemsProvider`): category chips in the server order (plural label from
  `itemCategoryLabel`, as the server only gives the singular); a filter with one value is a toggle
  chip in the category row, exclusive with the categories; a filter with several values is its own
  row, shown while a toggle is on (always when the system declares no toggle). The search sends
  each choice as a repeated `filter=key:value`.
- Inventory search and chips (`SearchFilterBar`): the search reads name, template name, category
  and notes; the chips are "Equipped" (when something is) and one per category the character
  carries, labelled by the game system. The groups stay and show what is left. Attunement is a
  game-system field, so it has no chip in the core list.
- Shop list search and chips (`ShopItemsSection`): the search reads name and category; the chips
  are "Affordable" (players, the buyer's money pays the price) and one per category when the shop
  sells more than one.
- Inventory groups: equipped, backpack, consumables. Returning an item to the party stash is for
  DMs always and for players when the campaign allows it, never for an attuned item. The stash
  controller is auto-disposed, so it is kept alive while the request runs (the stash card may not be
  on screen).
- Shop buying: the buyer is the character the player was looking at, never silently another one.
  The open-shops card of My session links with `?character=<id>`; without it the shop takes the
  campaign's last character (`lastCharacterProvider`, kept in local preferences: the one picked in
  My session or the last own sheet opened), else the first active one of the user's. The header
  always names the buyer; with several characters it is a picker whose options show the roster line
  (class and level). Switching there only changes the buyer of that shop visit. The buy dialog only
  asks for the quantity; with the money known it shows what is left after the total (formatted by
  the game system's `formatMoney`), or disables "Buy" when the money does not reach it. An item the
  buyer cannot pay stays in the list, dimmed, with what is missing; a tap on its disabled button
  explains why.
- Open shops are marked for players with a plain dot in the palette accent (`colorScheme.primary`;
  an open shop is news, not a decision, so never `old-gold`): the Shops entry of General while any shop is open, each open
  shop in the list and the open-shops card of My session. The DM sees the switch instead.
- Selling: payout is `unit * quantity * buyback / 100`, rounded down. The unit value is the price
  the server sent, else the template cost, else what the shop itself asks.
- Shop presets are SRD items by dataset index, price in copper (null: list price). The SRD potions
  have no list price, so the potion of healing is 50 gp.
- The composer ("advanced" add) takes an optional template whose values preload the item form of
  the game system; only the fields that differ are sent as overrides. Shops start from the list
  price of the template.
- Override badges flag a field or the whole item as different from its template.
- Money and prices always show in the system's main coin (`GameSystemUi.formatMoney` and `formatPrice`); a
  balance (inventory, shop, stash, buy and money dialogs) is wrapped in `MoneyTap`, which opens the coin
  breakdown (`GameSystemUi.moneyBreakdown`) in the breakdown sheet. A system without coins returns no
  breakdown and the value is plain text.
- Money in the transactions list: a character pays (-) or gets (+) in a trade or gold split, the
  stash gold shows as is and loot moves have no amount.
- The item picker shows filters as chips that combine: category (or magic items), subcategory,
  rarity of magic items and the order (name or price).
