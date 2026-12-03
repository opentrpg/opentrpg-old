# Campaigns (`features/campaigns`)

## Roles and data
- `CampaignRole` is declared from highest to lowest privilege, so `index` compares them (Owner >
  DM > Player). Its labels live in `campaign_role_labels.dart` (`label` follows the device
  language, `labelIn(l10n)` takes the catalog of the widget).
- `campaignRoleCacheProvider` remembers the role of the user in every campaign seen (list or
  detail). The router reads it synchronously to keep each user in the campaign views of their
  role (`campaignModeRedirect`). It is rebuilt on a server switch or a new session
  (`appSessionEpochProvider`).
- Controllers rethrow errors so the UI shows them (with a retry button) instead of retrying
  silently. After a mutation the whole campaign comes back from the server: the members already
  loaded are kept in case the answer omits them. The list of campaigns, the member count and the
  "next session" card of the home page refresh with every membership change.
- The campaign card on Home tells a DM how many players there are and a player the names of all
  their characters there, active ones first.
- Archives (`.otrpg`): a multipart body can be sent only once, so it is rebuilt per attempt; the
  interceptor refreshes the token on a 401 but cannot replay a consumed body, hence one more
  attempt with the new token. The server explains a rejected archive in its `detail`, which is
  shown as is.

## Campaign frame (`CampaignShell`)
- The app bar always offers the way back to Campaigns, however the campaign was opened. System back
  goes first to the tab of the role and then leaves the campaign, never closing the app.
- The only visible action is the one the role uses most (approvals for DMs, messages for players);
  the rest live in the overflow menu. The bar of the role is hidden while the role is unknown.
- The title takes a second line before it is cut, and the toolbar height is measured from the
  text (`CampaignTitle.heightFor`) so a name of about 35 characters fits at 400 dp, also at 1.3x.
  The space beside the title is narrower than the standard one for the same reason.
- While mounted it keeps the realtime connection of the campaign open and notifies players of a
  forced rest, a secret message or a resolved change request ("The DM accepted/rejected…", built
  from four sentences so every language orders the words its own way). Offline, or when the
  character is not theirs, the sheet shows the outcome when it loads.
- Counts that wait for a decision use the gold of the badge theme (`ReservedGold`).
- On a computer the sidebar of the desktop has Campaigns and the places of the campaign, so the
  bar of the role and the back arrow are omitted there.

## Dialogs
- Membership dialogs stay open while the request runs, so an error (such as the 409 of a player
  who still owns characters) shows inline; a 409 carries the explanation of the server.
- The user search in "Add member" invalidates any in-flight request so a late answer cannot
  repopulate the list.
- From 1200 dp the entry, the map or the sheet opens beside the list (`ListDetailLayout`); the
  library has its own page with app bar and filters.
