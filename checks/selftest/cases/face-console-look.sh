#!/bin/sh
# Purpose: selftest case — EW-6, the DevAgent console's look (its port to the approved design): the console draws with the
# design's own tokens, never the owner's panel's colours. Convicts unless hooks/face/console.tsx names none of the owner's
# panel's colours (INK.claude, TINT.claude, LINE, FILL), and unless hooks/face/consolesvg.ts carries the design's light and
# dark tokens with the dark ones under prefers-color-scheme. The panel's test kit reads no file, so this reads the sources.
# Gated on the plugin's hooks/face/ beside checks/. Env: CHECKS.
set -eu
P=$(cd "$CHECKS/.." && pwd -P); C="$P/hooks/face/console.tsx"; S="$P/hooks/face/consolesvg.ts"
[ -f "$C" ] || { echo 'needs the plugin'"'"'s hooks/face/'; exit 77; }
fail() { echo "face-console-look: $*" >&2; exit 1; }
[ -f "$S" ] || fail 'no hooks/face/consolesvg.ts: the console draws no picture of the design'
grep -nE '\bINK\.claude\b|\bTINT\.claude\b|\bLINE\b|\bFILL\b' "$C" && fail "console.tsx draws with the owner's panel colours"
for t in "bg: '#f6f7f5'" "accent: '#1f6f5c'" "'warn-soft': '#fbf0de'" "'hub-soft': '#e6ecf6'" "bg: '#141917'" "accent: '#5fc2a6'" "'warn-soft': '#3a2d17'" "'hub-soft': '#1e2a3d'"; do
  grep -qF "$t" "$S" || fail "consolesvg.ts lacks the design's token $t"
done
grep -qF '@media (prefers-color-scheme: dark)' "$S" || fail 'consolesvg.ts has no dark block'
echo 'face-console-look: the design'"'"'s tokens, none of the owner'"'"'s colours'
