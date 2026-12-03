# Characters (Core.Application)

- Ownership invariant: a character with an owner belongs to a member whose campaign role is Player.
  DMs and the campaign owner only have non-player characters (no owner). Owner validation answers 400
  on `ownerUserId`; making a member DM while they still own characters answers 409
  (`member-owns-characters`). Reassigning an imported character that waits for a player hands its
  secret messages to that player.
- Activation: the game system checks the draft is ready, the core changes the status and the system
  prepares its part (D&D 5e: full hit points, initial spell preparation) in one unit of work. A DM
  activating directly approves the pending Activate requests of the character. Submitting a draft
  checks more (`EnsureReadyForSubmitAsync`): D&D 5e refuses it with 400 without a race or a class,
  besides the missing creation choices; a DM may still activate such a character directly.
- Creation: the request carries `name`, an optional `ownerUserId` and an opaque `system` object that
  the core hands to the game system's creation hook (D&D 5e: optional `heightInches` and
  `weightPounds`, validated on `system.heightInches` and `system.weightPounds`).
- Sheet edits: the game system's patch includes the core profile fields (`CharacterProfilePatch`:
  name, notes, backstory, money). DMs and the owner of a draft edit directly; the owner of an active
  character creates a change request carrying the patch. The system first applies the fields that
  need no approval and takes them out of the patch (`ApplyWithoutApprovalAsync`; D&D 5e: height and
  weight have no mechanical effect), and only the rest goes to the DM. Personality traits, ideals,
  bonds, flaws, height and weight belong to the D&D 5e part. In a patch, absent fields do not change
  and an explicit `null` clears height and weight.
- Detail and roster views merge the core fields with the fields the game system adds at the same
  JSON level; a system field that collides with a core field is dropped (the core one wins). Hit
  points in the roster are shown only to the owner and DMs.
- One roster entry: `GET /campaigns/{campaignId}/characters/{characterId}` builds the same entry the
  list gives the caller (same visibility rules, any campaign member); 404 when the character is not in
  that campaign. The app uses it to refresh one line of the list on `character.updated`.
- Detail, roster entries and the 5e party carry `version` (`Character.Version`, raised by every
  `Touch`): realtime tracking deltas say which version they follow, so the app knows whether it can
  patch what it holds.
- Rest requests: the owner of an active character asks for a rest of one of the system's kinds (one
  pending request per character, 409 otherwise). A DM approves it (the system applies it in the same
  transaction), rejects it, or makes it moot by resting the character directly, which cancels the
  pending requests. Players list only the requests of their own characters.
- Portraits: the file must be a Portrait of the character's campaign; a replaced file is deleted
  after saving.
