# Maps, lore and library

## Visibility

- Lore entries and maps are `ContentVisibility` Everyone or DM-only. A player asking for a DM-only item, or anyone who is not a member, gets 404 so existence is not revealed. Mutating use cases need at least DM (403 for players).
- Players only see pins that are not DM-only, not under the fog, and whose `linkedMapId` is a map they may open (otherwise it is returned as null).
- Realtime (`MapUpdated`, `MapFogUpdated`, ADR 0006 and 0011): published after `SaveChanges`. If players cannot see the change (DM-only map or pin) only DMs and the Owner are notified one by one; otherwise the whole campaign. A change that flips visibility also notifies players so their copy disappears.

## Lore

- Flat list; the client builds the tree from `ParentId`. A new parent cannot be the entry itself or a descendant (400). Deleting an entry deletes its attachments; children become root entries.
- Slugs come from the title; a suffix (-2, -3...) is added when taken.
- Update semantics: absent fields are unchanged; `parentId: null` moves to the root, `coverFileId: null` removes the cover.

## Maps and pins

- A map is created from an image already uploaded to the campaign; its pixel size is read from the stored file. Replacing the image keeps pins in place (relative 0..1 coordinates).
- Pin update: absent fields are unchanged; an empty note or title clears it; `color`, `loreEntryId` and `linkedMapId` set to null clear them. Pin titles may be empty.

## Fog of war

- `FogMask` is one byte per pixel (0 revealed, 255 covered). Only 8-bit grayscale non-interlaced PNG is accepted; the decoder inflates with the framework zlib and undoes the five PNG row filters itself, so no imaging library is needed. The mask is stretched over the whole map; its aspect ratio must match the map within 2 %.
- ETag is `"fog-{revision}"`. `If-Match` absent means last write wins; `*` matches when the map has fog; otherwise one listed tag (weak tags compared by opaque value) must be current, else 412.
- Players never receive what the fog covers.
- A new map starts covered: `startCovered` in the create request defaults to true and stores a mask filled with 255 (1024 px on the longest side, the map's aspect, written by `FogMaskWriter`) in the same save, so the first `map.updated` already carries a `fogVersion`. `startCovered: false` creates the map without fog.
- Revealing or covering a rectangle and covering the whole map are edits of the mask on the client, saved with the usual `PUT /maps/{id}/fog`; the server has no shape operations.

## Library

- Any authenticated user lists the library by title. Admins publish an uploaded PDF. Deleting a document removes its recommendations and file.
- A DM recommends a document in a campaign, or changes the note of an existing recommendation. Update semantics: absent fields unchanged; an empty description clears it.
