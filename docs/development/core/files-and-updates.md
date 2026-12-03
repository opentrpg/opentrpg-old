# Files and updates

## Files (`core/files`)
- Uploads and downloads go through the authenticated client, so the bearer token is refreshed and
  pinned certificates are honoured (`Image.network` could do neither).
- A multipart body can be sent only once, so the upload rebuilds it per attempt; the interceptor
  cannot replay a consumed body after a 401, one more attempt uses the new token.
- Downloads are written next to the target and renamed when complete: a cancelled or failed
  download leaves nothing behind.
- Stored files never change once uploaded, so the disk cache has no expiry (the OS may clear the
  temporary directory at any time). Cache errors are ignored: caching is best effort. The name is
  the id of `/api/v1/files/{id}`, a hash otherwise.
- `FileKind` is what the server expects in the `kind` field of `POST /api/v1/files`; campaign
  images, portraits and lore attachments need `campaignId` (portraits also `characterId`).
- The file picker, the file reader, the save dialog and the gallery picker are providers so tests
  replace them. The picker takes optional extensions (null accepts any file, needed for
  extensions the system does not know such as `.otrpg`).
- External opener: Android `ACTION_VIEW` through `open_filex` with its own FileProvider; files in
  the app's private storage need no permission. No platform implementation (tests, unsupported
  desktops) counts as failure.
- `AuthenticatedImage` loads through the disk cache plus the authenticated client; a failed load
  shows a retry button (icon only for thumbnails) and the placeholder is still, to avoid an endless
  animation. The loader is not part of the identity: the same URL is the same image.

## Updates (`core/update`)
- Releases come from the public GitHub repository (anonymous API); drafts are ignored. The asset
  for the platform is picked by file suffix (APK on Android, AppImage on Linux); without one the
  release page opens.
- The installed version comes from `package_info_plus`, set by the hosts at startup; null
  disables the checks. The automatic check runs at most once a day and is on by default (the
  only network the app starts by itself, see the guidelines); it offers the release and installs
  nothing unless the user turned on "Install automatically", which stays off by default and implies
  the check.
- `UpdateInstaller` replaces the AppImage in place (the new one is downloaded beside it and
  renamed over it, so a failed download never breaks the app) or opens the Android installer with
  the APK (the user confirms and, the first time, allows installing apps). Elsewhere `canInstall`
  is false and the release opens in the browser. Errors never throw: they give `failed`.
- `UpdateGate` runs the check after the first frame (it changes providers and may show a dialog),
  using the router's navigator or, on the desktop, the one in front.
- Versions compare semantically; a prerelease is older than its release and non-numeric parts
  count as 0.
