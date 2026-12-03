# Desktop host (`desktop/lib`)

## Table window (projector)
- The table (TV or projector) is a second window with its own engine (desktop_multi_window),
  created the first time it is opened. It runs `ProjectorApp`: no network, no session, nothing it
  can load by itself. It shows its waiting screen until the DM brings a scene ("Bring to the
  table"), then the live content of that map, received as bytes.
- The channel is one-way: the DM's window only sends, so it never joins a pair (two-way channels
  only let two registered windows talk). A window just created needs a moment to register its
  channel, so messages are retried until it listens. Closed from its title bar, the DM's window
  marks the table as off.
- Always dark (the room is), in the DM's colour set. F11 toggles full screen; Escape leaves it.
- Only the compositor can move a window to another screen (neither Flutter nor Wayland let an
  app choose). On KWin and its forks a script sent over D-Bus finds the table by its title
  (`tableWindowTitle`, in the app language, the same function used to set it), moves it to a
  screen other than the DM's and puts it in full screen; with one screen it does nothing.
  Elsewhere the call fails silently and the window stays where the system put it.

## Keyring
- The secure storage plugin aborts the whole process on Linux without a Secret Service
  (`org.freedesktop.secrets`), and libsecret can also abort from native code on a locked keyring
  with no prompter, which Dart cannot catch. The host probes `gdbus` first (any failure counts as
  "no Secret Service"), then tries one write, read and delete in a child process of the same
  executable (`keyringProbeArgument`). If the child dies, the session is kept in memory only;
  tokens are never written to a plain file. A locked keyring shows its unlock prompt from the
  child, hence the long wait.

## Session alerts
- The host injects the real alert adapters (`LocalNotificationSink`, `AssetSoundPlayer`); see
  `alerts.md`. Notifications go over D-Bus (`org.freedesktop.Notifications`, pure Dart, no native
  library); sounds go through GStreamer (`audioplayers_linux`).
- Build: `libgstreamer1.0-dev` and `libgstreamer-plugins-base1.0-dev` (CI apt lines in `ci.yml`
  and `release.yml`). Runtime: GStreamer with the base plugins (Ogg demuxer, Opus decoder).
- Flatpak: `--talk-name=org.freedesktop.Notifications` and `--socket=pulseaudio`; the
  freedesktop 25.08 runtime ships GStreamer and its base plugins. The AppImage takes GStreamer
  from the host, like GTK, so its recipe is unchanged.
- The window counts as "in the foreground" while it has focus: the Linux embedder reports
  `inactive` when it loses focus, so a notification is only shown then.
