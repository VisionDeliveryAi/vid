#!/bin/sh
# Purpose: selftest case — a design delta checked against the ratified design (BL-B3 R7, §7 case 1). On a made-up ratified design
# (grammar 0.9.2, C00 rows, a per-screen pack with spaced file names and index.json, P02 with states form and done, INVENTORY rows):
# a delta adding P02/questions and replacing P02/done by both its surface rows checks clean, prints the join's clean line and writes
# nothing. Each of the delta's own refusals on its own: an unnamed replacement; a replaces line naming a state only one side holds;
# a replaces line missing one of the state's two surface rows, or naming a row of another marker or a behaviour row on the same
# marker; `none` accepted for a state with no surface row and refused for one with rows; a folder name INVENTORY.md cites at HEAD;
# an unknown widens id; the returned file's head changed; P02's markers under another file name; the unreplaced form state changed
# by one byte, or missing; a changed tokens.css; no index.json returned; no vid-design-delta block. The merged join runs: an undrawn
# delta row prints `missing state` with no `no components canvas` line; a styled child without data-element in a new state prints
# `no identifier`. New states appended after the last ratified state, closing tags after them, pass rule 7. A ratified canvas
# that is a link to a file elsewhere in the project: check leaves the link and its target as they were. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/toy"; cd "$T/toy"
. "$CHECKS/selftest/fixtures/design-delta.sh"
fail() { echo "design-delta-check: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
N=2026-12-03-questions
dd_ratified
dd_delta $N
dd_snap > "$T/before"
# the clean delta
dd check "$DD"
[ "$DR" -eq 0 ] || fail 'the clean delta was refused'
grep -q '^ViD design-join: clean' "$T/out" || fail 'the join'"'"'s clean line was not printed'
dd_snap > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'check wrote into the project'
dd; [ "$DR" -eq 2 ] || fail 'no subcommand was not a usage error'
# refused: one case at a time, each from the clean delta
refused() { # refused <what> <line fragment>
  dd check "$DD"; [ "$DR" -eq 1 ] || fail "$1 was not refused (exit $DR)"
  grep -qF -- "$2" "$T/out" || fail "$1: no line holding \"$2\""
  grep -q '^ViD design-join' "$T/out" && fail "$1: the join ran over a refused delta"
  dd_delta $N; return 0; }
dd_block vid-design-delta none
refused 'an unnamed replacement' 'P02/done is in the ratified manifest and no replaces line names it'
dd_block vid-design-delta 'replaces | P02/done | ROW-003,ROW-004
replaces | P02/questions | none'
refused 'a replaces line naming a state the ratified manifest lacks' 'replaces P02/questions: the ratified manifest has no row for it'
dd_block vid-design-delta 'replaces | P02/done | ROW-003,ROW-004
replaces | P01/empty | none'
refused 'a replaces line naming a state the delta manifest lacks' 'replaces P01/empty: the delta manifest has no row for it'
dd_block vid-design-delta 'replaces | P02/done | ROW-003'
refused 'a replaces line missing a surface row' 'replaces P02/done: ROW-004 missing'
dd_block vid-design-delta 'replaces | P02/done | ROW-003,ROW-004,ROW-002'
refused 'a replaces line naming another marker'"'"'s row' 'replaces P02/done: ROW-002 is not a surface row of P02/done'
dd_block vid-design-delta 'replaces | P02/done | ROW-003,ROW-004,ROW-005'
refused 'a replaces line naming a behaviour row' 'replaces P02/done: ROW-005 is not a surface row of P02/done'
dd_block vid-design-delta 'replaces | P02/done | none'
refused 'none for a state with surface rows' 'replaces P02/done: none, but P02/done has surface rows ROW-003,ROW-004'
dd_block vid-design-delta 'replaces | P02/done | ROW-003,ROW-004
widens | ROW-099 | P02/questions'
refused 'an unknown widens id' 'widens ROW-099: no such row'
# a folder name INVENTORY.md already cites, as HEAD holds it (the tree's rows are the delta's own, written before merge)
cp INVENTORY.md "$T/inv"; sed 's/the fields | REQ-002/the fields (drawn again in design delta 2026-12-03-questions) | REQ-002/' "$T/inv" > INVENTORY.md
git -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'an earlier delta of that name' -- INVENTORY.md
refused 'a folder name already cited' 'INVENTORY.md already cites "design delta 2026-12-03-questions)"'
git reset -q HEAD~1; cp "$T/inv" INVENTORY.md
P="$DD/pack/P02 Apply now.dc.html"
sed 's/charset="utf-8"/charset="UTF-8"/' "$P" > "$T/p"; cp "$T/p" "$P"
refused 'a changed head' 'P02 Apply now.dc.html: the text before its first marker differs from the ratified file'"'"'s at line 2'
mv "$P" "$DD/pack/P02 Apply.dc.html"
refused 'P02 under another file name' 'P02 Apply.dc.html holds P02/form, which the ratified pack draws in "P02 Apply now.dc.html"'
sed 's/padding: 8px/padding: 9px/' "$P" > "$T/p"; cp "$T/p" "$P"
refused 'the unreplaced form state changed by one byte' 'P02 Apply now.dc.html: P02/form differs from the ratified state at its line 2'
printf '%s\n%s\n%s\n%s\n' "$DD_HEAD" "$DD_DONE2" "$DD_QUEST" "$DD_TAIL" > "$P"
refused 'the form state missing' 'P02 Apply now.dc.html: P02/form is missing'
printf ':root { --ink: #333; }\n' > "$DD/pack/tokens.css"
refused 'a changed tokens.css' 'tokens.css differs from the ratified pack'"'"'s'
rm "$DD/pack/index.json"
refused 'no index.json returned' 'the ratified pack has index.json and the delta'"'"'s pack/ has none'
awk '/^```vid-design-delta/ { skip = 1 } !skip { print } skip && /^```$/ { skip = 0 }' "$DD/DESIGN-DELTA-BRIEF.md" > "$T/b"; cp "$T/b" "$DD/DESIGN-DELTA-BRIEF.md"
refused 'no vid-design-delta block' 'the delta brief has no vid-design-delta block'
# accepted: an identical tokens.css comes back; none for a state with no surface row
cp design/screens/tokens.css "$DD/pack/tokens.css"
dd check "$DD"; [ "$DR" -eq 0 ] || fail 'an identical tokens.css was refused'
dd_delta $N
dd_block vid-design-manifest 'P02 | questions | REQ-003 | pins: three questions
P02 | done | REQ-002 | pins: the thanks note and a link home
P01 | empty | REQ-001 | pins: the empty note and a hint'
dd_block vid-design-delta 'replaces | P02/done | ROW-003,ROW-004
replaces | P01/empty | none'
sed 's/<p data-element="empty">nothing yet<\/p>/<p data-element="empty">nothing yet — try the search<\/p>/' "design/screens/P01 Home.dc.html" > "$DD/pack/P01 Home.dc.html"
dd check "$DD"; [ "$DR" -eq 0 ] || fail 'replaces none for a state with no surface row was refused'
# the merged join: an undrawn delta row is missing, the ratified C00 rows are merged
dd_delta $N
dd_block vid-design-manifest 'P02 | questions | REQ-003 | pins: three questions
P02 | done | REQ-002 | pins: the thanks note and a link home
P02 | review | REQ-003 | pins: the answers read back'
dd check "$DD"; [ "$DR" -eq 1 ] || fail 'an undrawn delta row was not refused by the join'
grep -q '^missing state  *P02/review' "$T/out" || fail 'no missing state line for P02/review'
grep -q 'no components canvas' "$T/out" && fail 'the ratified C00 rows were not merged'
# a styled child without data-element in a new state
dd_delta $N
sed 's/<label data-element="q1" style/<label style/' "$DD/pack/P02 Apply now.dc.html" > "$T/p"; cp "$T/p" "$DD/pack/P02 Apply now.dc.html"
dd check "$DD"; [ "$DR" -eq 1 ] && grep -q '^no identifier  *P02/questions' "$T/out" || fail 'a styled element without data-element in a new state did not print no identifier'
# new states appended after the last ratified state, kept whole, closing tags after them
dd_delta $N
dd_block vid-design-manifest 'P02 | questions | REQ-003 | pins: three questions'
dd_block vid-design-delta none
printf '%s\n%s\n%s\n%s\n%s\n' "$DD_HEAD" "$DD_FORM" "$DD_DONE" "$DD_QUEST" "$DD_TAIL" > "$DD/pack/P02 Apply now.dc.html"
dd check "$DD"; [ "$DR" -eq 0 ] || fail 'new states after the last ratified state were refused'
dd_snap > "$T/after"; diff "$T/before" "$T/after" | grep '^[<>]' | grep -v '\.vid/' && fail 'check wrote into the project'
# a ratified canvas that is a link (an absolute one, to design/source/): check copies the bytes, never writes through the link
mkdir -p design/source
cp "design/screens/P02 Apply now.dc.html" design/source/P02.html
rm "design/screens/P02 Apply now.dc.html"; ln -s "$PWD/design/source/P02.html" "design/screens/P02 Apply now.dc.html"
git add -A && git -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'P02 drawn from design/source'
cp design/source/P02.html "$T/p02"
dd_delta $N
dd check "$DD"; [ "$DR" -eq 0 ] || fail 'the clean delta over a linked ratified canvas was refused'
cmp -s "$T/p02" design/source/P02.html || fail 'check wrote through the linked ratified canvas into design/source/P02.html'
[ -L "design/screens/P02 Apply now.dc.html" ] || fail 'check replaced the linked ratified canvas'
exit 0
