# D&D 5e module: character sheet screens (`characters/ui`)

## Sheet tabs
- `character_tabs.dart` only re-exports the tabs (`SummaryTab`, `SkillsTab`, `TraitsTab`, `SpellsTab`),
  `OverrideMark` and the helpers other folders import (`titleFromSpellIndex`, `raceSpellClassIndex`,
  `spellcastingLabel`).
- `OverrideMark`: the note of an override on long press; it renders nothing for values that were not
  overridden.
- Summary: abilities, combat grid, size, class save DCs, companion, saving throws, defenses, item
  enhancements, breath weapon and item effects. The state of the moment (current and temporary hit
  points, inspiration) closes the combat grid so its rows stay balanced (3 x 3 on the phone).
- The ability cards shrink their content (`FittedBox`) instead of overflowing the fixed grid tile.
- Skills: tap rolls, long press asks for advantage or disadvantage first. Constitution has no skills,
  so the groups follow the SRD sheet order.
- Spells: racial spells (`classIndex == 'race'`) and spells granted by a feat, option or subclass with
  their own ability get their own section. A granted spell with casts per long rest reads them from
  the resource `<entry>.<spell>`.
- Features: the server evaluates the class and subclass features. The ones not reached yet are dimmed
  with what they need; descriptions come from the cached class detail of the catalog, not from the
  character (pack features run to thousands of characters).

## Sheet editor
- A class row offers the subclass from the catalog's `subclassLevel` of that class (or while one is set).
- `SheetEditorForm` sends only the fields the user changed, so a change request shows exactly what
  the player wants to change. The state is split in mixins on the State: fields, patch building,
  actions and one mixin per group of sections (identity, classes, proficiencies, overrides).
- Manual hit point mode keeps its maximum as the `hitPointsMax` override, started from the value the
  sheet has now; the overrides list hides that row.
- The main class marks its saving throws when chosen (still editable afterwards).
- Raising the level here skips the level-up choices; a hint points to "Level up".
- Height and weight are changed by the owner without approval; an empty field clears them.
- Only the DM, or the owner of a draft, decides what is prepared; a player prepares through the
  prepare spells page.
- The point buy dialog is a 27-point helper (every score starts at 8) that pops the base scores or
  null; the fields stay editable afterwards.

## Pending and optional pages
- These pages and the level-up wizard never open by themselves and never block back: each has a close
  button (`WizardCloseButton`) and is reached from its "To do" entry (`dnd5ePendingItems`: level-up,
  invalid choices that are not content notices, spell preparation, rest rolls).
- Rest rolls (`/characters/:id/rest-rolls`): one field per die of each resource that asks for a roll
  after a rest, each 1..die, typed or rolled with the virtual dice.
- Prepare spells (`/characters/:id/prepare-spells`): per class that prepares, up to the class maximum
  (the spellbook for wizards).
- Invalid choices (`/characters/:id/invalid-choices`): options and feats whose prerequisites no longer
  hold, whose content pack the campaign disabled, or that a pack update removed or changed
  (`content-removed`, `content-changed`; `InvalidChoice.contentUpdated`), or that sit outside a linked
  choice's new answer (`linked-choice-changed`; `InvalidChoice.linkedChanged`), must be replaced. The notice and the intro say which case applies.
- Content notices (`InvalidChoice.isContentNotice`, `kind: "content"`) share the summary card
  (`InvalidChoicesNotice`) but never add that page to "To do": `ContentNoticeRow` shows the type label, the reason
  and, for `content-removed`, where to fix it (sheet editor, spell list, companion, inventory); a
  `content-changed` row has a "Got it" button that calls `content-notices/acknowledge`, disabled offline.
  The Replace button only shows when there are real invalid picks.
- Retraining (`/characters/:id/retraining`): every Ability Score Improvement or feat chosen at a level
  can be chosen again. DMs and the owner of a draft change it at once; the owner of an active
  character sends it to the DM. Each one is headed by the server's `label` ("Level 4 of <class name>").
- Spell picker: full-screen catalog search filtered by class and by the highest spell level the class
  can cast; the wizard narrows it with `minLevel`, `maxLevel` and `limit`. Its title defaults to the
  catalog text when none is given.
- Origin choices: the same option cards as the level-up choices. Draconic ancestry options show the
  resistance they give; cantrip options count as spells of level 0 so their card opens the spell.
- `StepRail`: every dot sits in a 48 dp cell that is all touch area. When the steps fit, the cells
  share the width; when they do not, the row scrolls sideways and keeps the current step in view, with
  a fade at the edge that hides steps.

## Class colour
- `class_theme.dart` keeps only the SRD class names and icons; the colour comes from the catalog
  (`ClassSummary.color`, the pack's `color`) through `classColorsProvider` (every imported class).
- `classAccent(context, ref, index)` paints the class icon (headlines, party and encounter rows,
  level-up and wizard class cards) and the stripe of the class panel (`CombatGroup(stripe:)`). It is
  the declared colour moved towards the text colour until it reaches 3:1 on the cards
  (`readableClassAccent`), or the palette accent without a colour or with class colours off. It
  never recolours the theme, so buttons keep the palette accent.
