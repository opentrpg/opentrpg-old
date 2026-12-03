#!/usr/bin/env bash
set -euo pipefail
version="$1"
output="$2"
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../.." && pwd)"
bundle="$repo/desktop/build/linux/x64/release/bundle"
[ -x "$bundle/opentrpg_desktop" ] || { echo "Missing bundle: run flutter build linux --release first." >&2; exit 1; }
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
flatpak-builder --user --disable-rofiles-fuse --force-clean --default-branch="$version" \
  --repo="$work/repo" "$work/build" "$here/flatpak/com.opentrpg.desktop.yml"
flatpak build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo \
  "$work/repo" "$output" com.opentrpg.desktop "$version"
