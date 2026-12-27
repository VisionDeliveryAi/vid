#!/bin/sh
# Purpose: selftest case — merged tests, and what the spec leaves out on purpose (docs/specs/SPEC-DETAIL-SPEC.md, R7). Under PRD.md's `detail:`
# inventory.sh takes a control that is a case with its own result (`[n] control: … -> …`, in the ROW or in a hostility row that protects it) for the
# control sibling, refuses one with no result, and counts a merged attack row once for each way in; without the line it reads as before. A grader's
# brief and a ticket name the cases left out, situation and result, and no line superseded or dropped as a repetition; without the line neither says a
# word of it. The texts, each asked for by name: the four steps of vid-criteria's "Merging the tests" with what may never be merged; the second
# reader's brief; the question the three reviews ask instead of "one promise or several"; the strength pass, the grader and the re-grade, which are
# handed what is left out. Env: CHECKS.
# selftest-reads: the files skills/vid-criteria/SKILL.md, skills/vid-test-inventory/SKILL.md, skills/vid-test-inventory/passes/merge-review.md, skills/vid-test-inventory/passes/counterexample-lens.md, skills/vid-plan/passes/row-review.md, skills/vid-create-prd/passes/whole-set-review.md, skills/vid-verify/passes/grader.md, skills/vid-create-prd/passes/harm-reader.md, skills/vid-fix/SKILL.md, skills/vid-grade/GRADING.md, skills/vid-accept-step/passes/review.md — the texts it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); T=$T0; trap 'rm -rf "$T0"' EXIT; HOME=$T0/home; export HOME; mkdir -p "$HOME"
fail() { echo "detail-merge: $*" >&2; grep -E '^(GAP|NOTE)|refused' "$T/out" >&2 2> /dev/null | head -n 5; exit 1; }
# the inventory
mkdir "$T0/i"; cd "$T0/i"; git init -q .; printf '```vid-placement\napp/\ntests/\n```\n' > CLAUDE.md; mkdir -p tests; printf 'ROW REQ HOS\n' > tests/test_a.py
prd() { printf '# PRD\ngrammar: 0.26.11.1.2\n%s## Items\n\n```vid-prd\nREQ-012 | functional | T0 | mail | fail-if: (1) sent with consent off; (2) sent twice\n```\n' "$1" > PRD.md; }
iv() { printf '# Inventory\n\n```vid-inventory\nROW-007 | behavior | send | user | n/a | consent off: no mail. Fails if one goes | REQ-012 | tests/test_a.py | proved-red: abc1234%s\nhostility | HOS-001 | send with consent off | protects: ROW-007 REQ-012 | disable: the check | owed: spec-only — first stage%s\n```\n' "$1" "$2" > INVENTORY.md
  RC=0; sh "$CHECKS/inventory.sh" > "$T/out" 2>&1 || RC=$?; }
CTL=' | cases: [1] by the form; [2] control: consent on -> one mail'; NOC='NOTE  ROW-007 — no control sibling'; ARM='NOTE  REQ-012 — 2 arms, 1 probe'
prd 'detail: normal
'; iv '' ''; B=$RC; grep -qF "$NOC" "$T/out" && grep -qF "$ARM" "$T/out" || fail 'the fixture draws no NOTE'
iv "$CTL" ''; ! grep -qF "$NOC" "$T/out" && [ "$RC" = "$B" ] || fail "the row's own control case is no control"
iv '' "$CTL"; ! grep -qF "$NOC" "$T/out" || fail "the hostility row's control case is no control"; grep -qF "$ARM" "$T/out" || fail 'a control counts as a way in'
iv '' ' | cases: [1] by the form; [2] by the import'; ! grep -qF 'REQ-012 — 2 arms' "$T/out" || fail 'the ways in of a merged attack are not counted'
for c in 'control: consent on' 'control: consent on -> ' 'control: consent on; [3] by hand -> none'; do iv " | cases: [1] by the form; [2] $c" ''; [ "$RC" != 0 ] && grep -qF 'GAP  ROW-007 — its case [2] is a control with no result of its own' "$T/out" || fail "a control without its result passes: $c"; done
iv '' '
rule | RULE-001 | consent | mail | REQ-012 | tests/test_a.py | cases: [1] consent off; [2] control: consent on'; grep -qF 'GAP  RULE-001 — its case [2] is a control' "$T/out" || fail "a rule's control without its result passes"
prd ''; iv "$CTL" ' | cases: [1] by the form; [2] by the import'; grep -qF "$NOC" "$T/out" && grep -qF "$ARM" "$T/out" || fail 'without detail: merged rows are read otherwise'
iv ' | cases: [1] by the form; [2] control: consent on' ''; ! grep -q 'control with no result' "$T/out" || fail 'without detail: a control case is judged'
# what is left out: a grader's brief
nts() { printf 'N-1 | %s | the link is opened twice in one second -> one count | score: small/small | end: none: left out, rare\nN-2 | %s | the old rule of the link -> refused | score: small/small | end: none: superseded by A-001\nN-3 | %s | opened from a mail -> it opens | score: small/small | end: %s, none: repeats [1]\n' "$1" "$1" "$1" "$2" > NOTES.md; }
mode() { awk '/^## / && !d { print "detail: normal\n"; d = 1 } { print }' PRD.md > p && mv p PRD.md; }
mkdir "$T0/b"; T=$T0/b; . "$CHECKS/selftest/fixtures/brief-write.sh"; bw_plugin; bw_repo "$T/repo"; cp "$CHECKS/inventory.sh" "$CHECKS/eol.sh" checks/ 2> /dev/null || cp "$CHECKS/inventory.sh" checks/
q=$(awk -F' [|] ' '/^ROW-101 /{ print $7; exit }' INVENTORY.md); nts "$q" ROW-101
gr() { g add -A; g commit -qm "$1"; s=$(git rev-parse --short=12 HEAD).close.xml; mkdir -p .vid/ledger-results; echo '<report/>' > ".vid/ledger-results/$s"; echo 'case tests/invariants/links.sh::test_create[ROW-101] passed 0.1' > ".vid/ledger-results/$s.cases"
  bw_write --role grader --slice 7 --rows ROW-101 --receipt "$s" || { cp "$T/wout" "$T/out"; fail "no grader's brief"; }; B=$(bw_out); }
gr notes; ! grep -q 'Left out on purpose\|opened twice' "$B" || fail 'without detail: a brief names what is left out'
mode; gr detail; grep -qx '### Left out on purpose' "$B" && grep -qxF "N-1 | $q | the link is opened twice in one second -> one count" "$B" || fail 'the brief does not name the case left out'
sed -i.b 's/none: superseded by A-001/none: left out, rare/' NOTES.md; bw_write --role grader --slice 7 --rows ROW-101 --receipt "$s" || fail "no grader's brief of a changed NOTES.md"; ! grep -q 'the old rule of the link' "$(bw_out)" || fail 'the brief reads a NOTES.md nobody committed'; mv NOTES.md.b NOTES.md
! grep -q 'the old rule of the link\|opened from a mail' "$B" || fail 'a superseded line or a repetition is handed to the grader'
# and a ticket
mkdir "$T0/t"; T=$T0/t; . "$CHECKS/selftest/fixtures/tw-toy.sh"; tw_toy "$T/toy" > "$T/out" 2>&1 || fail 'no toy'
q=$(awk -F' [|] ' '/^ROW-007 /{ print $7; exit }' INVENTORY.md | cut -d' ' -f1); nts "$q" ROW-007; mode; g add -A; g commit -qm detail
tw_ratify 'Yes, publish it' > "$T/out" 2>&1 && tw_skel > "$T/out" 2>&1 || fail 'no skeleton round'; s=$(awk -F' [|] ' '/^> step |^step /{ if ($0 ~ /ROW-007/) { print $1; exit } }' PLAN.md 2> /dev/null | awk '{ print $NF }'); [ -n "$s" ] || s=S03
tw_start "$s" > "$T/out" 2>&1 && tw_post step "$s" > "$T/out" 2>&1 || fail "$s's ticket failed"
grep -qxF -- "- $q, the link is opened twice in one second to one count: left out of the spec on purpose; no test of it is asked." "$TW_F" || fail "the ticket does not name the case left out: $(grep -n 'left out' "$TW_F")"
! grep -q 'the old rule of the link\|opened from a mail' "$TW_F" || fail 'a superseded line or a repetition reaches the team'
# the texts
R=$(cd "$CHECKS/.." && pwd); [ -d "$R/skills/vid-criteria" ] || { echo 'needs skills/'; exit 77; }
cd "$T0"; cat > want <<'W'
vid-criteria	1. **Invent, in both modes the same.** "How could this still be broken?" is asked of every item, whatever its text says
vid-criteria	two conditions into one set-up, since a product that misses one of them passes when the other holds it back: each is tried alone; actors or protections where one that fails hides the other; more than about six failures; journeys; a ratified row.
vid-criteria	A variant that a ratified row needs but cannot take becomes a new row.
vid-criteria	each serious one and each of the owner's, however rare
vid-criteria	a variant that a planted fault names, and a control as long as its row
vid-criteria	4. **The second reader compares** the merged rows with what the mode asks for
vid-criteria	**Nothing left out comes back unscored.**
vid-test-inventory/passes/merge-review	A condition that is gone or wider is a loss
vid-test-inventory/passes/merge-review	A case that sets two conditions at once, while no case tries each alone, is a loss
vid-test-inventory/passes/merge-review	is no loss: judge neither its score nor the mode
vid-test-inventory/passes/merge-review	None is merged, shortened or rewritten.
vid-test-inventory	what `sh "${CLAUDE_PLUGIN_ROOT}/checks/inventory.sh" notes --left-out <the items of its rows>` prints
vid-test-inventory	failures, their `cases:` with each result, and their `disable:`: two rows that differ in one of these are not the same
vid-test-inventory/passes/counterexample-lens	the caller scores its harm first, and it becomes a test only where the project's mode asks for one
vid-criteria	and parts built apart that do the same, such as two engines or two providers
vid-criteria	never the same ways in again.
vid-test-inventory/passes/merge-review	whose requirement has no words for it yet is none
vid-grade/GRADING	a wrong behaviour that is only such a case, with that same exception, is no BREACHED
vid-accept-step/passes/review	never alone lowers a requirement below `pass`
vid-test-inventory/SKILL	every variant that the kept row does not try goes to a new row
vid-verify/passes/grader	a breach never rests only on a case your brief lists as left out
vid-verify/passes/grader	A decision that was replaced and a variant dropped as a repetition excuse nothing.
vid-fix	what `sh checks/inventory.sh notes --left-out <their items>` prints
W
printf '%s\t%s\n' vid-criteria 'in the way it would most likely be wrong: never by the worst answer it could give' vid-criteria 'Ways in with the same result and the same harm are one line, which names them all and ends at each.' vid-create-prd/passes/harm-reader 'must not receive: any score, in any words; NOTES.md; the project'"'"'s mode;' >> want
for p in vid-test-inventory/passes/counterexample-lens vid-plan/passes/row-review vid-create-prd/passes/whole-set-review; do for w in 'is a row that sets two conditions at once while none tries each alone;' 'or that merges a ratified row. That two failures can be repaired apart is no finding there.'; do printf '%s\t%s\n' "$p" "$w"; done; done >> want
n=0; while IFS='	' read -r f w; do n=$((n + 1)); f=$R/skills/$f; [ -d "$f" ] && f=$f/SKILL.md || f=$f.md; tr '\n' ' ' < "$f" | tr -s ' ' > flat; grep -qF -- "$w" flat || fail "$f lacks: $w"; done < want; [ "$n" = 32 ] || fail 'the list of texts was cut'
echo 'detail-merge: ok'
