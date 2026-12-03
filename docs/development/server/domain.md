# Core domain notes

Notes on `OpenTrpg.Core.Domain`. The project has no package dependencies; user-facing
`DomainException` messages come from `Resources/Strings*.resx` (see `localization.md`).

## Aggregates and permissions

- `Campaign` owns its members. Every operation takes the acting user id and checks the actor's role. The owner is the only
  member with role Owner. `CampaignRole` is ordered by rank (Owner > DM > Player) and persisted as its name, so
  "at least DM" is `role >= DM`.
- Adding or inviting: at least DM adds players, only the owner adds DMs. The owner role is never assigned directly; it
  changes only through `TransferOwnership`, which returns an audit record the caller must persist.
- The owner cannot be removed or leave; a DM can only remove players.
- Campaign game system id: lowercase `[a-z0-9-]`, fixed at creation. Whether the system is registered is checked by the caller.
- Party stash money is stored in the system's smallest money unit on the campaign (`StashMoney`) and bounded by
  `MaxStashMoney`; permissions for stash operations are checked by the caller.
- `Character` holds only the core data (identity, owner, lifecycle, texts, money, inventory). The game system keeps the
  sheet in its own entity. Campaign roles are resolved outside the aggregate: permission helpers take `actorIsDm`.
  Every change bumps `Version`, the optimistic concurrency token.
- Imported characters can wait for a player (`PreviousOwnerName` set, no owner) until the campaign owner assigns one.
- `ChangeRequest` and `RestRequest` are opaque JSON payloads applied by the application on approval; only pending
  requests transition, any other transition throws a `DomainException`. Types of change requests are text, so game systems
  can register their own besides `ChangeRequestTypes`.
- `ValueBreakdown`: the parts always add up to the total; a manual override is a final part worth override minus calculated.
  `Source` is a game-system id, `Label` is display text.

## Items

- `ItemTemplate` catalog items (SRD and content packs) keep a stable Guid across dataset re-imports so inventories can
  reference them; homebrew items belong to a campaign and have no index. The game system's rules live in `SystemJson`
  and its searchable tags in `SystemTags` (`|a|b|`), so a plain text column can be filtered by tag.
- `ItemOverrides` replace only the fields they define; they are an owned type, so each owner needs its own instance
  (`Clone`). `Validated` trims strings (blank means not overridden) and drops blank list entries.
- `EffectiveItem.Resolve` is pure: template data with overrides on top, the system part merged as JSON. Stackable hint:
  consumables, ammunition and adventuring gear without charges.
- The 5e domain reads the system part as `Dnd5eItem` (`item.Dnd5e`, cached per instance): structured modifiers apply only
  while the item is active (equipped and, when required, attuned); an override's `attackBonus` and `damageBonus` are
  appended as modifiers. `ItemModifier` kinds from the character-rule group onward belong to options, feats and class
  features and are rejected for items (`IsItemKind`). Targets are trimmed and lowercased.
- Shop items and party stash items carry a `Version` bumped on every change as an optimistic concurrency token, so two
  concurrent takes of the last unit cannot both succeed. `Transaction` is the immutable single ledger of the campaign.
- `CharacterItem.SystemStateJson` is the game system's opaque per-entry state; the core only stores it
  (`Character.SetItemSystemState`). In 5e it holds attunement: `entry.Attuned` and `WithAttuned` read and write it, and
  `Dnd5eAttunement.Change` applies the rules. Attuning a fourth item fails with the conflict code `attunement-limit` so
  the app can ask which one to drop.

## Sessions

- `GameSession.StartsAt` is UTC. `SyncReminders` discards the pending reminders and creates one per offset whose send time
  is still in the future; sent ones are kept. It returns removed and added so the caller can track them.
- `Reminder`: abandoned after three failed attempts, with a minimum delay between attempts.
- Campaign time zones are IANA ids; an unknown id falls back to UTC when formatting. Offsets are sorted from the earliest
  reminder (largest offset) to the latest.

## Other

- `LoreEntry.Slug` is generated once at creation so `[[slug]]` links survive title changes; collisions use `base-2`, `base-3`.
- Map fog revisions only grow, so clients can tell a new mask from one they already have. Pins use image-relative
  coordinates (0 to 1); a pin may have no title.
- Content pack definitions carry `Source` equal to the pack id; the base pack of a game system is always active and never
  stored per campaign. Localized names are stored as a JSON object unescaped. `SearchFolding.Fold` (diacritics removed
  through Unicode decomposition, lower-invariant, whitespace collapsed) is used on stored search text and on search terms
  alike; `CatalogSearchText` joins the folded names with a newline, which a folded term can never contain, so a term never
  matches across two names. `ItemTemplate` computes its own search text from its name and `LocalizedJson` on every write.
- App release regex accepts ASCII digits only and `\z` so a trailing newline is not accepted.
- Refresh and password tokens persist only the SHA-256 hash.
