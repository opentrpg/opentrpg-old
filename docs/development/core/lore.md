# Lore (features/lore)

- Entries form a flat tree per campaign (`parentId`), grouped in the tab by category in display
  order (world, regions, places, NPCs, factions, events, quests, notes, other) with a local search
  over title and slug that folds case and accents, and one chip per category present (when there are
  two or more) with its count (`SearchFilterBar`). Players only receive the entries visible to them; DMs see the hidden ones
  with a badge.
- The body is markdown; `[[slug]]` links open other entries (slug first, then case-insensitive
  slug or title). A missing target shows a message instead of navigating.
- Create and edit send every field: a null parent moves the entry to the root and a null cover
  removes it. The editor excludes the entry and its descendants from the parent choices so it
  cannot become its own ancestor. Deleting an entry moves its sub-entries to the root.
- Images are attached from the editor; one of them can be the cover. New files attach when the
  entry is saved, removed ones are detached then.
- Only DMs reach the editor; other roles see a notice.
