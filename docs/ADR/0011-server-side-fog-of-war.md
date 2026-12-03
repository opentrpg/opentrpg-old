# ADR 0011 — Fog of war on the server

**Status**: accepted (2026-11-21).

## Context

An external contribution brought fog of war for maps: the DM paints which areas remain hidden and
the server stores the mask. In that version the fog was only stored: the server sent players all
the points of the map, even those under the fog, and changes did not arrive in real time. We must
decide the mask format, what the server really hides and how the app finds out.

## Decision

- **Format**: one mask per map (`MapFog`, table `MapFogs`), an **8-bit greyscale PNG** (colour
  type 0, depth 8, non-interlaced) stretched over the whole map image. 0 = revealed, 255 = covered.
  Its aspect ratio must be that of the map (±2 %), at most 4096 px per side and 2 MB. Anything
  else → 400 on the `fog` field with a message in Spanish.
- The server **decodes** the mask without new dependencies: zlib from `System.IO.Compression` and
  the five PNG row filters (`FogMask`). The app uses the same decoder (zlib from `dart:io`) for
  the DM's "View as players" view.
- **What it hides**: in `GET /maps/{id}` a Player does not receive the points whose position
  (relative, 0..1) falls on a pixel with coverage **≥ 140**. The DM receives all of them.
  `linkedMapId` is `null` for the Player when the linked map is not visible to players, so ids of
  the DM's maps do not leak.
- **What it does not hide**: the base image of the map is not cropped; the app covers it when
  drawing the mask (opaque for the Player, semi-transparent for the DM). A knowledgeable player
  could download the full image. It is an accepted limit for an in-person table among friends;
  cropping or compositing the image on the server would need an image library and is ruled out
  for now.
- **Revisions**: `Map.FogRevision` grows on every change and never goes back; `fogVersion` in the
  DTOs is that revision, or `null` without fog. `GET /maps/{id}/fog` carries
  `ETag: "fog-{revision}"` (304 with `If-None-Match`). `PUT` accepts `If-Match`: if it does not
  match the current revision → **412** and nothing changes (`*` only matches if there is fog);
  without `If-Match` the last write wins. `PUT` and `DELETE` only for DM/Owner.
- **Events** (ADR 0006, ids only, `EntityId` = map): `map.updated` when creating, editing or
  deleting a map or any of its points (labels and links included) and `map.fog.updated` on `PUT`
  and `DELETE` of the fog. If players cannot see the change (DM-only map, or DM-only point before
  and after), the event goes only to the DMs and the Owner (`NotifyUserAsync` for each); otherwise,
  to the whole campaign. A change of map visibility notifies the whole campaign, so that players
  stop seeing it or see it appear.
- **App**: on `map.updated` it asks again for the list and the open maps; on `map.fog.updated`,
  the list and that map, whose new `fogVersion` makes it request the mask again. The last mask is
  stored on disk with its ETag to revalidate it and to view it offline (read-only).

## Consequences

- Reading a map with fog as a Player decodes the mask on every request (up to 16 Mpx); this is
  acceptable for a home instance and avoids storing another derived copy.
- If the DM replaces the map image with one of a different aspect ratio, the mask keeps being
  stretched over it until they save it again.
- The label position (`labelOffsetX/Y`) and the link (`linkedMapId`) travel in the point; deleting
  the target map leaves the link as `null`.
