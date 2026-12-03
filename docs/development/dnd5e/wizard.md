# D&D 5e module: character creation wizard

Folder: `characters/ui/wizard/`. `CharacterWizardPage` creates a character step by step
(name, race, class, abilities, background, personality, origin choices, starter feat,
equipment, spells and a review). A DM can preselect the owner (`ownerUserId`).

## Frame
- `WizardStepInfo` gives each step its title (`titleOf(l)`), icon and review error. The origin
  step is named by the controller (`originStepLabel`: race and background, the class, or
  both); `titleIn(l, state)` resolves it.
- Review errors read "<step>: <error>" with the first letter of the error in lower case,
  unless it starts with a name ("Fighting style: ...") or an acronym.
- `wizardStepError`: the review shows the first invalid step; any other step shows its own
  error once the user tried to leave it (not while the origin choices load).
- A step with nothing to choose (spells for a class that picks none at level 1, the origin
  choices while nothing asks) is neither shown nor counted, like in level-up: the rail and
  "Step N of M" cover only the steps that remain, and M follows the race, class and background.
- The personality step is optional: leaving it incomplete only warns on "Next".
- A failed save of the origin choices is kept as the page error; validation errors are
  recomputed live. A failed creation shows the server's own explanation first and the generic
  text only when it gave none.
- Pages sit in a `ClipRect` so no card slides under the step title (12 dp above, 8 below).

## Steps
- Race and class: cards (`WizardChoiceCard`) with the info button next to the selection mark.
  Auxiliary classes are never offered at creation. No icon on races: the same hood on every
  race said nothing. The class step asks for the subclass when the catalog gives the class a
  `subclassLevel` of 1, as level-up does at that level; no class index is special. The
  subraces open indented right under the chosen race's card.
- Abilities: method selector plus one row per ability. The standard array and rolled values
  are assigned through a dropdown that offers only the free slots (so equal rolls stay
  distinguishable). Rolled values are typed (4d6 drop lowest) or rolled with the virtual
  dice, one by one or all six.
- Background: the background, the class skills (counter turns red after a failed "Next") and
  the languages (fixed ones are locked and come from the race).
- Personality: each block can be rolled, picked from the table of the background or written;
  an optional table of the background becomes the background detail.
- Origin and starter feat: the same option cards as the level up; required choices block
  "Next".
- Spells: cantrips and level 1 spells with `n/max` counters, only when the class casts at level 1
  and has something to pick. The maximums come from the catalog: the level 1 cantrips and spells
  known, the starting spellbook (`spellbookStartingSpells`) or the prepared spells
  (`preparedAtLevelOne`: its base plus the modifiers of its abilities, minimum 1). A spellbook
  class also picks the prepared spells among the book.

## Equipment
- With structured starting equipment the player picks the kit (class and background choices)
  or rolls the starting gold; free items are always available below.
- An option with `proficiencies` ("chain mail (if proficient)") is hidden, and a pick of it does
  not count, unless one of them is a class proficiency (its name as a key: "All armor" is
  `all-armor`), a race or subrace `grants` armor or weapon, or the chosen subclass grants one at
  level 1 (`Subclass.grantedProficiencies`, from `levels[].grants`).
- The texts of an option come from `equipment_phrases.dart`: the label translated when the
  glossary knows it, otherwise the option composed from its categories and items
  ("a martial weapon and a shield"), otherwise the label as the content gives it. The
  composed title keeps the original label under it.
- Gold: the player rolls the class wealth dice and types the result; the preview multiplies it.
  The background kit can be kept with the gold.
- Trinket: roll 1d100 and type the result; with a trinket table the item is shown like the
  other lines, without an entry the player describes it. Optional.
