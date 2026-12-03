# Characters (`features/characters`)

- The core handles characters, rest requests and change requests under `/api/v1`; the sheet
  routes of each game system live in its own repository. The cache key of a character is the root
  of everything cached for it (sheet and inventory).
- `campaignCharactersChangedProvider` changes whenever the characters of the campaign may have
  changed (a realtime event, a resolved rest request). Views of a game system that derive from
  the characters (the party of the DM table) watch it, so the core refreshes them without
  knowing them.
- A portrait ring is a 2 px `rune` circle. Owner and DM can change the portrait.
- `CharacterPermissions`: the DM edits in any state; the owner edits in Draft or sends a request.
  Without the campaign loaded the user counts as a plain player.
- Heights and weights are free data without mechanical effect. They are stored in inches and
  pounds and shown in imperial units with the metric value beside, rounded. `measureError` takes
  the label and unit from the caller (the wizard of a game system) and composes the sentence
  with the catalog.

## Character page
- Two main views, "Combat" (the combat view of the game system, nothing above it) and "Detail"
  (header with status and actions over `CharacterDetailTabs`). The main view and the last
  sub-tab are remembered per character (`character.<id>.mainView` and `character.<id>.tab`); with
  nothing stored the page opens on "Detail".
- The rolls of the whole page (also the combat tab) reach the DMs as this character's
  (`ActivityScope`).
- On a short screen (a phone in landscape) the app bar scrolls away with the content of each
  view and comes back when the user scrolls up a little; in portrait it stays over both views.
  Each view carries the app bar in its own scroll: combat floats it with the status of the
  character, "Detail" with its header.
- In the detail pane of the desktop the two tabs sit at the start instead of each taking half of
  a wide pane, and the header skips the headline when the app bar already has it.
- The dice button sits in a dock under the content so it never covers a control of the sheet; on
  a short screen it floats instead.
- `CharacterDetailTabs` builds a new controller when the game system of the campaign is known
  and brings other sub-tabs; the old one is disposed after the frame. Its transparent material
  makes the ink of the tiles paint there and not under a coloured host background. The player
  session adds a first "Session" sub-tab.
- The header puts the portrait, the identity and the buttons in one row; when the buttons do not
  fit (a phone, a large text) they go under the identity.

## Characters tab
- The server lists to a player their own characters (drafts included) and the other players'
  active ones, never NPCs. The tab shows them in two sections: "Your characters" (they open, with
  class, level and hit points) and "The party" (name, class and player; they do not open).
- The DM sees every character: player characters first, then the NPCs under their own header.
- `FakeCharactersRepository.listByCampaign` applies the same rule unless `isDm` is set.
