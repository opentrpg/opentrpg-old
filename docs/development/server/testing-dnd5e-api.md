# D&D 5e API tests

Integration tests of `server/tests/OpenTrpg.Systems.Dnd5e.Api.Tests`. Large test classes are `partial`, split by topic
(`<Class>.<Topic>.cs`); private helpers stay in the main part and are shared by all parts.

## Campaign archive round trip

- The source campaign holds every kind of data (characters, inventory, shop with a purchase, stash, lore with cover and
  attachment, two maps with a linked pin and fog, a future session with RSVP, secret message and recommended library
  document, rest and change requests). It is built once per run (guarded by a semaphore) and exported as its owner.
- Two in-memory SQLite servers play source and target. Target variants: with the example pack, without it, and with a
  D&D 5e module that registers no archive contributor.
- Table names key the import id map: the core and the module never share a table name.
- Expected result: new ids with references rewritten, every user replaced by the importer (or by nobody), characters
  unassigned (the old player is only a hint, NPCs stay NPCs), reminders regenerated, no RSVP, invitation or transfer,
  pending requests left behind and resolved ones kept as history, files stored again with the same bytes.
- A missing pack stops the import unless the explicit option is given; its items become hand-made items and its feats
  are flagged for replacement. Pack contents never travel, only id, name, version and the indexes characters use.
- Library documents are imported only when the importer is an administrator.
- Assigning characters is a direct action of the owner or a DM, only to a player.

## SRD pack equivalence

- `Fixtures/srd-before-34c.json` is a capture of the SRD catalog taken before the SRD became a content pack: row count
  per catalog table, sample definitions and a digest of every row. JSON columns are compared by meaning (keys sorted;
  null, false, empty arrays and empty objects left out).
- Deliberate differences are listed with their reason in `SrdSnapshot.AcceptedDifferences`; rows added on purpose in
  `AcceptedAdditions`, and whole tables that grew on purpose in `AcceptedTableAdditions` (the count of new rows; the
  rows the capture has are still compared: the 247 SRD monsters beyond the 87 beasts).
- Keys added on purpose inside creature traits and actions (`usage`) are left out of every creature row before the
  digest by `AcceptedCreatureEntryFields`, with their reason; every other byte of the beasts is still compared.
- `UPDATE_API_FIXTURES=1` rewrites the fixture; `SRD_SNAPSHOT_DUMP=<file>` writes every row in full to diff two captures.
- The factory used loads the SRD only; no pack is imported into it.

## Level-up walkthrough

- Walks every SRD class from level 1 to 20 and checks that each choice the SRD grants is asked as a required,
  answerable choice (ASI, subclass and catch-up, cantrips and spells known, wizard spellbook, expertise, fighting
  styles, invocations, pact boon, metamagic, mystic arcanum, favored enemies and terrains).
- ASI levels follow the SRD text; the rogue table in the dataset is not monotonic.
- Characters created without a subclass (including level-1 subclasses) get it at the next level-up; a level-1 choice
  never answered is caught up at the next level-up.

## Routes

- All D&D 5e routes live under `/api/v1/systems/dnd5e`; old routes answer 404 with no aliases, and character and
  campaign routes answer 404 for a campaign of another game system.
- A path without endpoint answers a ProblemDetails without detail (or 405); a handler's own 404 carries a detail.

## Rules reminders used by assertions

- Temporary hit points do not stack (the higher stays), take damage first, and healing does not restore them.
- Concentration checks and Natural Recovery are forced decisions; an invalid feat (lost prerequisite) must be replaced.
- Origin and first-class choices block activation while missing; a DM can change them directly on an active character.
