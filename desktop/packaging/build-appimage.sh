#!/usr/bin/env bash
# Packs the Linux release bundle of the desktop app into an AppImage.
#
#   desktop/packaging/build-appimage.sh <version> <output.AppImage> <appimagetool> [runtime]
#
# [runtime] is a type2-runtime file to embed; without it appimagetool downloads the latest one.
# Build the bundle first (cd desktop && flutter build linux --release --build-name=<version>).
# appimagetool is not part of the repository: download it to a tools folder of your own.
set -euo pipefail

version="$1"
output="$2"
appimagetool="$3"
runtime="${4:-}"

here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
bundle="$repo/desktop/build/linux/x64/release/bundle"
icon="$repo/app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"

[ -x "$bundle/opentrpg_desktop" ] || { echo "Falta el bundle: compilá antes con flutter build linux --release." >&2; exit 1; }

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
Comment=Mesa del DM para campañas de rol presenciales
Exec=opentrpg_desktop
Icon=opentrpg
Categories=Game;
X-AppImage-Version=$version
DESKTOP

args=(--appimage-extract-and-run --no-appstream)
[ -n "$runtime" ] && args+=(--runtime-file "$runtime")
ARCH=x86_64 "$appimagetool" "${args[@]}" "$appdir" "$output"
