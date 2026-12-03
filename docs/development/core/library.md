# Library (features/library)

- The library is the PDF list of the instance. The last list is kept in the preferences
  (`library.cache`) so downloaded documents stay reachable offline: when the server is unreachable
  (or the response cache answered stale) the list is marked offline and only downloaded
  documents are shown. A damaged cache is treated as none. Errors show a retry button; they are
  never retried silently.
- Uploading and deleting are admin-only; system documents (such as the SRD) answer 400 on delete.
  The DMs of a campaign recommend documents (`/campaigns/{id}/library`) with an optional note.
- Downloads live in `library/<id>.pdf` inside the app documents directory. The download state is
  held by `libraryDownloadsProvider` for the life of the app, so downloads go on when the user
  leaves the screen; a download started before the initial scan finishes keeps its progress.
- Opening a document downloads it when needed and hands it to the system app of the user's
  choice; when none can open it a snackbar offers the built-in viewer (`LibraryPdfView`).
- `LibraryPdfView` streams from the server with the session token, or reads the local copy. It
  opens on the last page read (kept per document, `libraryPageKey`). It is used by the reader page
  and by the "Documents" window of the DM table.
- Search (Ctrl+F, or the magnifier): no matter the capitals or accents ("conjuro" finds
  "Conjuró"); the Spanish n with tilde stays apart from n. Words split by a line break are still
  found. Enter goes to the next match, Shift+Enter to the previous one and Esc closes the search.
  The accented letters are written as `\u` escapes so the source holds no loose Spanish text.
- The "Documents" window of the table lists first the documents the DM recommended for the
  campaign; the page that owns it keeps which document is open, so closing and reopening the
  window comes back to it. The reader bar keeps the zoom buttons for wide windows only; narrow,
  the zoom stays on the mouse wheel and the pinch.
- The library page draws the ink of its tiles over a transparent `Material`.
