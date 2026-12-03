# ADR 0014 — Desktop client in Flutter

**Status**: accepted (2026-11-21).

## Context

The DM runs the game with a laptop and, often, a TV or a projector in view of everyone. An external
contribution brought a desktop client in Rust/egui that was not integrated: it was a third language
with duplicated DTOs and 5e rules, a hand-copied theme, polling instead of SignalR, `http://` by
default and campaign state stored only locally. Its UX ideas are worth keeping: floating islands
over the map, the projector with "Bring to table" and the fog brush.

## Decision

### Another host of the same code

- `desktop/` is a Flutter project (package `opentrpg_desktop`) targeting **Linux** in this
  delivery; Windows and macOS are left for later. It depends on `opentrpg_core` and
  `opentrpg_dnd5e` like `app/`: auth, trust store, drift cache, real time, theme, typography,
  `StatValue`, texts and DTOs are the same. No duplicated DTOs or rules.
- The common startup lives in the core: `hostOverrides` (`core/app/host_bootstrap.dart`) and
  `OpenTrpgApp` (`core/app/open_trpg_app.dart`). `app/lib/main.dart` and `desktop/lib/main.dart`
  only choose the systems (`[Dnd5eUi()]`) and what is specific to the host (the APK build number on
  Android; the table on desktop).
- Assets and fonts: `desktop/assets` is a **symbolic link** to `app/assets`, so the keys
  (`assets/icons/…`, `assets/brand/…`) are the same and there are no copies. A test compares the
  assets and fonts block of the two `pubspec.yaml`. On a Windows checkout without symbolic links
  another solution will be needed (moving the assets to the core) when that target is added.
- Window: title "OpenTRPG", 1400×900 on opening and **1100×700 minimum**, set in the GTK runner
  (`linux/runner/my_application.cc`), without dependencies.

### A single pub workspace, rooted at the repository

pub requires the members of a workspace to be **inside** its root (`"workspace" members must be
subdirectories`), so `desktop/` could not hang from `app/`. The workspace root moves to the
repository root (`pubspec.yaml` `opentrpg_workspace`, with no code) with four members: `app`,
`app/packages/core`, `app/packages/dnd5e` and `desktop`. There is **a single `pubspec.lock`** (at
the root) for both hosts, so they never resolve different versions of the core. `flutter pub get`
works from the root or from any member; `flutter analyze` and `flutter test` are run in `app/` and
in `desktop/`. The alternative (a lock of its own in `desktop/` with path dependencies) was
rejected: two resolutions that can diverge.

The `desktop/` tests use the fakes and the `pumpRealApp` of `app/test/helpers` with relative
imports (`../../app/test/helpers/…`), without copying them.

### Adaptive layout in the core

`core/ui/adaptive_scaffold.dart`: at **840 dp** or more, a `NavigationRail` (Material 3) instead of
the bottom bar, with the same destination keys; at **1200 dp** or more, Characters, Lore and Maps
show list and detail at the same time (`ListDetailLayout`) and the DM's Table goes in two columns.
The Android app benefits on tablets; the phone does not change (tested at 400, 900 and 1400 dp).

### Full-screen map, shortcuts and brush

- For the DM at 1200 dp or more, the core's map viewer (`MapViewerPage`) becomes `MapWorkbench`:
  the map fills the window and the tools float in islands. The canvas (`MapCanvas`) and the point
  actions (`MapPinActions`) are the same as on the phone.
- Single-letter shortcuts from a **registry** (`tableShortcuts`) that also generates the `?` sheet;
  they are disabled while a text field has focus.
- Fog brush (`FogBrush`): the mask of ADR 0011 is painted in memory, undone with `Ctrl+Z` and saved
  automatically with `PUT /maps/{id}/fog` and `If-Match` of the starting revision; a 412 reloads
  and notifies. The desktop adds no local campaign state.

### The table (TV or projector): second window with `desktop_multi_window`

- The SDK's multiple windows (`RegularWindow`) only exist on the `main` channel behind an
  experimental flag; stable 3.50.1 does not offer them. **`desktop_multi_window` 0.3.1** is used
  (Linux, Windows and macOS): each window has its own engine and they talk over a cross-window
  channel (`opentrpg/table`).
- The table window **has no network or session**: it receives a self-contained `TableScene` (the
  map image as bytes, the opaque mask, only the points the players would see and the DM's
  framing). It cannot load anything on its own.
- **Nothing reaches the table without "Bring to table" (`L`)**: the state lives in the core
  (`tableProjectorProvider`) and `bringToTable` is the only thing that changes the scene; turning
  it on shows the waiting screen, `B` pauses it without changing the scene. When what the DM sees
  matches what the table shows (same map signature, fog edits, points and framing), their window
  carries the border and the "Live on the table" stamp in `moss`.
- Full screen with F11 in the table window, through a channel of the runner's own
  (`opentrpg/window`, `gtk_window_fullscreen`), also registered in each new window. The DM drags
  the window to the TV and presses F11: opening it already full screen would cover their own screen
  when there is only one monitor.
- On the phone and the tablet `projectorOutputProvider` is `null`: there is no table and no
  "Bring to table".

## Consequences

- CI has a desktop job: `flutter analyze` and `flutter test` in `desktop/` (pull requests),
  `flutter build linux` and the Flatpak bundle (kept as an artifact).
- Each release publishes the desktop as an AppImage, a single-file Flatpak bundle and a tar.gz of
  the Linux bundle (`.github/workflows/release.yml`).
- The lock lives at the root; `app/pubspec.lock` no longer exists.
- The table uses the full map image like the player's app (ADR 0011); at an in-person table that
  is acceptable.
- Not covered: tokens on the map, images for the table, remembering the projector screen and the
  window size. Initiative is the module's encounter tracker, not part of the map or the table.

## System keyring on Linux

Sessions are stored with `flutter_secure_storage` (Secret Service). If there is no Secret Service,
or there is an unusable one (a locked keyring with nobody to ask for the password), libsecret
aborts the process from native code and Dart cannot catch it. That is why the desktop host probes
the keyring in a child process of the same executable (`--probe-keyring`, without a window) before
using it. If the child fails, the session lives only in memory and you have to sign in again when
opening the app. **Tokens are never written to a plain-text file.** Verified in this environment:
- without a session bus, it starts;
- with a locked gnome-keyring, it starts;
- before the change, the second case ended with `LibsecretError` and `Aborted`.
