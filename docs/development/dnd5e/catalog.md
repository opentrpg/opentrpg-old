# D&D 5e module: catalog screens

## Compendium tabs
- Spells and items are paged lists over an `AsyncValue<Page<T>>` (`CompendiumPagedList`): the
  previous results stay visible while a new search or filter loads, and no further page is
  requested while the list is being replaced.
- Classes, races, creatures, conditions, roll tables and rules are small collections filtered
  locally (`CompendiumLocalList`) by the shared search and the source picked in the compendium.
  Classes, races and conditions are found by both names ("guerrero" and "fighter").
- The scope of a tab is the campaign the compendium was opened from (null: the main menu) and
  the campaign whose catalog the lists ask for (null: the global one).
- The spell class filter offers only spellcasters, or every class when the flag is missing. The
  tag filter only shows with content packs that declare tags.
- Weapon and armor groups of the item filter map to the `group` values of the API.
- Roll tables and rules only have entries with content packs; with the SRD alone they show the
  empty text. The rules tab adds a category picker when there is more than one category.
- `compendium_tabs.dart` only re-exports the tab files.

## Detail pages
- Opening a detail from a choice screen uses `Navigator`, not the router, so the page lands on
  top of pickers that were pushed with `Navigator` and the back arrow returns to them
  (`catalog_detail_links.dart`).
- Subraces and backgrounds are shown from the data their parent list already loaded (no
  request).
- Content shown in Spanish keeps the name the content gives in italics under the title
  (`OriginalName`, ADR 0013), unless both are equal.
- The properties of an item that have a rules text in the catalog vocabulary (the new ones of
  the content packs, such as "misfire") are listed as expandable entries.
- `ProvenanceLine` (core) shows the element's `provenance` dimmed under the source chip ("Book · edition ·
  p. N"); nothing when the server sends `null`. Spell, class, race, item, background, creature and rule
  details and the condition sheet carry it.
- A magic item whose subcategory already says what it is ("Wondrous Items") shows the
  subcategory alone instead of after the category.

## Catalog links
- Pack texts link catalog elements (`[[spell:fire-bolt]]`); `Paragraphs` hands a tap to
  `openCatalogLink`, which `Dnd5eUi` maps in `catalog_link_navigation.dart` onto the detail
  openers of `catalog_detail_links.dart` (pushed with `Navigator`, like any detail from a picker).
- Spell, class, race, feature, creature and rule open their pages by index. Feat and option open
  `OptionDetailPage` (`GET .../catalog/options/{index}`: set, category, prerequisites, trigger,
  description). A condition opens its sheet and a background its page from the catalog lists; an
  item is found by index through the item search (`alsoIndexes`) and opens by template id.
- An unknown type or a target that is not found does nothing.

## Classes
- The level table has a column for every resource whose maximum comes from the table
  (`maxByLevel`, or `classSpecific:<key>` of the level); `maxByLevel` may list only the levels
  where the value changes, so the last reached one applies. Only the spell levels that ever get
  slots have a column.
- Classes of content packs also bring description, spellcasting, multiclassing and resources.

## Creatures
- The statblock shows type, challenge, defenses, abilities, traits and actions whose attack and
  damage can be rolled (`BeastRollChips`, keys `<prefix>-attack-<n>` and `<prefix>-damage-<n>`).
  Reactions and legendary actions number after the actions so every roll chip has its own key.
- A trait or action with `usage` shows it after its name (`beastNameWithUsage`: "Web (Recharge 5–6)",
  "Glow (3/Day)", "Recharges after a short or long rest"); other recharge values reuse `rechargeLabel`. Companion
  attack tiles show the same label. It is a label only: nothing counts or recovers the uses.
- Inside the sheet of a combatant (`inSheet`) the type, armor class, hit points and walking speed
  go: the sheet already shows them. The speed stays when the creature also swims, climbs or flies.
- `shrinkWrap` lays the statblock out as a plain column for use inside another scrollable.
- The fight panel and the animal companion of the Combat tab share the statblock and the chips.

## Roll tables
- The lookup takes the result of a physical roll ("Roll 1d100", key `roll-table-input`) and
  shows the matching entry (`roll-table-result`). On a d100, "00" counts as 100. The dice button
  rolls with the virtual dice instead.

## Reference sheets
- `showReferenceSheet` shows a tool, language or feature in a draggable sheet: selectable
  paragraphs in a reading measure of about 70 characters (34 times the font size) with a 1.45
  line height. `showInfoSheet` is the quick variant for skills, languages and conditions.

## Texts
- Every label lives in the localization catalog (`catalog*` keys). Names, descriptions, units
  and category labels that come from the glossary or the domain helpers arrive translated and
  are passed through.
