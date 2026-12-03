# Files (Core.Application)

- The type of an upload is decided by its first bytes, never by the client's content type or file
  name: PNG, JPEG and WebP images, PDF and ZIP (APK). Accepted types per kind: images for maps and
  portraits, images and PDF for lore attachments, PDF for the library, ZIP for app releases.
- Order of checks when uploading: kind (400), permission (403/404), size (413), then content (400):
  the type must be allowed for the kind and images must have a readable size.
- Image sizes are read from the PNG, JPEG and WebP headers without decoding (no imaging
  dependency). A malformed header or a zero size yields no size and the upload is rejected.
- Permissions: maps and lore attachments are uploaded by the campaign DM; portraits by the DM or by
  the owner of the character; library and app release files by administrators and have no campaign.
- Downloads: campaign files are for campaign members (404 for anyone else); global files for any
  authenticated user.
- Files nothing points at any more are removed after the change that dropped the reference is saved;
  failures deleting bytes are ignored because an orphan on disk is harmless. System files are never
  removed.
- Stored file names lose directories and control characters and are cut to the maximum length.
