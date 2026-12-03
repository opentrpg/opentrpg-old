# D&D 5e module: UI entry points

- `Dnd5eUi` is assembled from mixins (`Dnd5eSheetUi`, `Dnd5eItemsUi`, `Dnd5eCampaignUi`,
  `Dnd5ePlayUi`) so each file stays under the length limit; the class keeps every public name.
  `dnd5e_ui.dart` re-exports the mixins.
- `GameSystemUi` overrides that return text have no `BuildContext`; they resolve the module catalog
  with `lookupDnd5eLocalizations(deviceLocale())`. Widgets use `context.l5e`.
- `dnd5eSrdAttribution` is a getter because the text is localized.
- Item subcategory filter prefixes are API values and stay in code; only their labels are localized.
- `ActionKind.label` / `SpellCategory.label` stay as device-language getters for context-free callers;
  `labelOf(l)` is the context-aware variant. `ActionKind.fromCastingTime(text, l: l)` builds the
  localized duration ("10 minutes"); the casting-time chip resolves it at build time.
- The casting-time text of the SRD ("1 action", "1 reaction, which...") is data, not UI text: the
  reaction trigger stays in the SRD's English.
- Spell category chips and filters use the SRD categories sent by the server (`apiValue`).
- The player notice for a granted level uses `levelUpCardTitle`; the "To do" entry uses `todoLevelUp`.
