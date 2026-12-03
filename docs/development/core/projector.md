# Table projector (core/projector)

- The core only talks to `ProjectorOutput`; the desktop host provides it (a second window for a
  TV or projector). `projectorOutputProvider` is null on devices without a table (phones,
  tablets), so the map offers no "bring to the table".
- No map reaches the table without `bringToTable`: moving the camera or switching maps only
  changes the DM's window. Once a map is live, its fog and pins follow the DM's edits (`refresh`,
  without resending the image) and its framing follows the DM's zoom and pan (`reframe`).
- `TableScene` is self-contained (image and fog travel as bytes) so the projector needs neither
  network nor session. The fog is an 8-bit grayscale PNG (ADR 0011), drawn opaque. Pin positions
  are relative to the map (0..1). `signature` identifies what the scene shows (map, fog, pins,
  framing); the DM sees the live badge when its view has the same one.
- Pause (`B`) covers the table with the waiting screen without changing the scene; a paused table
  keeps new content for when it resumes. `refresh` and `reframe` do nothing when the table shows
  another map.
