# Product
<!-- impeccable:product-schema 1 -->

## Platform
adaptive: Android (phone and tablet, the players' main device) and the Flutter desktop client on
Linux (the DM's main device, [ADR 0014](docs/ADR/0014-flutter-desktop-client.md)).

## Users

- **Player at the table.** Carries their character on their phone, in hand or face up among dice,
  sheets and food, and glances at it for two or three seconds between rolls; the focus is on the
  table, not on the screen. It may be their first game or their tenth campaign.
- **DM.** A desktop or laptop open for the whole session (approvals, maps, messages, combat) and
  sometimes a TV or projector in view of everyone. Sessions of three to five hours.
- **Administrator.** Sets up the instance, creates the accounts, uploads PDFs and content packs.
  Often the DM.
- The app is meant for **any group** that sets up its own instance: first use and new players matter
  as much as the veteran DM.

## Product Purpose

Self-hosted companion app for in-person tabletop campaigns (today, D&D 5e SRD 5.1). It carries for
the player what is **mechanics to remember or track** (numbers, resources, spells, inventory,
level) and leaves the role-play at the table: the semi-automatic character sheet, combat,
inventory, lore, maps, sessions and the DM table. Success: during the session nobody looks away
from the table for more than a few seconds to know or change something, and the DM controls what
is revealed and what is approved.

## Positioning

It is not a virtual tabletop or an online game: it accompanies a physical table. The virtual only
comes in when it feeds the automation (the result changes the numbers) or takes a memory load off
the player. The DM approves whatever is not combat self-tracking, decides what reaches the TV and
what players see, and every value with a bonus explains its origin. Self-hosted, open source and
multi-system (a generic core with a module per game system and private content packs).

## Operating Context

- Sessions of several hours, often at night and in **low light**: dark mode is the main one (the
  app follows the system mode by default).
- The server is on the local network, a VPN or the group's own domain; no third-party service
  delivers the alerts. Each user configures the server URL; the Android app installs from a direct
  APK.
- The connection comes and goes: offline, the app is read-only on its cached data.
- Real game content: the SRD plus the administrator's private **content packs** (third-party
  supplements with 20 or more classes of 55–65 features, option lists of 16–18 items and hundreds of
  spells and items, with long texts in English and an optional translation in the pack). The
  interface has to scale to that density. Measured length of descriptions: feats with a median of
  ~580 characters and up to ~3,000; class features with a median of 365 and up to more than 8,000;
  spells with a median of ~500. Cards truncate and the full text is read separately.
- Conditions: a large supplement has hundreds of structured requirements (level, prior options,
  subclass, race, abilities, alternatives), 205 resources with recharge, 50 formulas over abilities
  and levels, and 94 sheet modifiers of 18 kinds. Spell activation conditions, by contrast, exist only
  as prose: the app distinguishes what it can evaluate from what the table decides. This holds for any
  system, not just 5e.
- Real-time campaign events (SignalR) that only notify; the client fetches again over HTTP.
- Both clients use Material 3; the desktop adapts the layout (sidebar, tabs, two panes, shortcuts),
  not the visual language. The table display (TV or projector) is a second window that only shows
  what the DM sends with "Bring to the table".

## Behaviour Commitments

1. **Never open a screen on its own.** An event is told (in-app notice; in the background a sound
   and a system notification) and what it leaves to do goes to "To do"; the player decides when to
   open it.
2. **Everything pending can be paused.** No wizard blocks back; what was started is kept and
   resumed.
3. **Alerts work with the app open and in the background** while the server is reachable. With the
   app in the foreground the screen tells it and no system notification is raised. On Android a
   permission screen asks for notifications once at start after signing in; "Not now" brings it
   back once more, then never. "Alerts and sounds" in Profile holds a switch per event, the app
   volume, the game cues at a lower volume of their own, pack sounds (off by default) and
   vibration.
4. **What your class spends, one tap away.** The play screen shows the class's own resources and
   the panels its content declares: uses as boxes, counters, amount and dice pools, states that
   are on, a target, stored rolls and casting that pays hit points.
5. **The session never strands you.** When it cannot be renewed, a sheet over the current screen
   offers to sign in again or to keep viewing offline, and signing in returns to the same place.
6. **The DM knows what arrived.** What the DM sends (a granted level, a secret message) shows its
   delivery state in "Sent to the table": Sent · Seen · Completed for a level, Read for a message.
7. **No empty steps.** The creation and level-up wizards leave out steps with nothing to choose,
   and creation asks for the subclass when the class gets it at level 1.

## Capabilities and Constraints

- See [docs/guidelines.md](docs/guidelines.md): permissions (Admin/User; Owner/DM/Player),
  `ChangeRequest`, combat self-tracking without approval, rests requested by the player and approved
  by the DM, level granted by the DM.
- Rules content in English (SRD and packs); the interface is in **English by default with a Spanish
  translation**. The system terms the UI shows often (classes, races, damage types, properties,
  mundane weapons and armour, conditions) come from a glossary in the interface language, with the
  original dimmed in the detail view ([ADR 0013](docs/ADR/0013-spanish-glossary.md)).
- Money is one amount in gold (gp) with the coin breakdown a tap away; distances and weights in
  metric or imperial as the user picks (metric by default in Spanish).
- Nothing copyrighted by Wizards of the Coast in the repository; CC-BY 4.0 attribution of the SRD is
  mandatory.

## Brand Commitments

- Name: **OpenTRPG**. "TRPG" is the term of Japanese origin for *tabletop RPG*; the brand must make
  that relationship clear.
- **A fantasy identity that is unmistakable**: it is an app for playing tabletop RPGs with real
  players, not a banking or productivity app. No sober greys with a timid accent. The default look
  is the dungeon notebook (see [DESIGN.md](DESIGN.md)).
- Own icons drawn in the project (`app/assets/icons/`), always beside their text: tabs, dice
  buttons, typed rows and families for conditions, damage types, abilities, schools of magic, item
  categories, action types and class panel blocks. SIL OFL fonts bundled.
- Own brand mark, launcher icon and sounds, made in the project (`app/assets/brand/`,
  `app/assets/sounds/`).

## Evidence on Hand

- There are no testimonials, users or metrics: do not invent them.

## Product Principles

1. **The table first**: the app is consulted at a glance and closed; it never competes with the game.
2. **Every number is explained**: no `+X` without its breakdown one tap away.
3. **The DM decides what is revealed**: nothing reaches the players or the TV without their action.
4. **Scale to real content**: design for the level 12 character with a supplement, not for the
   level 1 example.
5. **Clear for the beginner, fast for the veteran.**
6. **One language per screen**: nothing half translated, and an internal id is never shown.

## Accessibility & Inclusion

- WCAG AA in every colour combination (verified by a test in every palette and style).
- Low-light use: dark by default at night, no large bright surfaces (notices included).
- 48 dp touch targets; text that respects the system font scale without truncating critical labels.
- No event is told only by sound or only by colour.
