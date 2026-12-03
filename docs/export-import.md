# Exporting and importing between servers

Operator guide to move users and campaigns from one OpenTRPG instance to another. The decisions are
in [ADR 0012](ADR/0012-exportar-importar-entre-servidores.md).

## Users

1. On the source server, as administrator: **Admin › Users › Export users** (all of them or only the
   members of a campaign). The app saves `opentrpg-users-YYYYMMDD.json`.
   API: `GET /api/v1/admin/users/export[?campaignId=…]`.
2. On the destination, as administrator: **Import users**, choose the JSON and review the preview:
   - *Will be created*: new accounts;
   - *Skipped*: the email already exists (it is not modified) or is repeated in the file;
   - *Invalid*: with the reason.
3. Check or uncheck **Send sign-up emails** and confirm. Each person chooses their password with the
   email. If the SMTP fails, the accounts are still created: resend the email from the list
   ("Resend sign-up email"). Inactive accounts do not receive an email until you activate them.

The file **contains no passwords or tokens**; even so it contains emails: treat it as personal data
and delete it after importing. Limits: 5 MB and 10,000 users.

## Campaigns

1. First import on the destination the **content packs** the campaign uses (they do not travel in the
   archive; the manifest only names them).
2. On the source, the campaign owner (or an administrator): **Campaign › Settings › Export
   campaign**. The app downloads the `.otrpg` with its progress and saves or shares it.
   API: `GET /api/v1/campaigns/{id}/export`.
3. On the destination, any active user: **Home › Import campaign**, choose the `.otrpg`. The preview
   shows counts, size, warnings and the missing packs (in gold). If any are missing, you can still
   import it: what was chosen from those packs appears as invalid so it can be replaced, and their
   items remain as hand-made items with their name.
   API: `POST /api/v1/campaigns/import?dryRun=true` and then without `dryRun` (and
   `allowMissingPacks=true` if needed), `multipart/form-data` with the `file` field.
4. A **new campaign** owned by the importer is created. Invite the players with the normal flow and
   open **Assign characters** (also from the "N unassigned characters" notice): each character shows
   who played it and a player selector. When assigned, their secret messages pass to the player.

### What travels

Campaign and settings, characters with their system sheet, inventories, custom (homebrew) items,
shops, stash, transactions, lore with attachments, maps with points and fog, sessions (with summary),
secret messages, recommended documents, **resolved** change and rest requests, and the files they
use.

### What does not travel

Users, passwords and emails; invitations and ownership transfers; reminders (they are regenerated)
and RSVPs; pending requests; the content of the content packs. A library document that does not
already exist on the destination is only imported if the importer is an administrator.

### Limits

| Variable | Default | What it limits |
|---|---|---|
| `Import__MaxCampaignArchiveMb` | 512 | size of the uploaded `.otrpg` |
| `Import__MaxCampaignArchiveUncompressedMb` | 2048 | total of its uncompressed entries |
| `Import__MaxCampaignArchiveJsonMb` | 64 | each uncompressed JSON |
| `FileStorage__MaxUploadMegabytes` | 200 | each file in the archive |

The reverse proxy must accept bodies the size of the archive (`client_max_body_size` in nginx) on
`/api/v1/campaigns/import`.

A damaged or tampered archive (paths outside the archive, links, compression bomb, hash mismatch,
fake image, broken references) is rejected with 400 and its reason, without creating anything.
