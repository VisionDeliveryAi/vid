#!/bin/sh
# Purpose: selftest case — a design delta merged into the tree (BL-B3 R7, §7 case 2). On design-delta-check's toy, the delta also
# returning a new screen in its own spaced file: merge with a changed or an untracked file under design/ is refused and writes
# nothing; merge of a refused delta writes nothing; then merge writes each returned file byte-identical to the delta's, the merged
# index.json (each file listed once, the new one at the end, P02 taking the delta's components), and DESIGN-BRIEF.md with P02/done's
# row swapped at its own line, the new rows at the block's end and every other line unchanged; the join on the tree exits 0.
# Merge's own preconditions (no commit; design/ or DESIGN-BRIEF.md differs from HEAD) are the session's to fix, on a
# line of their own, never `refused:` and never sent back to whoever draws the delta. The rows R4 writes into the tree before
# merge in ticket mode do not refuse it: the re-pinned rows ending `(drawn again in design delta <name>)`, and a second delta's
# `replaces | P01/empty | none` with P01/empty's new surface row in the tree. That second delta's index gives P01 an empty
# component list, which replaces the ratified one; and on a DESIGN-BRIEF.md with no final newline, merge adds none.
# Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/toy"; cd "$T/toy"
. "$CHECKS/selftest/fixtures/design-delta.sh"
fail() { echo "design-delta-merge: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
N=2026-12-03-questions
dd_ratified
dd_delta $N
dd_block vid-design-manifest 'P02 | questions | REQ-003 | pins: three questions
P02 | done | REQ-002 | pins: the thanks note and a link home
P04 | default | REQ-004 | pins: the desk'
printf '<!-- @screen P04 state=default reqs=REQ-004 -->\n<div data-element="desk">the desk</div>\n' > "$DD/pack/P04 Help desk.dc.html"
printf '{"layout": "per-screen", "files": ["P02 Apply now.dc.html", "P04 Help desk.dc.html"], "components": {"P02": ["C00-forms.dc.html", "C00-buttons.dc.html"]}}\n' > "$DD/pack/index.json"
dd check "$DD"; [ "$DR" -eq 0 ] || fail 'the delta does not check clean'
# refused: a changed file under design/, an untracked one, a refused delta — each writing nothing
printf ':root { --ink: #333; }\n' > design/screens/tokens.css
dd_snap > "$T/before"; dd merge "$DD"
HL='ViD design-delta: design/ or DESIGN-BRIEF.md differs from HEAD — put them back first:'
[ "$DR" -eq 1 ] && grep -qxF "$HL" "$T/out" || fail 'merge over a changed design file was not refused on its own line'
! grep -q '^refused:' "$T/out" && ! grep -q 'goes back to whoever draws it' "$T/out" || fail 'a changed design file, the session'"'"'s to put back, was printed as a refusal of the delta'
dd_snap > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'a refused merge wrote'
git checkout -q -- design
printf 'draft\n' > design/screens/notes.html
dd_snap > "$T/before"; dd merge "$DD"
[ "$DR" -eq 1 ] && grep -qxF "$HL" "$T/out" || fail 'merge with an untracked design file was not refused on its own line'
! grep -q '^refused:' "$T/out" && ! grep -q 'goes back to whoever draws it' "$T/out" || fail 'an untracked design file, the session'"'"'s to remove, was printed as a refusal of the delta'
dd_snap > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'a refused merge wrote'
rm design/screens/notes.html
cp "$DD/pack/P02 Apply now.dc.html" "$T/keep"
printf '%s\n%s\n%s\n%s\n' "$DD_HEAD" "$DD_DONE2" "$DD_QUEST" "$DD_TAIL" > "$DD/pack/P02 Apply now.dc.html"
dd_snap > "$T/before"; dd merge "$DD"
[ "$DR" -eq 1 ] && grep -q 'P02/form is missing' "$T/out" || fail 'a refused delta was merged'
dd_snap > "$T/after"; cmp -s "$T/before" "$T/after" || fail 'merge of a refused delta wrote'
cp "$T/keep" "$DD/pack/P02 Apply now.dc.html"
# no commit at all: the session's to fix too
mkdir "$T/bare" "$T/bare/d"
( cd "$T/bare" && DR=0; sh "$CHECKS/design-delta.sh" merge d > "$T/out" 2>&1 || DR=$?; [ "$DR" -eq 1 ] ) || fail 'merge outside a repository with a commit did not exit 1'
grep -q '^ViD design-delta: merge needs a git repository with a commit' "$T/out" && ! grep -q '^refused:' "$T/out" && ! grep -q 'goes back to whoever draws it' "$T/out" || fail 'merge without a commit was not told on its own line'
# R4's rows in the tree first, as ticket mode writes them: P02/done's two rows re-pinned, the new states' rows
awk -v n="$N" '/^ROW-00[34] / { sub(/\| the thanks note \|/, "| the thanks note and a link home (drawn again in design delta " n ") |") }
  $0 == "```" && m { print "ROW-006 | surface | /apply | anonymous | P02/questions | three questions | REQ-003 | tests/t.sh"; print "ROW-007 | surface | /help | anonymous | P04/default | the desk | REQ-004 | tests/t.sh" }
  /^```vid-inventory/ { m = 1 } { print }' INVENTORY.md > "$T/inv" && mv "$T/inv" INVENTORY.md
[ "$(grep -c "(drawn again in design delta $N)" INVENTORY.md)" -eq 2 ] || fail 'the toy did not take R4'"'"'s re-pinned rows'
cp INVENTORY.md "$T/inv1"
# the merge
cp DESIGN-BRIEF.md "$T/brief0"
dd merge "$DD"
[ "$DR" -eq 0 ] || fail 'the merge was refused'
grep -qx 'merged: 2 files, 1 rows replaced, 2 rows added' "$T/out" || fail 'no merged line'
grep -q '^ViD design-join: clean' "$T/out" || fail 'no clean line after the merge'
cmp -s "$DD/pack/P02 Apply now.dc.html" "design/screens/P02 Apply now.dc.html" || fail 'the returned P02 file is not byte-identical in the tree'
cmp -s "$DD/pack/P04 Help desk.dc.html" "design/screens/P04 Help desk.dc.html" || fail 'the new P04 file is not byte-identical in the tree'
sh "$CHECKS/design-join.sh" --index design/screens > "$T/ix"
[ "$(grep -c '^file ' "$T/ix")" -eq 5 ] || fail "the merged index lists $(grep -c '^file ' "$T/ix") files, not 5"
[ "$(grep -cx 'file P02 Apply now.dc.html' "$T/ix")" -eq 1 ] || fail 'P02'"'"'s file is not listed once'
[ "$(grep '^file ' "$T/ix" | tail -n 1)" = 'file P04 Help desk.dc.html' ] || fail 'the new file is not listed at the end'
grep -qx 'layout per-screen' "$T/ix" || fail 'the merged index lost its layout'
grep -qx 'component P02 C00-buttons.dc.html' "$T/ix" && grep -qx 'component P02 C00-forms.dc.html' "$T/ix" || fail 'P02 does not take the delta'"'"'s components'
grep -qx 'component P01 C00-forms.dc.html' "$T/ix" && ! grep -qx 'component P01 C00-buttons.dc.html' "$T/ix" || fail 'P01'"'"'s components changed'
awk '$0 == "P02 | done | REQ-002 | pins: the thanks note" { print "P02 | done | REQ-002 | pins: the thanks note and a link home"; next }
  /^```vid-design-manifest/ { m = 1 } m && $0 == "```" { print "P02 | questions | REQ-003 | pins: three questions"; print "P04 | default | REQ-004 | pins: the desk"; m = 0 } { print }' "$T/brief0" > "$T/brief1"
cmp -s "$T/brief1" DESIGN-BRIEF.md || { diff "$T/brief1" DESIGN-BRIEF.md >&2 || true; fail 'DESIGN-BRIEF.md is not the merged brief'; }
sh "$CHECKS/design-join.sh" > "$T/out" 2>&1 || fail 'the join on the merged tree was refused'
cmp -s "$T/inv1" INVENTORY.md || fail 'merge wrote INVENTORY.md'
# a second delta, on the first committed and a brief with no final newline: replaces | P01/empty | none, its new surface row in the tree
c=$(cat DESIGN-BRIEF.md); printf '%s' "$c" > DESIGN-BRIEF.md
git add -A && git -c user.name=selftest -c user.email=selftest@example.invalid commit -qm 'the first delta'
N2=2026-12-04-empty
dd_delta $N2
dd_block vid-design-manifest 'P01 | empty | REQ-001 | pins: the empty note and a start link'
dd_block vid-design-delta 'replaces | P01/empty | none'
rm "$DD/pack/P02 Apply now.dc.html"
printf '%s\n<!-- @screen P01 state=default reqs=REQ-001 -->\n<ul data-element="list">the list</ul>\n<!-- @screen P01 state=empty reqs=REQ-001 -->\n<p data-element="empty">nothing yet <a data-element="start" style="color: blue" href="#">Start</a></p>\n%s\n' "$DD_HEAD" "$DD_TAIL" > "$DD/pack/P01 Home.dc.html"
printf '{"layout": "per-screen", "files": ["P01 Home.dc.html"], "components": {"P01": []}}\n' > "$DD/pack/index.json"
awk '$0 == "```" && m { print "ROW-008 | surface | /home | anonymous | P01/empty | the empty note and a start link | REQ-001 | tests/t.sh"; m = 0 }
  /^```vid-inventory/ { m = 1 } { print }' INVENTORY.md > "$T/inv" && mv "$T/inv" INVENTORY.md
cp DESIGN-BRIEF.md "$T/brief2"
dd merge "$DD"
[ "$DR" -eq 0 ] || fail 'replaces | P01/empty | none was refused once R4 wrote P01/empty'"'"'s new surface row in the tree'
grep -qx 'merged: 1 files, 1 rows replaced, 0 rows added' "$T/out" || fail 'no merged line for the second delta'
sh "$CHECKS/design-join.sh" --index design/screens > "$T/ix"
! grep -q '^component P01 ' "$T/ix" || fail 'P01 kept the ratified components: the delta'"'"'s explicitly empty list must replace them'
grep -qx 'component P02 C00-buttons.dc.html' "$T/ix" || fail 'P02 lost its components in the second merge'
awk '$0 == "P01 | empty | REQ-001 | pins: the empty note" { print "P01 | empty | REQ-001 | pins: the empty note and a start link"; next } { print }' "$T/brief2" > "$T/brief3"
c=$(cat "$T/brief3"); printf '%s' "$c" > "$T/brief3"
[ -n "$(tail -c 1 DESIGN-BRIEF.md)" ] || fail 'merge added a final newline to a DESIGN-BRIEF.md that had none'
cmp -s "$T/brief3" DESIGN-BRIEF.md || { diff "$T/brief3" DESIGN-BRIEF.md >&2 || true; fail 'DESIGN-BRIEF.md is not the merged brief, every byte outside the block as it was'; }
exit 0
