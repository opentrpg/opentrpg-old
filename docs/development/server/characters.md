# Characters (Core.Application)

- Ownership invariant: a character with an owner belongs to a member whose campaign role is Player.
  DMs and the campaign owner only have non-player characters (no owner). Owner validation answers 400
  on `ownerUserId`; making a member DM while they still own characters answers 409
  (`member-owns-characters`). Reassigning an imported character that waits for a player hands its
  secret messages to that player.
- Activation: the game system checks the draft is ready, the core changes the status and the system
  prepares its part (D&D 5e: full hit points, initial spell preparation) in one unit of work. A DM
  activating directly approves the pending Activate requests of the character.
- Sheet edits: the game system's patch includes the core profile fields (`CharacterProfilePatch`).
  DMs and the owner of a draft edit directly; the owner of an active character creates a change
  request carrying the patch. Height and weight have no mechanical effect, so they are always applied
  directly and only the rest of the patch goes to the DM. In a patch, absent fields do not change and
  an explicit `null` clears height and weight.
- Detail and roster views merge the core fields with the fields the game system adds at the same
  JSON level; a system field that collides with a core field is dropped (the core one wins). Hit
  points in the roster are shown only to the owner and DMs.
- Rest requests: the owner of an active character asks for a rest of one of the system's kinds (one
  pending request per character, 409 otherwise). A DM approves it (the system applies it in the same
  transaction), rejects it, or makes it moot by resting the character directly, which cancels the
  pending requests. Players list only the requests of their own characters.
- Portraits: the file must be a Portrait of the character's campaign; a replaced file is deleted
  after saving.
