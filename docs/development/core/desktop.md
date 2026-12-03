# Desktop shell (`features/desktop`)

- `desktopUiProvider` is true only on the desktop host (`opentrpg_desktop`); the phone keeps its
  bars. `DesktopGate` shows the shell only when signed in on a computer.
- Every tab has its own router, so a map, a sheet and the lore stay open side by side and keep
  where they were. The routers are created lazily, disposed after the frame once their tab
  closes, and the tab in front gets its focus back. The router must not be built while the
  workspace is a provider being built, hence the microtask in the listener.
- The workspace of a user (tabs, active tab, campaign of the sidebar, folded sidebar) is kept in
  `shared_preferences` per user id, so it survives a restart and each user who signs in on the
  device has their own. A save that cannot be read starts afresh. Closing the last tab leaves
  Campaigns.
- The campaign of the sidebar is the one of the tab in front, or the last one a tab was in.
- The sidebar groups its places under small-caps headers (`desktopSidebarSections`): Game (DM
  table or My session, Combat and map for the DM, Characters), World (Maps, Lore, Sessions,
  Journal), Trade (Shops when the system uses money, Items), Reference (Codex, Library, Dice)
  and Campaign (Members, Settings). Without a campaign only Reference shows. Library is one entry:
  in a campaign it opens the library with the documents the DM recommends, otherwise the instance
  library. Folded, a header is a thin rule.
- Names agree everywhere: the sidebar entry, the tab label and the screen title say the same
  ("Combat and map" for the map table, "Items" for the campaign item catalog, "Packs" for the
  content packs in Administration and in the campaign).
- The change requests of a campaign are "To approve" for the DM and "Change requests" for a
  player, in the tab (`playerLabel` of the location) and in the screen title alike.
- Click on the sidebar opens in the tab in front; Ctrl+click or the middle button opens a new
  tab; the right button offers both. Keys: Ctrl+T, Ctrl+W, Ctrl+Tab and Ctrl+Shift+Tab, Ctrl+1…9
  (9 is the last), Ctrl+B folds the sidebar.
- The sidebar lays out at its final width while the width animates and clips, so the words never
  squeeze into the folded bar.
- Tab labels come from `describeLocation` (kind of page) until the name of the map, entry,
  character or campaign loads (`desktopLocationLabel`). The place of a location decides what
  the sidebar highlights.
- `DesktopShellScope` lets a page ask the shell to open a location in a tab; without a shell
  (phone) `openLocation` pushes on top of the page. The navigator of the tab in front is exposed
  to what the app shows over everything (the update dialog).
