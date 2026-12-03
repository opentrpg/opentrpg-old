# D&D 5e character application layer

Notes for `OpenTrpg.Systems.Dnd5e.Application/Characters`. Large classes are split into partial
classes by responsibility (`LevelUpPlanner.*`, `OriginChoicesPlanner.*`, `CharacterSheetService.*`).

## Who may act

- Combat tracking and class actions (panel rows run through `POST …/class-actions`) are open to the
  owner and the DMs, with no approval and in any status. The DM alone gives inspiration (up to the
  campaign's maximum); players only spend it.
- Spell preparation is a game operation like resources: no DM approval. Saving it clears
  `Character.SpellPreparationPending`. A level in a class that prepares spells (the first one with
  slots included, such as paladin 2) makes the app force the preparation screen.
- Retraining (changing an ability score improvement or feat taken at an earlier level): DMs and the
  owner of a draft change it at once; the owner of an active character asks the DM through a
  `RetrainChoice` change request.
- Counters: `CounterEvents.RaiseAsync` adds to every counter of the character that listens to the event,
  using the encounter round when the character is a combatant. `EntityDamage` raises `DamageTaken` on every
  damage path (own damage, forms and vehicle shares); the encounter's hit points raise `DamageDealt` for
  `sourceCharacterId`; `CounterHandler` serves the manual value and the player events; the panel `counter`
  effect adds its rolled formula. The encounter's turn resets idle counters when a round starts.
  `CounterActionHandler` runs a counter action: it recalculates the sheet (which syncs the action's automatic
  resource), checks the sent `value` against the resolved range like the panel effect, spends one use and adds.
- Companions: several are allowed, of any catalog creature type, chosen through a subclass feature
  with a companion rule. Only a DM removes one through the single-companion route. `CompanionPlanner`
  builds a `CompanionOwner` (character, sheet, grant) once and reuses it for every stat. Improvements
  earned are the owner's ability score improvement choices created after the companion; a player may
  only add points, taking them back is for a DM.

## Choice flows

- Origin choices (race, subrace, background and the level-1 choices of the first class, source
  `class`) travel in one flow. The starter feat is offered at level 1 when the campaign enables it;
  an answer already given stays visible. Every option carries a description: the catalog text or one
  built by `OriginOptionDescriptions`.
- A proficiency the character already has from elsewhere cannot be picked again, but the picks of the
  same choice stay valid. Feats that stop being picked lose their granted spells (`ChoiceGrants`);
  choices of an option that is no longer picked stop applying.
- Level-up: `GET /characters/{id}/level-up` returns the plan for one class and `POST` applies it with
  the rolled hit points and the answers. Invalid options and feats are swapped first, at the class
  levels they had. Expertise is applied last because it doubles skills picked or granted in the same
  level-up. A choice of an option only applies when that option is picked in the same level-up.
- Level grant delivery (`LevelGrant`, table `LevelGrants`): each grant leaves a row with the granted
  level, who and when, `SeenAt` and `CompletedAt`, which outlives the character's pending fields
  (`LevelGrantLog`). Revoking deletes the open row; a level-up that clears the pending level stamps
  `CompletedAt`. `POST /characters/{id}/level-up/seen` (the character's player only, 403 for others,
  204 always, also with no open grant) keeps the first `SeenAt` and sends `levelUp.seen` to the DMs
  and the Owner only the first time. `GET /systems/dnd5e/campaigns/{id}/party/level-grants?limit=`
  (DM, 10 by default, 1-50) lists the rows newest first with the character name. The rows travel in
  the campaign archive (`levelGrants`).
- Invalid choices (options and feats whose prerequisites no longer hold) must be replaced; the player
  sees them in "To do" and every level-up swaps them first.
- Content notices: the sheet detail adds to `invalidChoices` one `kind: "content"` entry per class,
  subclass, race, subrace, background, spell, companion creature or catalog item the character uses
  and that has a content snapshot (`CharacterSheetService.ContentNoticesAsync`, then
  `ChoiceValidity.ContentNotices`). Present in the catalog means `content-changed`, missing means
  `content-removed`; items ask the pack's element map (`ICatalogRepository.ListPackElementIndexesAsync`)
  because a used item keeps its template. A removed notice clears the `catalogMissing` flag of the same
  element. These entries never reach `InvalidChoicesPlanner` (nothing to replace, no "To do" entry);
  `ContentNoticesHandler` drops one snapshot on `POST …/content-notices/acknowledge` (owner or DM,
  `EnsureCanTrack`), which also works for feat and option snapshots. Snapshots of elements the character
  stopped using stay until a reimport prunes them or someone acknowledges them.
- Replacing a pick follows the rule's `replace` policy (`ChoiceReplace`): the planner only fills `known`
  and the plan's `replace` when the policy allows it at that level-up. `onRest` rules are planned by
  `LevelUpPlanner.BuildRestReplacementsAsync` (`GET /characters/{id}/rest-replacements`); the rest request
  stores the resolved replacements (with names) in its payload, and `Dnd5eRestSystem.ApplyAsync` resolves
  them again on approval and records them at the class's current level before the rest effects.
- Linked choices (`linkedTo` on an option's `choices` and `levelChoices`, `ChoiceLink`): the planner emits
  `linkedTo: { choiceKey, rule }`, with `abilityIncrease` resolved to the key of the choice where the feat was
  taken and, in the origin flow, the `class.` prefix. A `same` choice is planned with `required: 0`, an answer
  to it is rejected, and `LinkedChoices.SyncAsync` (run by `ChoiceGrants.ApplyAsync`, so by every flow that
  changes picks) records it from the linked answer, moves it when that answer changes (retraining, replacement)
  and removes it when the owner option is no longer picked. A `within` answer is checked against the linked
  answer (`LinkedChoices.Check`); one left outside the new answer is reported by `ChoiceValidity` with
  `linked-choice-changed`, and its replacement only offers the options under the new answer. Retraining accepts
  a feat whose choices are all `same`.
- Multiclassing: the creation wizard only covers the first class, so the level-1 choices of a new
  caster class (cantrips, spells known, spellbook) are asked at level-up. Auxiliary levels (content
  packs) are taken once, never as the starting class, and use their own prerequisites.
- A class already on the character stays available when its pack is no longer enabled.

## Sheet

- New catalog references must be in the campaign catalog scope; what the character already has stays
  valid. A spell newly added under a casting class is refused before the level that class casts from
  (SRD paladin and ranger: level 2), subclass spellcasting included. Changing the race without a subrace clears the subrace.
- Spells granted with their own ability are cast as the source (option or subclass), not as the class.
  Cantrips are neither part of the spellbook nor counted as prepared. Wizard spellbook spells are
  known, not prepared.
- Resources and modifiers of subclass features reached join those of the chosen options.
- Casting (`CastSpellHandler`): a class that prepares spells casts a leveled spell only when it is prepared or
  always prepared; as a ritual, a spellbook class (SRD wizard) casts any ritual of its book unprepared, other
  preparing classes (SRD cleric, druid) only prepared ones. Cantrips, known casters and spells granted with their
  own uses are not affected. Without a class index the cast prefers an entry with uses, then a prepared one.
  Without a level, a pact caster's spell is cast at its pact slot level, any other at the spell's level.
- Class actions: a `targetCharacterId` is refused without `target: "other"` (its own message), and then must be
  a character of the same campaign.

## Vehicles and forms

- A feature or option with a pack `entity` (stored as `EntityJson`) grants a vehicle or a form. Its formulas
  use `EntityFormulas.Vocabulary` (`owner:`, `pilot:`, `self:`; `die` only in repairs); `pilot:` reads the
  character in the pilot seat (`EntityPlanner.PilotAsync`) and the owner while the seat is empty.
- Inside: `EntityInsideBuilder` resolves the occupant's seat rule (`EntityInside.For`: seat `whileInside`
  over the role defaults) and the entity block (stat block, or creature plus stat block for forms).
  `CharacterSheetService` recalculates with `EntityMerge.Suspend` (suspended features, modifier kinds, armor;
  inside modifiers) and applies `EntityMerge.Apply`; only the detail sheet, the combat summary and the party
  member use the merged sheet, every other caller keeps the plain one. `EntityCombat` adds the stat block
  attacks (pilot proficiency plus the stored or best ability of `attackAbility.choose`) and the control labels.
- Attacks per action: `control.attacks`, else `CharacterSheet.AttacksPerAction` (the highest `AttacksPerAction` modifier, default 1).
- Condition atoms `entity`, `entityKind` and `seatRole` read `SheetInput.Occupancy`, filled from the occupant
  row in every sheet calculation.
- A vehicle (`CharacterEntity`, kind `Vehicle`) is built once by its owner; any campaign character may take a
  free seat matching its size and the owner level (`CharacterEntityOccupant`, at most one seat per
  character); the owner or a DM unseats. `GET campaigns/{id}/entities/open-seats` (`EntityOpenSeats`, any
  member) lists active vehicles that do not block entering with their free seats the owner level allows, without
  stats; size and level are checked again on entering. A form is created on entering (fixed HP from the
  creature; `formIndex` required when the grant lists several creatures, the only one otherwise, listed in the
  grant's `forms`) with an implicit `self` seat and removed on exit, on reaching 0 HP (excess to the owner) and on
  any rest.
- `EntityDamage` applies damage to a vehicle and, per `sharedDamage`, a share of the incoming amount to each
  occupant through its own `ApplyDamage`. A vehicle stops at 0 and becomes `Inactive` (nobody is ejected).
  Damage aimed at a character in a form goes through the form first in every damage path.
- `hitPointsCurrent` in `PATCH /combat`, and set or heal on an encounter combatant, edit the entity when the
  seat's `merge.hitPoints` is `entity` (pilot seats and forms by default). Encounter changes with `entityId`
  damage, heal or set that entity (shares in `entityDamage`); granting temporary HP with `entityId` is a 400.
  Combatants carry `entity` while seated (HP, temporary HP, cover flag and text).
- Orders (`PUT entities/{entityId}/order`) are stored text for the DM; nothing moves the vehicle.
- Repairs: quick (owner, inactive only, cleared by damage), owner hit dice in a short rest request
  (`entityHitDice`, also accepted by the DM's direct `rest/short`), full on long rest, replacement paid from the
  owner's money as a purchase transaction.
  Healing is refused for `construct` and `undead` unless the request lists the type in `affects`.
- Upgrades: `EntityPlanner.RuleAsync` and `GrantsAsync` return the effective rule, `EntityUpgrades.Apply` over the
  owner's picked options with `entityUpgrade` (level order) and the entity's `TogglesOn`. Block modifiers
  (`ArmorClassBonus`, `SpeedBonus`) land in the rule (`ArmorClassParts`, speeds); the rest reach the pilot through
  `EntityInside.Upgrades`. An `entityUpgrade.resource` is stored as the option's `ResourceJson`, so it is tracked
  like any option resource.
- Slots: `CharacterEntity.InstalledJson` (`slotKey`, `itemId`, `enhancementIndex`) and `SlotWindowOpen` (set on
  creation and by `EntityRests.AfterRestAsync` for the window's rest kind, cleared by `TakeDamage`, by
  `EntityCombatants.CloseSlotWindowsAsync` when a character joins an encounter and by `slots/close`). The installed
  entry also carries `installedIn` (entity name) in its system state, which `Dnd5eItemSystem.EntryLockProblem` and
  `EquipProblemAsync` read to refuse selling, stashing, removing and equipping it. `EntityInstalledItems` resolves
  entries with `ItemModes.Apply`; `EntityInstalledLines` builds their pilot attack lines (`source: "entity"`).
- Entity blocks appear only in the owner's detail (`entities`, `entityGrants`) and in an occupant's detail
  (`occupancy`); empty fields are omitted. Each block carries `permissions` (`EntityPermissions`) for the user of
  the request (`IRequestUser`, from the HTTP context): repair, seat (unseat and seat), toggle as owner or DM, install
  as DM or as owner while the change window is open; all false without a request user.

## Localization notes

- Catalog text is stored without a language. The pack import drops "Prerequisite:"-style prefixes
  from `prerequisitesText`; generated level choices store an empty `Note`, which
  `GeneratedChoiceNotes` fills on read (by `kind` and `key`, class rules only); equipment choices
  without a description store an empty one and the DTO joins the option labels with the localized
  "or".
- `OriginOptionDescriptions.Languages` and the ability texts are built per call so the UI culture
  applies.
