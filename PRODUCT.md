# Product
<!-- impeccable:product-schema 1 -->

## Platform
android

## Users

- **Players** in an **in-person** tabletop RPG game: each one carries their character on their
  phone, in hand or resting on the table, among dice, sheets and food. They glance at the app between
  rolls; the focus is on the table, not on the screen.
- **DM**: besides the phone, uses a laptop or tablet to run the game (DM desk, maps, approvals) and
  sometimes a TV or projector in view of everyone.
- The app is meant for **any group** that sets up its own instance: first use and new players matter
  as much as the veteran DM.

## Product Purpose

Self-hosted companion app for in-person tabletop campaigns (today, D&D 5e SRD 5.1): the
semi-automatic character sheet, combat, inventory, lore, maps, sessions and the DM desk. Success:
that during the session nobody has to look away from the table for more than a few seconds to know
or change something, and that the DM controls what is revealed and what is approved.

## Positioning

It is not a virtual tabletop or an online game: it accompanies a physical table. The DM approves
whatever is not combat self-tracking, decides what reaches the TV and what players see, and every
value with a bonus explains its origin. Self-hosted, open source and multi-system (core + modules).

## Operating Context

- Platforms: Android (phone and tablet) and the DM's Flutter desktop client on Linux (Windows and
  macOS later, ADR 0014). Both use Material 3; the desktop adapts the layout (rail, two panes,
  shortcuts), not the visual language.
- Sessions of several hours, often at night and in **low light**: dark mode is the main one.
- Android phones with a direct APK; each user configures the server URL. Offline, read-only.
- Real game content: the SRD plus the administrator's private **content packs** (third-party
  supplements with classes of 55–65 features, option lists of 16–18 items and hundreds of spells and
  items, with long texts in English). The interface has to scale to that density. Measured length of
  descriptions: feats with a median of ~580 characters and up to ~3,000; class features with a median
  of 365 and up to more than 8,000; spells with a median of ~500. Cards truncate and the full text is
  read separately.
- Conditions: a large supplement has hundreds of structured requirements (level, prior options,
  subclass, race, abilities, alternatives), 205 resources with recharge, 50 formulas over abilities
  and levels, and 94 sheet modifiers of 18 kinds. Spell activation conditions, by contrast, exist only
  as prose: the app distinguishes what it can evaluate from what the table decides. This holds for any
  system, not just 5e.
- Real-time campaign events (SignalR) that only notify; the client fetches again over HTTP.

## Capabilities and Constraints

- See [docs/guidelines.md](docs/guidelines.md): permissions (Admin/User; Owner/DM/Player),
  `ChangeRequest`, combat self-tracking without approval, rests requested by the player and approved
  by the DM, level granted by the DM.
- Rules content in English (SRD and packs); the interface is in **English by default with a Spanish
  translation**. The system terms the UI shows often (classes, races, damage types, properties,
  mundane weapons and armour, conditions) come from a glossary in the interface language, with the
  original dimmed in the detail view (ADR 0013).
- Nothing copyrighted by Wizards of the Coast in the repository; CC-BY 4.0 attribution of the SRD is
  mandatory.
- Desktop client: Flutter desktop on the same packages (ADR 0014), Linux first; the table display (TV
  or projector) is a second window that only shows what the DM sends with "Bring to the table".

## Brand Commitments

- Name: **OpenTRPG**. "TRPG" is the term of Japanese origin for *tabletop RPG*; the brand must make
  that relationship clear.
- **A mystical, fantasy palette that is unmistakable**: it is an app for playing tabletop RPGs with
  real players, not a banking or productivity app. No sober greys with a timid accent.
- Own icons drawn in the project (`app/assets/icons/`); SIL OFL fonts bundled.
- There is no logo or launcher icon of its own (the current one is Flutter's default).

## Evidence on Hand

- Screenshots of the rendered app and design critique in `.impeccable/critique/`.
- There are no testimonials, users or metrics: do not invent them.

## Product Principles

1. **The table first**: the app is consulted at a glance and closed; it never competes with the game.
2. **Every number is explained**: no `+X` without its breakdown one tap away.
3. **The DM decides what is revealed**: nothing reaches the players or the TV without their action.
4. **Scale to real content**: design for the level 12 character with a supplement, not for the
   level 1 example.
5. **Clear for the beginner, fast for the veteran.**

## Accessibility & Inclusion

- WCAG AA in every colour combination (already verified by a test).
- Low-light use: dark by default, no large bright surfaces.
- 48 dp touch targets; text that respects the system font scale without truncating critical labels.
