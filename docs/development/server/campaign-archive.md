# Campaign archive (export and import)

- A `.otrpg` file is a ZIP with `manifest.json`, `campaign.json` (core data), `system/<systemId>.json`
  (what the game system adds, through `ICampaignArchiveContributor`) and `files/<sha256>` (bytes of
  images, attachments, documents and fog masks, once per hash). See `docs/export-import.md` and ADR 0012.
- Export: only the campaign owner or an administrator. Members travel without email (export id, name,
  role). Users, invitations, ownership transfers, reminders, RSVPs, pending change and rest requests and the
  content packs themselves are not exported. Documents of the system (the SRD) travel by name, without bytes.
  Stored files are re-hashed while copied, so a file changed on disk is never exported under the wrong name.
- Import always creates a new campaign owned by the importer; every id is new and every reference is
  rewritten through the id map of `CampaignArchiveImportContext`. The whole archive is read and checked
  first (a dry run stops there); the real import stores the files and saves everything in one transaction,
  deleting the stored files if anything fails. Characters come without player and secret messages wait for
  their character to be assigned. Reminders are regenerated for upcoming sessions. A new library document
  needs an administrator; an existing one (same bytes, or same title for system documents) is reused.
- The reader treats the archive as hostile: entry count and names are checked on opening (no folders, `..`,
  absolute paths or links), declared sizes are never trusted (bytes are counted while decompressing against
  the entry limit and the total), JSON is parsed with a depth limit and files are verified against the
  SHA-256 in their name while copied to a temporary folder removed on dispose.
- Limits come from `Import:*` configuration (`MaxCampaignArchiveMb` 512, `MaxCampaignArchiveUncompressedMb`
  2048, `MaxCampaignArchiveJsonMb` 64; file entries use the instance upload maximum).
- Invalid archives answer 400 with code `invalid-archive`.
