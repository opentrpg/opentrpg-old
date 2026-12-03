#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
mode=${1:-check}
limit=200
legacy_scope=app/packages/core/lib/core/ui/legacy_material_scope.dart
legacy_import="package:flutter/(material|cupertino)\\.dart'"
sources() {
  git ls-files -- '*.dart' '*.cs' '*.sh' '*.py' |
    grep -vE '\.g\.dart$|\.freezed\.dart$|/Migrations/|/l10n/.*_localizations.*\.dart$|^(app/app|desktop)/(android|linux|windows|macos|ios)/'
}
area() {
  case $1 in
    server/*) echo server ;;
    app/packages/dnd5e/*) echo dnd5e ;;
    *) echo app ;;
  esac
}
offences() {
  sources | while read -r f; do
    [ "$(wc -l < "$f")" -le "$limit" ] || echo "length $f"
    case $f in
      *.sh|*.py) pattern='^[[:space:]]*#' allowed='^#!|^[[:space:]]*# shellcheck ' ;;
      *) pattern='^[[:space:]]*(//|/\*|\*)' allowed='^[[:space:]]*// ignore(_for_file)?:|^[[:space:]]*#pragma' ;;
    esac
    count=$(grep -E "$pattern" "$f" | grep -cvE "$allowed" || true)
    [ "$count" -eq 0 ] || echo "comments $f"
    case $f in
      *.dart) [ "$f" = "$legacy_scope" ] || ! grep -qE "$legacy_import" "$f" || echo "legacy-material $f" ;;
    esac
  done | sort
}
found=$(offences)
if [ "$mode" = baseline ]; then
  rm -f scripts/rules-baseline/*.txt
  while read -r rule f; do
    [ -n "$rule" ] && echo "$rule $f" >> "scripts/rules-baseline/$(area "$f").txt"
  done <<< "$found"
  exit 0
fi
known=$(cat scripts/rules-baseline/*.txt 2>/dev/null | sort || true)
new=$(comm -23 <(echo "$found") <(echo "$known") | sed '/^$/d')
stale=$(comm -13 <(echo "$found") <(echo "$known") | sed '/^$/d')
status=0
if [ -n "$new" ]; then echo "files that break a rule and are not in the baseline:"; echo "$new"; status=1; fi
if [ -n "$stale" ]; then echo "baseline entries that no longer apply, remove them:"; echo "$stale"; status=1; fi
python3 tool/sounds/synth.py check || status=1
exit $status
