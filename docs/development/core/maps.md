# Maps (features/maps)

- A map is an image with relative pins (x, y from 0 to 1, so they follow the rendered size) and
  an optional fog of war. Players only receive the pins and maps visible to them. A pin can carry
  a note (markdown with `[[slug]]` lore links), a lore entry, a colour (`#RRGGBB`) and a link to
  another map of the campaign (players get null when that map is not visible to them). A label can
  be placed freely (`labelOffsetX/Y`, image-relative, -1..1); without an offset it sits below the pin.
- `MapCanvas` draws the image, the fog and the pins; pins and labels keep their on-screen size at
  any zoom. The phone viewer (`MapViewerPage`) and the desktop table share it and `MapPinActions`
  (add, edit, move, delete, and the sheet a tap opens). DMs add pins with a long press or the
  button at the centre of the view, and drag them to move them (applied at once, undone if the
  server rejects it).
- The viewer lets the DM preview what players get (`mapAsPlayersSee`: no DM-only pins, none under
  the fog). On a DM window of 1200 dp or more the viewer is replaced by `MapWorkbench`, unless the
  map is the detail beside the list of maps.

## Fog of war
- The fog is an 8-bit grayscale PNG without interlacing stretched over the whole image (0 revealed,
  255 covered), with an ETag; a point is hidden from players from coverage 140 (ADR 0011).
  `FogMask` decodes and encodes it (`fog_png.dart`); a mask the app cannot read leaves the map
  uncovered. It is decoded lazily, only "view as players" and the brush need it.
- The DM sees the fog at half opacity, players at full. While a new revision loads the previous
  mask stays on screen, so the map is never shown uncovered in between; a map with fog whose first
  mask has not arrived is drawn fully covered for players (`map-fog-pending`), and "Bring to the
  table" sends a fully covered mask in that case.
- New maps start covered: the upload dialog (`MapFormDialog` with `offerStartCovered`) shows
  "Start covered", on by default, and sends `startCovered` with the create request. Turned off, the
  map is created without fog.
- `FogBrush` edits the mask in memory: Cover or Reveal with a shape (`FogShape`), 30 undo steps.
  The default shape is the rectangle: the DM drags it (a dashed `FogRectDraft` shows it) and on
  release the area is set to fully revealed or fully covered. The brush shape paints dabs with
  nine sizes (`[` and `]` step through, sizes only shown with the brush). "Cover all" fills the
  whole mask as covered; it is one undo step like a stroke. The shape survives switching maps.
  Shapes, sizes and "Cover all" live in `fog_brush_shapes.dart` and `fog_shape_controls.dart`,
  shared by the phone fog bar and the desktop tools island. A dab has a soft edge of 2.5 px that crosses the threshold exactly at
  the radius; revealing only lowers coverage and covering only raises it, so repeating a stroke
  gives the same mask. A map without fog starts covered when revealing and clear when covering
  (1024 px on the longest side).
- It saves 600 ms after each stroke with `PUT /maps/{id}/fog` and `If-Match` on the revision it
  started from. A 412 (`FogConflictException`) drops the local edits and reloads the map. A failed
  save keeps the edits for the next stroke. Leaving the brush sends what is left at once.
  `FogBrushKeeper` owns the brush of the open map and saves the previous one when the map changes.
- The fog is cached per map with its ETag and revalidated with `If-None-Match`; without network
  the last copy is used.

## Map table (desktop)
- `MapWorkbench` takes the whole window; tools float in islands: maps (top left), table and "view
  as players" (top right), tools (bottom). Single-key shortcuts (`tableShortcuts`, the `?` sheet is
  generated from the list) are off while a text field has the focus. A game system can add hints
  (`TableShortcutHints`) and wraps the table (`TableIslands` tells it where the islands are).
- Nothing reaches the TV or projector without "Bring to the table" (`L`). When the map open here
  is the one on the table, its fog, pins and framing follow live (`TableSync`: fog and pins at most
  every 250 ms, zoom and pan every 40 ms) and a border says "Live on the table".
- Below 680 dp the islands go compact (icons only, list closed); the live badge needs 840 dp.
- The map tree is deduced from the pins: when a pin of A leads to B, B hangs from A. Roots are the
  maps no pin leads to; links are walked breadth first, the first map to reach another is its
  parent; maps left in cycles start a tree from the one that reaches most of them. The DM can pick
  a parent by hand (device-local preference `maps.<campaign>.parents`, ignored if it would close a
  cycle). The table opens on the map it showed last (`maps.<campaign>.table`) or the first one.
