# ADR 0012 — Export and import between servers

**Status**: accepted (2026-11-21).

## Context

A group that changes server (or wants to take a campaign to another instance) had no way to do so
without copying the whole database. There are two distinct needs: moving the accounts of an
instance and moving a specific campaign with everything it has. Both touch personal data and the
second receives files from outside, so the format and its limits matter as much as the feature.

## Decision

### Users (39A)

- `GET /api/v1/admin/users/export` (Admin only, optional `campaignId`) returns
  `{format: "opentrpg-users", version: 1, exportedAt, users: [{email, displayName, role, isActive,
  notificationsEnabled}]}` as a download. It **never** carries a password hash, sign-up, reset or
  refresh tokens, `lastLoginAt` or internal ids. The log only says who exported and how many users.
- `POST /api/v1/admin/users/import` in two steps: `dryRun=true` reports (`create`, `skip`,
  `invalid` with a reason); without it, it creates the new accounts **without a password** and
  issues them their sign-up token. `sendEmails` (default `true`) sends the sign-up email to active
  accounts. An email that already exists is not touched; one repeated in the file counts once.
  Limits: 5 MB, 10,000 users.

**Why no passwords**: a hash travels as badly as a password (it can be attacked offline) and the
tokens are credentials. The destination already has the sign-up flow: each person chooses their
password through the email. The cost is that everyone has to sign up again, which is acceptable
for an occasional move.

### Campaigns (39B): the `.otrpg` file

A ZIP with:

| Entry | Content |
|---|---|
| `manifest.json` | `format: "opentrpg-campaign"`, `version: 1`, `systemId`, server version, `exportedAt`, name, active content packs `[{id, version, name}]`, counts |
| `campaign.json` | `campaign` (name, description, time zone, notices, options, stash gold), `members` (`exportId`, `displayName`, `role`; **no email**), `files`, `fogs`, `libraryDocuments` and `tables` (the rows of the core tables) |
| `system/<systemId>.json` | what the system contributes through `ICampaignArchiveContributor` (D&D 5e: campaign rules and the sheet of each character) |
| `files/<sha256>` | bytes of map images, portraits, attachments and lore covers, library documents and fog masks, once per hash |

- **Rows from the model**: each archived table (`CoreArchiveTables`, and those of the module) is
  written column by column from the EF Core model, with the values the database stores after its
  configured conversions (enums and JSON lists as text), the same on PostgreSQL and SQLite. Each
  table declares which columns are the campaign, references to other tables, users (required or
  optional) or catalogue objects. A test requires that **every `Guid` column** be classified, so
  that a new reference never travels without being rewritten.
- **Import never merges**: it creates a new campaign with new ids and all references rewritten by
  an id map. The importer is the Owner and takes the place of any required user (lore author,
  session author, message sender); optional ones are left empty.
- **Characters without an owner**: `OwnerUserId = null` and `PreviousOwnerName` with the origin
  name as a hint (new column, migration `AddCharacterPreviousOwnerName`). The Owner assigns them
  with `PUT /characters/{id}/owner` (direct action, notifies `character.updated`); then the
  character's secret messages pass to the new player.
- **Catalogue objects**: they travel by `source` and `index`, never their content. If the
  destination does not have them, the entry is left as a hand-made object with its name. The
  campaign's homebrew does travel and can only come back as homebrew.
- **Content packs**: only named. If they are missing, the import requires
  `allowMissingPacks=true` and the options and feats that came from them appear in
  `invalidChoices` with `code: "pack-disabled"`.

**What does not travel**: users, passwords and emails of the members; invitations and ownership
transfers; reminders (regenerated for future sessions) and RSVPs; pending change and rest requests
(resolved ones do, as history); the content of packs. Library documents only come in if they
already exist at the destination (same hash) or if an administrator imports, because the library
belongs to the whole instance.

### File security

The ZIP is hostile input:

- maximum size `Import:MaxCampaignArchiveMb` (512), total uncompressed
  `Import:MaxCampaignArchiveUncompressedMb` (2048) and per JSON `Import:MaxCampaignArchiveJsonMb`
  (64); files, at most the upload maximum. It is decompressed counting bytes and not trusting the
  declared size: a bomb is cut at the limit;
- 20,000 entries; only the names of the format (no folders, `..`, absolute paths or links) and no
  duplicates;
- the sha256 of each file must match its name; the type is decided by the bytes (as in an upload)
  and images must have a readable header;
- JSON with maximum depth 32; each value is checked as the database would (required, length,
  enums, no NUL) and dates are converted to UTC;
- everything is validated before writing; then the files are stored and **a single** `SaveChanges`
  is made. If it fails, the stored files are deleted: nothing is left half done.

## Consequences

- Campaigns can be moved between instances of different versions as long as the format stays at
  version 1: a column the destination does not know is ignored and one that is missing takes its
  default value. Renaming a column of an archived table is a format change.
- A new game system exports and imports its data by implementing `ICampaignArchiveContributor`
  with the same archived tables; without a contributor its campaign travels with the core data only.
- Domain validation is not run row by row on import (only the model's); what comes in is a new
  campaign of the importer themselves and cannot touch data of other campaigns.
