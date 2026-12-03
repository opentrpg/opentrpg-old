# Items, inventory, stash and shops (Core.Application)

- Wire shape: item DTOs carry only generic fields at the top (`name`, `category`, `subcategory`, `cost`,
  `weight`, `description`); everything the game system owns travels in `system`, validated and described
  by `IItemSystem` (5e: rarity, attunement, damage, armor, range, properties, effects, modifiers, item
  bonuses). Money is one integer in the system's smallest unit (`money`, `price`, `total`, `delta`) and
  weight a plain number in the system's unit (`weight`, `totalWeight`); the inventory's `system` holds the
  carry capacity and attuned count, a character item's `system` its attunement.
- Item search covers the SRD plus the campaign's homebrew. Sort is by name (default) or price
  (items without a price last). `alsoIndexes` adds catalog entries by dataset index to a text search:
  the app sends the glossary matches of a Spanish search (ADR 0013). Names are matched against the
  localized JSON only for search terms of a minimum length, so short terms do not hit language codes.
- Homebrew items are created and edited by DMs only; SRD items and other campaigns' items answer
  404. Deleting an item still used by an inventory entry or a shop item answers 409. A patch leaves
  absent fields alone and clears optional fields on explicit `null`; the merged result is validated
  as a full input.
- Storage: `ItemTemplate` keeps the generic columns plus `SystemJson`, the system's part in the same
  shape as the detail's `system`, and `SystemTags`, searchable tags the system computes (5e:
  `|rarity:rare|prop:finesse|`). Catalog filters match `SystemTags` by substring: the campaign item
  search takes `filter=key:value` (repeatable, all must match; an unknown key or value answers 400 on
  `filter`) and the system turns each pair into a tag (`CatalogFilterTag`). `ItemOverrides` keeps name, description, category and
  weight plus `SystemJson`, a partial `system` object. `EffectiveItem.System` merges the two: objects
  merge key by key, any other value (arrays included) replaces, absent or `null` keys keep the
  template's. Rules the core cannot read from that JSON come from `IItemSystem` and reach the domain
  as parameters: consumable (use), stackable (merging on add, buy and stash), equippable (with the
  system's own message) and the equip slot in `ItemTraits`; equipping an item unequips the others
  with the same slot key (5e: one armor and one shield).
- Categories are strings the system declares (`IItemSystem.Describe`, also listed with their labels
  and the catalog filters by `GET /systems`); validators check them with the default system and
  handlers with the campaign's, an unknown category answers 400 on `category`. An item without a
  category shows the system's `FallbackCategory` (5e: `Other`).
- Per-entry state: `CharacterItem.SystemStateJson` is an opaque JSON object the core stores and never
  reads (5e: `{"attuned":true,"activeMode":"maza"}`). The system describes it (`DescribeEntry`, which also gets
  the effective item, and `DescribeInventory`),
  validates and applies the inventory PATCH's `system` object, which the core passes on untouched
  (`ValidateEntrySystem`, errors under `system.*`; `ApplyEntrySystemAsync`; 5e:
  `{ equipped?, notes?, sortOrder?, charges?, system?: { attuned?, replaceAttunedItemId?, activeMode? } }`) and
  answers whether an entry is locked for a sale or a return to the stash (`EntryLockProblem`, with its
  own message).
- Entry uses: `IItemSystem.EntryUses` (default `null`) fills `CharacterItemDto.uses` (`ElementUsesDto`);
  the counters are the core `Charges` / `ChargesMax`. Adding, buying, taking from the stash and an
  approved request call `OnInventoryChangedAsync` (`added` / `approved`); 5e then starts the uses of a
  template with `uses` (`Charges = ChargesMax = max` unless the entry already has charges) and keeps
  the recharge in the entry state (`{"uses":{...}}`), so its rests, encounter triggers, new day and
  session start refill them with the resources, by the entry's `regain` (all, half or rolled numbers
  and dice). Entries with uses never stack.
- Request validators check the `system` part with the default game system; handlers normalize it with
  the campaign's system before storing it.
- Money limits: the core keeps the bounds (`Character.MaxMoney`, `Campaign.MaxStashMoney`,
  `ItemLimits.MaxCost`) and the game system writes the amounts in messages (`ICurrencySystem.Format`;
  5e: `1000 cp`). Validators format with the default system; handlers check the upper bounds with the
  campaign's system before the domain call (`MoneyLimits`), so the domain guards stay unit-less.
- Overrides: only defined fields are written to JSON; an empty list or blank text counts as not
  overridden, except modifiers (absent or `null` keeps the template's, an empty list removes them).
- Inventory changes: DMs and the owner of a draft apply them directly; the owner of an active
  character creates a change request (AddItem for a catalog item without overrides, CustomItem for
  anything else, RemoveItem, AdjustMoney). The same code applies a direct change and an approved
  request. Equipping or attuning recalculates the sheet and caps current hit points.
- Party stash: shared loot and money of a campaign. Every member sees it, the DM manages it, and
  characters take items and give them back (players only when the campaign allows it, and only with
  their own characters). Every movement is recorded as a transaction. Taking is atomic and the
  versions of the entry and the character make concurrent takes fail with 409. Attuned items cannot
  be given back; money is never withdrawn below 0; splitting money leaves the remainder in the stash.
  Money movements are `StashMoneyAdd` and `StashMoneySplit` transactions; their names and the stash money
  messages quote the system's money noun (`ICurrencySystem.Noun`), checked before the unit-less domain guards.
- Shops: players only see open shops (404 otherwise). Buying and selling are atomic (one
  `SaveChanges`); the versions of the character and the shop item make concurrent trades fail with
  409. Selling pays the shop's buyback percentage of the matching shop item's price or the template
  cost; attuned items cannot be sold. Bulk adds are all or nothing.
