#!/usr/bin/env bash
set -euo pipefail

version="$1"
output="$2"
appimagetool="$3"
runtime="${4:-}"

here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
bundle="$repo/desktop/build/linux/x64/release/bundle"
icon="$repo/app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"

[ -x "$bundle/opentrpg_desktop" ] || { echo "Missing bundle: run flutter build linux --release first." >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
appdir="$work/OpenTRPG.AppDir"
mkdir -p "$appdir/usr/lib/opentrpg"
cp -a "$bundle/." "$appdir/usr/lib/opentrpg/"
cp "$icon" "$appdir/opentrpg.png"
ln -s opentrpg.png "$appdir/.DirIcon"

cat > "$appdir/AppRun" <<'RUN'
#!/bin/sh
here="$(dirname "$(readlink -f "$0")")"
app="$here/usr/lib/opentrpg"
export LD_LIBRARY_PATH="$app/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$app/opentrpg_desktop" "$@"
RUN
chmod +x "$appdir/AppRun"

cat > "$appdir/opentrpg.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=OpenTRPG
Comment=DM table for in-person tabletop campaigns
Exec=opentrpg_desktop
Icon=opentrpg
Categories=Game;
X-AppImage-Version=$version
DESKTOP

args=(--appimage-extract-and-run --no-appstream)
[ -n "$runtime" ] && args+=(--runtime-file "$runtime")
ARCH=x86_64 "$appimagetool" "${args[@]}" "$appdir" "$output"
