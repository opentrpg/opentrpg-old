# D&D 5e module: encounter

## Fight data
- Models are hand-written for `/api/v1/systems/dnd5e/campaigns/{id}/encounter` (at least DM).
  Parsers are tolerant: a missing field falls back to a neutral value. Every write answers with
  the whole fight.
- A combatant is a creature of the compendium or a character of the campaign. A character
  without owner is an NPC. Players' characters are always allies; creatures start as enemies and
  NPCs as neutrals, and only those two can change attitude.
- Several characters join in one write (`characterIds`); those already fighting are skipped, players
  join as allies and NPCs as neutrals.
- `initiative` is null until it is rolled. A player reads their own combatants
  (`GET …/encounter/mine`: id, character, name, initiative, bonus, whether it is their turn) and
  sets their initiative total (`PUT …/combatants/{id}/initiative`, -20 to 99); a DM may set
  anyone's there too. Every write raises `encounter.updated`, which reloads the DM's fight and the
  player's own view (`ownEncounterProvider`). `isDown` means 0 hit points: a creature is dead, a
  character is dying.
- A hit point change (`HitPointsChange`): a negative `delta` is damage (temporary hit points
  first), a positive one is healing; `grantTemporary` does not stack (the higher stays);
  `setCurrent` and `setTemporary` carry exact values for an undo.
- Ending the fight removes monsters and the NPCs that are not allies; the allies stay without
  initiative for the next fight. Clearing it removes everyone. Both drop the undo history.
- A fight is under way (`IsUnderway`) when a turn started, an initiative is set or someone other
  than an ally character takes part. Only then does `…/encounter/mine` list the player's
  combatants, so the allies left after the end are not asked for initiative until the next fight.

## Hit point entry
- The field takes `-7` (or `−7`) for damage, `+5` for healing and `t8`, `t+8` or `+t8` for
  temporary hit points. A bare number takes the button pressed. Spaces are ignored; zero,
  anything else or more than 999 is rejected.
- A sign wins over the button, except when they disagree: then the button is the explicit
  choice of the DM.
- `applyHpEntry` applies the 5e rules before the server answers: damage takes temporary hit
  points first and stops at 0, healing stops at the maximum and never restores temporary hit
  points, temporary hit points do not stack.
- `EncounterController.applyHp` changes several combatants in one write and records how to
  undo it (the exact previous values, at most 30 entries). The description of each change is
  built with the localization catalog when it is made, so it keeps the language of that moment.
- Changing a character refreshes its sheet, the campaign list and the party.

## Frame
- `EncounterFrame` is the fight around a centre widget (the map table, or a notice on the
  encounter page). Its state is a chain of mixins: state and primitives, persistence, tools,
  dock layout, actions, keys, windows, panels.
- On a wide screen (900 dp) the tools float over the map as windows opened from the bar of tools
  on the left edge: initiative, characters, documents, quick NPC, images and rolls. The
  initiative starts open when there is a fight. On a narrow screen the initiative takes the
  place of the map. Nothing of this reaches the table (TV or projector): only "Bring to the
  table" does.
- Windows open out of the way of the islands of the map. Defaults: the initiative on the left
  below the maps, the characters and the NPC beside it, documents and images on the right
  below the table island, rolls beside the initiative.
- Keys: T next turn, Shift+T previous, Shift+I rolls the initiative of monsters and NPCs (I
  alone on a narrow screen), Esc clears the selection, then closes the focused window in front.
  On a wide screen I, P, D, G, M and H open or close their window. Single keys do nothing while
  a text field has the focus.
- A click on a tool opens it in front, brings it to the front when it is behind another one, or
  closes it when it is already in front. A click on the map takes the focus away from the
  windows.
- The pin docks a window below the others in one side panel (the side nearest to where it
  floats; one panel only, so the map shrinks once). Released, it floats again where it floated.
  Dividers change the width of the panel and the height of the windows. Short windows (the
  NPC) keep their natural height; the lists share the rest by weight, none below its minimum.
- The floating initiative takes the height there is: it reaches down to the free space above the
  bottom island and follows the window when it grows. A height the DM drags by hand is kept
  (`fixedHeight`). Its list scrolls the active turn into view when the turn moves, when the order
  changes (rolls, typed initiatives) and when the panel changes height.
- On the wide table the fight controls of the initiative are an `InitiativeToolbar` of two 36 px
  rows: previous turn, the turn pill and next turn; then the attitude filter (`dense`), roll
  initiative and end combat as icon buttons with tooltips, and an add menu (monster, whole party).
  Rows have 4 px padding with the hit point bar under the name, so seven rows fit at 1600x900
  (a test keeps the controls within 140 px). The phone layout keeps the full buttons.
- Every window remembers, on this device and for the campaign, where it floats, its size,
  whether it was open and whether it was docked (`table.<campaign>.window.<tool>`), and the side
  panel widths and order (`table.<campaign>.dock`). A bad value is dropped. A stored layout
  with panels on both sides merges into the initiative one.
- The "?" of the bar is highlighted the first time the DM opens the table on the computer
  (`table.helpSeen`).
- The selection: click selects one (and on a phone opens a bottom sheet), Ctrl or Meta adds,
  Shift selects a range from the last click. One selected combatant shows its sheet on the
  right; several show one hit point change for all of them. Rolling initiative uses d20 plus
  the bonus for creatures and NPCs; the players type their own total on their phone, or the DM
  writes it on their row.
- A missing initiative shows in gold (`ReservedGold`, `GoldReason.pending`) on its box, and a
  player's row says it waits for their roll instead of the attitude.

## Adding combatants
- "+ Whole party" lists the active characters out of the fight: the players (with an owner)
  checked, then the NPCs unchecked. One confirm adds the chosen ones in a single request, so the
  fight does not reorder while the DM chooses. "+ Monster" opens the creature search. An empty
  fight's "Add the party" (or "Start combat") adds every player at once without asking.

## Creature search
- The monster list matches the shown name, the original name and the type, accent folded
  (`matchesAnyName`), plus what the server finds for the same text a moment after typing
  (`creatureSearchProvider`): the server matches every language a pack or a translation pack
  gives, so a Spanish name finds the creature with an English device and the other way round.
- Each result says where it comes from: the pack name, or "SRD" for the base catalog
  (`builtInSourceLabel`).

## Windows
- Characters: the players first, then the NPCs, with class, level and hit points. A click opens
  the sheet in a new tab; the "+" adds one who is not fighting.
- Quick NPC: a name and a race made up at once. "Another" makes another pair (with the race
  locked, only a name). Save creates the NPC without owner with that race, activates it (an NPC
  without a class enters play with the hit points of a commoner, decided by the server) and,
  with a fight going on, can also add it. The class, place and abilities are left for its sheet.
- Images: pictures of this computer for the projector. The list stays on this device for the
  campaign and nothing goes to the server. It never turns the projector on. A tap on the image
  on the table takes it off: the previous map comes back, or the waiting screen. The scene id
  is `image:` plus the path.
- Names of the quick NPC come from the `npcNames` tables of the enabled content packs
  (`NpcNameGenerator`): syllables per race and optional family names. A race without a table of
  its own takes the generic one. The generator takes a random source so tests get fixed names.
