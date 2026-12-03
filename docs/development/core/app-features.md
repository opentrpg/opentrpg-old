# Activity, home and content packs

## Activity (`features/activity`)
- Players log rolls and abilities for the DMs (`POST/GET /campaigns/{id}/activity`) in the
  background: a failure (offline, an error answer, no server in tests) is ignored and the table goes
  on. `ActivityScope` says whose character sheet is open so rolls are logged as theirs.
- The roll history is live (`activity.logged`); the server keeps the last entries of the campaign
  until it restarts. Its tile reads the detail text sent by the dice sheet (`total · rest`); the
  critical and fumble markers are part of that text and must match what the dice sheet writes
  (the critical marker is written with unicode escapes so the source holds no Spanish literal).
- The DM feed (desktop, bottom right) shows rolls, abilities and hit point changes (compared on
  `character.updated`; the first sighting is only remembered). Notices leave after `lifetime`,
  at most `maxVisible` at once. Only mounted for a DM or the Owner.

## Home (`features/home`)
- `AppShell`: bottom bar (a rail from 840 dp) with campaigns, compendium, dice, library and
  profile; each branch keeps its navigation stack and campaign screens open full screen on top.
  On a computer the desktop sidebar replaces the bar. Back from another tab returns to campaigns;
  on campaigns it leaves the app. The invitations badge uses the reserved gold.
- The profile tab lists account, app (appearance, updates, cache, server), administration and
  attributions. The server status row sits in a column that stretches children, so the spinner
  keeps its size beside the text. Attributions credit the rules content of each system and the
  OFL fonts; the icons are original work.

## Content packs (`features/content_packs`)
- A campaign enables packs of its system (`/api/v1/campaigns/{id}/content-packs`); the base pack
  is always on and ignored on save. A 400 carries `unknown-pack` or `missing-requirement`.
- Owners/DMs edit (section "Content and rules", with the system's rules section below); players
  see it read-only. The selection is a draft until saved and is shown with the packs it still
  requires so the user can enable them together.
- Translation packs come right after the packs they translate (after the last one listed when
  they translate several; `campaignPacksInOrder`), with the chip "Translation · es" and
  "Translates: …" instead of "Requires: …" (their targets are their requirements on the server).
- The setup page is the step right after creating a campaign.
