# D&D 5e module: level up UI

Folder: `characters/ui/level_up/`. Full-screen wizard at `/characters/:id/level-up`
(`LevelUpPage`), driven by `levelUpControllerProvider`.

## Pages
- One page per step: class (and automatic features), hit points, one page per choice and a
  review. `levelUpStepIcon` and `levelUpStepTitle(l, state, step)` name each page; the rail
  (`LevelUpProgressRail`) lets the player tap earlier pages to go back.
- Page spacing matches the creation wizard: 12 dp above the step title and 8 below.
- The wizard can be paused: the close button is always in the app bar and back works. The
  progress (class, step, hit points text and mode, selections) is a device preference per
  character (`levelUpDraftProvider`, `levelUpDraft:<characterId>`) for the target level; reopening
  restores it, a different target level discards it, and applying the level clears it. The app bar
  shows "step / steps" and the "To do" entry "step N of M".
- Steps with nothing to choose are neither shown nor counted: the hit points step is left out when
  the campaign allows only the fixed value (the review still lists it, without "Edit"), and so is a
  choice with no picks, nothing fixed and no known pick to replace (`asksNothing`).
- The error of a page is shown only after a failed "Next" for that page.
- Opening the wizard for a granted level tells the server the player saw it (`acknowledgeLevelGrant`,
  `POST /characters/{id}/level-up/seen`), only when the signed-in user owns the character. It is
  fire and forget: a failure (offline included) is dropped and the next opening sends it again. The
  "To do" entry opens the wizard, so it counts too; tapping the system notification only brings
  the app forward and is not told apart.
- On success the page celebrates and goes back to the session (or to the sheet when there is
  no campaign).

## Class page
- "You level up to N": the class that gains the level (the current one preselected; classes
  the character cannot take are disabled with the reason) and the features gained
  automatically. Auxiliary levels are listed apart: a single level taken once that counts for
  the character level.

## Hit points page
- The player rolls the hit die at the table and types the result (1..die), rolls it with the
  virtual dice or takes the fixed value (`fixedHitPoints`: half the die plus one, i.e. 4, 5, 6
  and 7 for d6, d8, d10 and d12).
- `hitPointsPreview(l, ...)` adds the Constitution modifier: "+ Con 2 = +7 HP". A level never
  gives less than 1 hit point.

## Choice pages
- `LevelUpChoiceStep` shows the option cards (`LevelUpOptionCard`): name, prerequisites (always
  shown when there are any), why the option cannot be taken (in the error colour), effects and
  description. Ineligible options are dimmed and inert.
- With the requirements one by one the chips say what is met and what is missing; without
  them the joined reason is shown.
- Lists with more than 8 options (and every spell list) get a search field; spell lists also
  get a level filter and "available now" only filters out what cannot be taken yet.
- Free-text choices (languages, tools) get one text field per pick.
- A choice that allows replacing a known pick ends with the known picks as chips; picking
  one raises the number of picks by one.
- A linked choice (`linkedTo`) shows a `LinkedChoiceLine`. `same`: the value taken from the
  linked answer (the ability of the feat, or the sibling's pick), locked; it is never sent.
  `within`: only the options whose `parent` is the linked answer (`isAvailableIn`); pruning
  drops a pick whose parent changed. The creation wizard does the same for the first class
  choices (`isOriginOptionVisibleIn`).
- An ability score improvement has two tabs: "Improvement" (+2 to one ability or +1 to two,
  never above 20, shown live) and "Feat" (feats with eligibility; when the feat raises one
  ability of several, the ability picker; feats that remove saving throw proficiencies ask
  which). With `alsoFrom`, the feats come first and then the options of each other set.

## Review page
- A summary per page with "Edit" to go back to it, the features gained at the new level, a
  note for classes that prepare spells and any error of the submission.
  `describeSelection(l, state, choice)` writes what was picked ("Defence", "+1 Str, +1 Dex",
  "Grappler (+1 Str)", "replaces X").
- "Confirm" lives in the bottom bar (`LevelUpBottomBar`).

## Sheet
- `CharacterChoicesSection` ("Choices" of the sheet) lists the choices made when levelling up,
  grouped by class level (with the class name once the character is multiclass), with the
  picked names. `describeCharacterChoice(l, choice, costOf:)` writes one choice, with the cost
  of the options that have one ("Serene strike (2 Ki)").
