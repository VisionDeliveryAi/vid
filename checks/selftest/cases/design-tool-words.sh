#!/bin/sh
# Purpose: selftest case — the design skill and the README name no outside design tool that is closing. A text check, gated
# on ViD's own skills beside checks/ (a project keeps no copy of them). Convicts when `DesignSync`, `composer` or
# `Claude Design` appears in skills/vid-design/SKILL.md or README.md. Env: CHECKS.
set -eu
D="$CHECKS/../skills/vid-design/SKILL.md"; M="$CHECKS/../README.md"
[ -f "$D" ] && [ -f "$M" ] || { echo 'needs skills/vid-design/SKILL.md and README.md'; exit 77; }
fail() { echo "design-tool-words: $*" >&2; exit 1; }
for f in "$D" "$M"; do
  h=$(grep -niE 'DesignSync|composer|Claude Design' "$f" | head -n 1) || h=''
  [ -z "$h" ] || fail "${f#"$CHECKS/../"} names a closing tool: $h"
done
exit 0
