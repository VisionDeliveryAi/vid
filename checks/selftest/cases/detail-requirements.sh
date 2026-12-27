#!/bin/sh
# Purpose: selftest case — the form of a requirement, where an answer goes, a rewriting (docs/specs/SPEC-DETAIL-SPEC.md, R4 to R6). Under the
# header's `detail:` prd.sh counts an item's table as part of its statement: its value needs a source (join 19), its number may stand in plain:
# (join 21), the pause shows it; a failure `moved <id>` lands in no lower tier and no later phase; over ten failures the note names the whole-set
# review. inventory.sh keeps each attack of a moved failure: the row gone, pointing elsewhere, or with another attempt, cases: or disable: is a
# GAP; pointed to the home with all of them it passes. Without detail: all of it reads as before. The texts, each convicted when it is taken
# out: vid-create-prd's one subject, one home, the places of a new answer and the rewriting; the case reader's brief, which gets no result; the
# review's questions, the cases without words and the old text against the new; the doors that point there. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/prd-094-good.md, skills/vid-create-prd/SKILL.md, skills/vid-create-prd/passes/case-reader.md, skills/vid-create-prd/passes/whole-set-review.md, skills/vid-add/SKILL.md, skills/vid-fix/SKILL.md, skills/vid-develop/SKILL.md — the fixture and the texts it reads by name
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export HOME="$T/home"; mkdir -p "$HOME"; printf '[user]\n\tname = selftest\n\temail = selftest@example.invalid\n' > "$HOME/.gitconfig"
GIT_CEILING_DIRECTORIES=$T; export GIT_CEILING_DIRECTORIES; cd "$T"
fail() { echo "detail-requirements: $*" >&2; grep '^GAP' out >&2 2> /dev/null | head -n 5; exit 1; }
awk 'NR <= 3 && /^grammar: 0\.9\.4$/ { print "grammar: 0.26.11.1.2"; next }
  /^(REQ|INV)-[0-9]+( AMENDED)? \|/ { if (match($0, /fail-if: [^|]*[^ |]/)) { f = substr($0, RSTART + 9, RLENGTH - 9); n = 1; o = "(1) "
      while ((i = index(f, ", or ")) > 0) { o = o substr(f, 1, i - 1) "; (" ++n ") "; f = substr(f, i + 5) }
      $0 = substr($0, 1, RSTART + 8) o f substr($0, RSTART + RLENGTH) }
    print $0 " | plain: The owner reads this rule in plain words"; next } { print }' "$CHECKS/selftest/fixtures/prd-094-good.md" > base.md
# d <file>: with detail: normal → v.md
d() { awk 'NR <= 3 && /^grammar: / { print; print "detail: normal"; next } { print }' "$1" > v.md; }
prd() { RC=0; sh "$CHECKS/prd.sh" "$@" > out 2>&1 || RC=$?; }
# the table: REQ-001 is authoritative, its sources say no 47
grep -q '^REQ-001 .*authority: authoritative' base.md || fail 'the fixture changed: REQ-001 is not authoritative'
awk 'index($0, "REQ-001 | ") == 1 { $0 = $0 " | table: feed up -> sent; feed down 47 hours -> held" } { print }' base.md > t.md
prd t.md; [ "$RC" = 0 ] || fail 'a table is read otherwise with no detail:'
d t.md; prd v.md; [ "$RC" != 0 ] && grep -qF "GAP  join 19 (REQ-001): value '47'" out || fail "a table's value needs no source"
sed '/^REQ-020 | /s/plain: [^|]*$/plain: A digest is held for 47 hours/' base.md | awk 'index($0, "REQ-020 | ") == 1 { $0 = $0 " | table: feed down 47 hours -> held" } { print }' > p.md
prd p.md; grep -qF "GAP  join 21 (REQ-020): plain: holds the number '47'" out || fail 'a number of the table alone is taken in plain: with no detail:'
d p.md; prd v.md --pause; ! grep -qF 'GAP  join 21 (REQ-020)' out || fail "the table's number is refused in plain:"; grep -q '^  REQ-020 | plain: .* | rule: .* | table: feed down 47 hours -> held$' out || fail 'the pause does not show the table'
# over ten failures
F='(1) a'; for n in 2 3 4 5 6 7 8 9 10 11; do F="$F; ($n) a$n"; done
awk -v f="$F" 'index($0, "REQ-001 | ") == 1 { sub(/fail-if: [^|]*\|/, "fail-if: " f " |") } { print }' base.md > e.md; sed '/^- .* — final — /d' e.md > e2.md
prd e2.md; grep -q '^NOTE  REQ-001 — 11 numbered failures, over 10: split it where the owner' out || fail 'the size note changed with no detail:'
d e2.md; prd v.md; grep -q '^NOTE  REQ-001 — 11 numbered failures, over 10: the whole-set review asks whether it is one subject' out || fail 'the size note does not name the review'
# one home: REQ-003's (T1, pilot) first failure moves to a new requirement
mv0() { P3=$(grep '^REQ-003 | ' base.md); A1=$(printf '%s' "$P3" | sed 's/.*fail-if: (1) //; s/; (2) .*//'); { cat base.md; printf '\n### 2026-08-30 (one home)\n\n```vid-prd\n'
    printf 'REQ-900 | functional | %s | The rule has one home. | fail-if: (1) %s | serves: one telling | authority: authoritative | source: seed | phase: %s | feature: FEAT-01 | plain: The rule stands here alone\n' "$1" "$A1" "$2"
    printf '%s\n```\n' "$(printf '%s' "$P3" | sed "s/^REQ-003 /REQ-003 AMENDED /; s/fail-if: (1) [^|]*; (2) /fail-if: (1) /") | arms: 1 moved REQ-900, 2 retained"; } > m.md; d m.md; prd v.md; }
mv0 T1 pilot; ! grep -q 'GAP  join \(14\|23\)' out || fail 'a failure moved to a home as strict and as early is refused'
mv0 T0 pilot; ! grep -q 'GAP  join \(14\|23\)' out || fail 'a stricter home is refused'
mv0 T2 pilot; grep -qF 'GAP  join 23 (REQ-003 AMENDED): arm 1 moved to REQ-900, a T2 item, and REQ-003 is T1' out || fail 'a moved failure gets a lower tier'; prd m.md; ! grep -q 'join 23' out || fail 'a move is judged with no detail:'
mv0 T1 pilot; awk '/^REQ-003 AMENDED/ { print; l = $0; next } /^REQ-900 \| / { h = $0 } /^```$/ && l != "" { sub(/^REQ-900 /, "REQ-900 AMENDED ", h); sub(/\| T1 \|/, "| T2 |", h); sub(/phase: pilot/, "phase: later", h); print h " | arms: 1 retained"; l = "" } { print }' v.md > v2.md; prd v2.md
grep -qF 'arm 1 moved to REQ-900, a T2 item' out && grep -qF 'arm 1 moved to REQ-900, which comes later' out || fail 'the home is lowered by its own row of the same change'
mv0 T2 later; awk '/^REQ-900 \| / { h = $0; print; g = $0; sub(/^REQ-900 /, "REQ-901 ", g); print g; next } /^REQ-003 AMENDED/ { print; sub(/^REQ-900 /, "REQ-900 AMENDED ", h); sub(/\| T2 \|/, "| T1 |", h); sub(/phase: later/, "phase: pilot", h); sub(/fail-if: \(1\) [^|]* \|/, "fail-if: (1) it is told twice |", h); print h " | arms: 1 moved REQ-901"; next } { print }' v.md > v2.md; prd v2.md
grep -qF 'GAP  join 23 (REQ-900 AMENDED): arm 1 moved to REQ-901, a T2 item' out || fail 'a failure moved twice in one change ends in a lower home'
mv0 T1 later; grep -qF 'GAP  join 23 (REQ-003 AMENDED): arm 1 moved to REQ-900, which comes later' out || fail 'a moved failure gets a later phase'
# its attacks and their faults
mkdir p; cd p; git init -q .; printf '```vid-placement\napp/\ntests/\n```\n' > CLAUDE.md; mkdir -p tests; printf 'ROW REQ HOS\n' > tests/test_a.py
rq() { printf '# PRD\ngrammar: 0.26.11.1.2\n%s\n## Items\n\n```vid-prd\nREQ-012 | functional | T0 | mail | fail-if: (1) sent with consent off; (2) sent twice\nREQ-900 | functional | T0 | consent | fail-if: (1) sent with consent off\n%s```\n' "$1" "$2" > PRD.md; }
A='REQ-012 AMENDED | functional | T0 | mail | fail-if: (1) sent twice | arms: 1 moved REQ-900, 2 retained
'
iv() { printf '# Inventory\n\n```vid-inventory\ngrammar: 0.9.3\nROW-001 | behavior | send | user | n/a | consent off: no mail. Fails if one goes | REQ-012 | owed: spec-only — first stage\n%s```\n' "$1" > INVENTORY.md; RC=0; sh "$CHECKS/inventory.sh" > ../out 2>&1 || RC=$?; }
H='hostility | HOS-001 | send with consent off by the form | protects: REQ-012 | disable: the consent check | owed: spec-only — first stage | cases: [1] the form; [2] the import
'
rq 'detail: normal
' "$A"; iv "$H"; git add -A; git commit -qm base; cd "$T"; cd p
sw() { printf '%s\n' "$H" | sed "$1"; }
ok() { iv "$(sw "$1")
"; ! grep -q '^GAP  HOS-001' ../out || { cd "$T"; fail "refused: $2"; }; }
no() { iv "$(sw "$1")
"; [ "$RC" != 0 ] && grep -qF "GAP  HOS-001 — $2" ../out || { cd "$T"; fail "passes: $2"; }; }
ok '' 'the attack as it was'; ok 's/REQ-012/REQ-900/' 'the attack pointed to the home'
no 's/^hostility.*//' 'it attacked REQ-012, whose failure moved to REQ-900, and is gone'; no 's/REQ-012/REQ-777/' 'it attacked REQ-012, whose failure moved to REQ-900, and protects neither now'
for s in 's/ by the form//' 's/; \[2\] the import//' 's/the consent check/the button/'; do no "s/REQ-012/REQ-900/; $s" 'it moved with a failure of REQ-012, and its attempt, its cases: or its disable: is another'; done
no 's/REQ-012/REQ-012, REQ-900/; s/; \[2\] the import//' 'it moved with a failure of REQ-012, and its attempt'
B="REQ-012 AMENDED | functional | T0 | mail | fail-if: (1) sent twice | arms: 1 retained
"; rq 'detail: normal
' "$A$B"; no 's/^hostility.*//' 'it attacked REQ-012, whose failure moved to REQ-900, and is gone'
rq 'detail: normal
' "$(printf '%s' "$A" | sed 's/2 retained/2 withdrawn A-010/')
"; no 's/REQ-012/REQ-900/; s/; \[2\] the import//' 'it moved with a failure of REQ-012, and its attempt'
iv "$(sw 's/^hostility.*//')
"; grep -q '^NOTE  HOS-001 — it attacked REQ-012' ../out || fail 'an attack gone beside a withdrawal is not named'
# the home shared the attack before; an old withdrawal, or an old move, is no excuse for this change
rq 'detail: normal
' ''; iv "$(sw 's/REQ-012/REQ-012, REQ-900/')
"; git add -A; git commit -qm shared; rq 'detail: normal
' "$A"; no 's/^hostility.*//' 'it attacked REQ-012, whose failure moved to REQ-900, and is gone'; no 's/REQ-012/REQ-900/; s/; \[2\] the import//' 'it moved with a failure of REQ-012, and its attempt'; ok 's/REQ-012/REQ-900/' 'a shared attack kept by the home'
O='REQ-012 AMENDED | functional | T0 | mail | fail-if: (1) sent with consent off; (2) sent twice | arms: 1 retained, 2 retained, 3 withdrawn A-010
'; rq 'detail: normal
' "$O"; iv "$H"; git add -A; git commit -qm withdrawn; rq 'detail: normal
' "$O$A"; no 's/^hostility.*//' 'it attacked REQ-012, whose failure moved to REQ-900, and is gone'
iv "$(sw 's/REQ-012/REQ-900, REQ-012/')
"; git add -A; git commit -qm moved; ok 's/^hostility.*//' 'an attack of the home, taken away by a later change'
rq '' "$A"; iv "$(sw 's/^hostility.*//')
"; ! grep -q 'whose failure moved' ../out || fail 'a moved attack is asked for with no detail:'
cd "$T"
# the texts
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/skills/vid-create-prd" ] || { echo 'needs skills/'; exit 77; }
flat() { tr '\n' ' ' < "$1" | tr -s ' '; }
cat > want <<'W'
vid-create-prd/SKILL.md	Split it only where the two parts would be changed by different decisions *and* each keeps a failure of its own that never needs the other part.
vid-create-prd/SKILL.md	only the review writes `together: <the closest split, and why not>`
vid-create-prd/SKILL.md	one demand requirement (never an invariant, which can hold no fail-if and gets one attack test only)
vid-create-prd/SKILL.md	each with its ways in, its attack tests and their planted faults; the home takes the strictest tier and the earliest phase among them
vid-create-prd/SKILL.md	The first line that fits counts
vid-create-prd/SKILL.md	**Where a new answer goes.** Wherever a requirement changes, here or through any door, the first of these that fits:
vid-create-prd/SKILL.md	An answer on a new subject never lands inside another requirement.
vid-create-prd/SKILL.md	**Every old sentence is accounted for,**
vid-create-prd/SKILL.md	is read by a fresh agent and the second reader, both,
vid-create-prd/SKILL.md	| Case reader (§6, a rewriting; 7a) | `passes/case-reader.md` |
vid-create-prd/passes/case-reader.md	must not receive: any result of a case, in any words; NOTES.md; INVENTORY.md;
vid-create-prd/passes/case-reader.md	Write the result the TEXT gives, never the one you find sensible.
vid-create-prd/passes/case-reader.md	A condition of the situation counts as it stands ("right after it ran out", "only where allowed")
vid-create-prd/passes/case-reader.md	Where the text gives no result, write `does not say`.
vid-create-prd/passes/whole-set-review.md	None of them is a finding for being absent from the text; one that the text contradicts is.
vid-create-prd/passes/whole-set-review.md	For each sentence and each condition of the old text ("only where allowed", "right after it ran out", "unless"), find it in the new one
vid-create-prd/passes/whole-set-review.md	Where over ten failures stay together, your finding writes the field
vid-add/SKILL.md	placed by vid-create-prd §6's "Where a new answer goes"
vid-fix/SKILL.md	"Where a new answer goes" there
vid-develop/SKILL.md	the answer goes where "Where a new answer goes" there puts it
W
n=0; while IFS='	' read -r f w; do n=$((n + 1)); flat "$R/skills/$f" > flat; grep -qF -- "$w" flat || fail "$f lacks: $w"; done < want; [ "$n" = 20 ] || fail 'the list of texts was cut'
echo 'detail-requirements: ok'
