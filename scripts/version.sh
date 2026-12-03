#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(tr -d '[:space:]' < VERSION)
[[ $version =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || { echo "VERSION is not MAJOR.MINOR.PATCH: $version" >&2; exit 1; }
code=$((BASH_REMATCH[1] * 1000000 + BASH_REMATCH[2] * 1000 + BASH_REMATCH[3]))
case ${1:-name} in
  name) echo "$version" ;;
  code) echo "$code" ;;
  check)
    status=0
    for pubspec in app/pubspec.yaml desktop/pubspec.yaml; do
      found=$(sed -n 's/^version: *//p' "$pubspec")
      [ "$found" = "$version+$code" ] || { echo "$pubspec has version $found, expected $version+$code" >&2; status=1; }
    done
    exit $status ;;
  *) echo "usage: scripts/version.sh [name|code|check]" >&2; exit 2 ;;
esac
