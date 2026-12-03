# App test helpers and small tests

## Fakes (`app/test/helpers`)
- `fakes.dart` and `content_fakes.dart` only re-export the fakes by area (auth, admin, server and
  systems, campaigns, images, lore, maps, library). Import the entry point, not the parts.
- `FakeCampaignsRepository` extends `FakeCampaignsBase` (state, create/update/delete, members); the
  subclass adds invitations, role changes, ownership transfer and user search.
- `FakeCampaignsRepository.currentUserId` is the signed-in user; `makeCampaign` needs `members` to
  include that user (default: `u1` plus an Owner `owner`).
- Lore and maps fakes behave like the server: players only get `Players` lore entries (404 for a hidden
  one) and never receive `DmOnly` maps or pins. `FakeMapsRepository.fogs` holds the fog per map id
  (none: 404); it records the ids read and the masks sent with `putFog` and their `If-Match`; its
  next `putFog` answers 412 when told so.
- `tinyPng` is a valid 1x1 PNG; `grayPng` builds an 8-bit grayscale PNG (filter `row % 5`, valid CRCs)
  whose pixel at x, y is the given gray (`colorType: 6` writes RGBA). The image loader override serves
  `tinyPng` for every file URL so no test touches the network.
- `FakeRealtimeHub` records calls and lets the test emit events and status changes; `failConnect`
  makes `connect` throw; `probe` answers with the configured transport unless `probeError` is set.
- Update fakes: tests run as Android, so without a fake the real APK installer would download.
- `FakeFileTransfer` replaces the device file dialogs: `picked`, `contents` and the saved files.
- Palette tests share `helpers/palette_helpers.dart` (variant names and hue distance).

## Behaviours worth remembering
- Buttons give their icons an 18 px IconTheme; `AppIcon` follows it.
- "from -> to" texts draw their arrow as the project's icon, in the colour and size of the text.
- Dice dock: the dice button never covers an enabled ink response of the sheet at 400 dp, 1.0 and
  1.3x text scale, in Combat and Inventory, at rest and at the end of the list.
- Stat tiles keep a small fixed size: three columns on the phone, six abilities in one row on the
  desktop detail pane; no short last row under fuller ones.
- Auth interceptor: 3 initial attempts plus 3 retries when the refreshed token is still rejected.
- Desktop workspace: closing the tab in front selects the one on its left; the sidebar keeps the last
  campaign.
- Palette contrast: semantic text variants, accents as icons (3:1), tonal buttons and chips keep WCAG
  ratios; Healing reads green, Damage red, Magic blue-violet; dark variants are dark, light ones light.
- `feature_indexes_test` checks every class-panel `featureIndex` exists in the server SRD features.
- Trust store test uses a throwaway self-signed CA generated for the test; a trusted fingerprint
  makes the scripted certificate error go away.
- Dwarf NPC names carry a clan name; generic ones do not.
