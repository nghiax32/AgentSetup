#!/usr/bin/env bash
# Merges user/settings.json into the user-level Claude Code settings
# (~/.claude/settings.json), which apply to every project on this machine.
#
# Usage: user/apply.sh [target-settings-file]
#
# Keys in user/settings.json are deep-merged: objects are merged recursively,
# scalars are overwritten, arrays are combined without duplicates, and a hook
# entry replaces an existing entry that runs the same command. Every other
# existing setting is kept. A timestamped backup of the target
# is written next to it first. Hooks in user/hooks/ are copied to the hooks
# directory next to the target. Safe to run again.

set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/settings.json"
DST="${1:-$HOME/.claude/settings.json}"
command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

mkdir -p "$(dirname "$DST")"
[ -s "$DST" ] || echo '{}' > "$DST"
jq -e . "$DST" >/dev/null || { echo "$DST is not valid JSON; fix it first" >&2; exit 1; }

HOOKS_SRC="$(cd "$(dirname "$0")" && pwd)/hooks"
HOOKS_DST="$(dirname "$DST")/hooks"
if [ -d "$HOOKS_SRC" ]; then
  mkdir -p "$HOOKS_DST"
  for f in "$HOOKS_SRC"/*.sh; do
    [ -e "$f" ] || continue
    if ! cmp -s "$f" "$HOOKS_DST/$(basename "$f")"; then
      install -m 755 "$f" "$HOOKS_DST/"
      echo "Installed hook $HOOKS_DST/$(basename "$f")"
    fi
  done
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
jq -s '
  def union(a; b): a + [b[] | select(. as $x | (a | any(.[]; . == $x)) | not)];
  def merge(a; b):
    if (a | type) == "object" and (b | type) == "object" then
      reduce (b | keys_unsorted[]) as $k (a; .[$k] = merge(a[$k]; b[$k]))
    elif (a | type) == "array" and (b | type) == "array" then union(a; b)
    else b end;
  .[0] as $dst | .[1] as $src
  | merge($dst; $src)
  | reduce (($src.hooks // {}) | keys_unsorted[]) as $event (.;
      [$src.hooks[$event][].hooks[]?.command] as $cmds
      | .hooks[$event] =
          [($dst.hooks[$event] // [])[]
           | select(all(.hooks[]?.command; . as $c | ($cmds | any(.[]; . == $c)) | not))]
          + $src.hooks[$event])
' "$DST" "$SRC" > "$tmp"

if jq -e --slurpfile a "$DST" --slurpfile b "$tmp" -n '$a == $b' >/dev/null; then
  echo "$DST already up to date"
  exit 0
fi

backup="$DST.bak.$(date +%Y%m%d-%H%M%S)"
cp "$DST" "$backup"
cat "$tmp" > "$DST"
echo "Updated $DST (backup: $backup)"
