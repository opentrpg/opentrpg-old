# Admin (features/admin)

- Admin endpoints (`/api/v1/admin/users`, `/api/v1/admin/content-packs`) require the `Admin`
  role. The user list is searchable and paged; errors are shown with a retry button, never
  retried silently. The lists reload from scratch after a server switch (`appSessionEpochProvider`).
- Users import: the file is sent as text so the body can be replayed after a token refresh. A dry
  run produces the preview; the real run creates the users and optionally emails the setup link.
  The export never carries passwords or tokens.
- Content packs: the pack JSON is uploaded as multipart (`file`). A multipart body can be sent
  only once, so it is rebuilt per attempt: after a 401 (the interceptor refreshes the token but
  cannot replay a consumed body) or a failed replay, one more attempt is made.
- Import goes in two uploads: `?dryRun=true` first (`ContentPacksRepository.preview`, parsed into
  `ContentPackReport`). When the report has a `previousVersion` (an installed pack is replaced),
  `ContentPackReportDialog` (titled with the pack name) shows the counts of added, changed, removed
  and renamed elements, the names of the new, changed and removed ones (ten at most, then "and N
  more"), and the affected campaigns and characters: each character with its player ("no player"
  otherwise) and, per use, what the player has to do (choose another race, spell, feat... for a
  removed element, review a changed one, nothing for a renamed one). Ids never show; confirming
  imports with `confirm=true`. A first import goes on
  without the dialog. `runContentUpload` shows the progress dialog of each upload.
- Translation packs (`kind: "Translation"`, `ContentPackKind`): the tile shows the chip
  "Translation · es" and "Translates: …" with the names of the target packs found in the same list
  (ids otherwise) instead of the requirements. Their dry run always opens the dialog (also on a first
  import, titled "Import … version"): it shows the chip, the targets and `translated` per type with
  the system's type labels. A content pack's report lists `translationsWithoutTarget` (translations
  whose element the new version removes) as a warning below the usual content.
- A 400 on import carries ProblemDetails `errors`, shown as a list of "path: message" lines
  (`contentPackErrors`); a 409 on delete says whether the pack is the base pack (`base-pack`) or
  other packs require it (`required-by`, names in the detail).
- The base pack of a system (the SRD) is always active and is never deleted. `formatVersion` is 1;
  a pack without one (0) shows "Built in".
- The tile adds "Edition …" and "Released on …" (numeric date) when the pack declares them.
- `contentPackCountsSummary` resolves the counts with the given localizations, or the device
  language when none is passed (model getters).
- A pack picked from disk goes through `contentPackPickerProvider`, so tests can replace it.
