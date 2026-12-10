#!/bin/sh
# Purpose: selftest case — one page says what each mode proves. WHAT-EACH-MODE-PROVES.md, in the tutorials folder, holds one table whose
# columns, after the first, are the three modes (local auto, GitHub auto, GitHub manual), every row of it as wide, with a row for
# who builds, who writes the tests, a test shown failing first and a fault planted, what a row is decided from, who reads the
# change and what ViD holds; after the table, one paragraph for each mode, opened by its name in bold, on what it takes on trust.
# The README's "Three ways to work", the help skill's three ways (by the plugin's own path) and START-HERE's "Three ways to run it"
# each link the page. Needs README.md, the skills and the tutorials beside checks/ (exit 77 without them). Env: CHECKS.
# selftest-reads: the whole tree — the page in the tutorials folder, README.md, skills/vid-help/SKILL.md and the tutorials folder's START-HERE.md, which link it
set -eu
fail() { echo "docs-mode-proof: $*" >&2; exit 1; }
R=$CHECKS/..; D=$R/docs; TU=$D/tutorials; TL=docs; TL=$TL/tutorials; PG=WHAT-EACH-MODE-PROVES.md
P=$TU/$PG; H=$R/skills/vid-help/SKILL.md; S=$TU/START-HERE.md
[ -f "$R/README.md" ] && [ -f "$H" ] && [ -f "$S" ] || { echo 'docs-mode-proof: needs README.md, the skills and the tutorials'; exit 77; }
[ -f "$P" ] || fail "$TL/$PG does not exist"
# the table: its header's cells, bold and spaces stripped
cells() { printf '%s\n' "$1" | awk -F'|' '{ for (i = 2; i < NF; i++) { c = $i; gsub(/\*/, "", c); gsub(/^[ \t]+|[ \t]+$/, "", c); print tolower(c) } }'; }
[ "$(grep -c '^|' "$P")" -gt 0 ] || fail 'the page has no table'
awk '/^\|/ { t = 1 } t && !/^\|/ { e = 1 } e && /^\|/ { exit 1 }' "$P" || fail 'the page has more than one table'
HD=$(grep '^|' "$P" | head -n 1)
[ "$(cells "$HD" | sed -n '2,$p' | paste -sd '/' -)" = 'local auto/github auto/github manual' ] || fail "the table's columns are not one per mode: $HD"
grep '^|' "$P" | awk -F'|' '{ if (NF != 6) { print; exit 1 } }' > /dev/null || fail "a row of the table is not one cell per mode: $(grep '^|' "$P" | awk -F'|' 'NF != 6' | head -n 1)"
FC=$(grep '^|' "$P" | sed -n '3,$p' | awk -F'|' '{ c = $2; gsub(/\*/, "", c); print tolower(c) }')
for w in 'who builds' 'who writes the tests' 'failing first' 'fault' 'decided from' 'who reads the change' 'vid holds'; do
  printf '%s\n' "$FC" | grep -qF "$w" || fail "the table has no row for: $w"; done
[ "$(printf '%s\n' "$FC" | grep -c .)" = 6 ] || fail "the table does not have six rows: $(printf '%s\n' "$FC" | grep -c .)"
# one paragraph a mode after the table, on what it takes on trust
AF=$(awk '/^\|/ { t = 1; next } t' "$P")
for m in 'Local auto' 'GitHub auto' 'GitHub manual'; do
  printf '%s\n' "$AF" | grep -q "^\*\*$m" || fail "no paragraph after the table opens with $m"
  printf '%s\n' "$AF" | awk -v m="**$m" 'index($0, m) == 1 { f = 1 } f && /^$/ { exit } f' | grep -qi 'trust' || fail "$m's paragraph does not say what it takes on trust"; done
# the links
sec() { awk -v h="$2" 'index($0, h) == 1 { f = 1; next } f && /^## / { exit } f' "$1"; }
sec "$R/README.md" '## Three ways to work' | grep -qF "]($TL/$PG)" || fail "the README's Three ways to work does not link the page"
sec "$H" '## The three ways to work' | grep -qF "\${CLAUDE_PLUGIN_ROOT}/$TL/$PG" || fail "the help skill's three ways do not name the page by the plugin's path"
sec "$S" '## Three ways to run it' | grep -qF "]($PG)" || fail "START-HERE's Three ways to run it does not link the page"
echo 'docs-mode-proof: ok'
