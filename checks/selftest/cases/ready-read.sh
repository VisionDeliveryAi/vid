#!/bin/sh
# Purpose: selftest case — the readiness read's wider reading: `plan.sh ready <step> read` takes two forms more on the ticket writer's toy
# (fixtures/tw-toy.sh, step S03). `case <row> [<n>] | <what it names> | <where it was looked for>` is a finding, open until settled; a
# case the row does not have, one with no number, a missing part, and a row of another step are each refused by line and word, recording
# nothing. `applies <row> | <id of the text> | <words>` is recorded and leaves the step ready; an id nothing holds, the row itself, no
# words, and a row of another step are refused; a contract's version of ARCHITECTURE.md is a text too; given again it is not added twice,
# and newer words take the older's place. `plan.sh ready <step> settled` gives a second reading each settled point, one line each, an
# owner's answer in their words, and each applies line. A text behind a settled point changed, the step is `unread text <id>` until it is
# read again, the replaced mark the step's own decision puts there apart; a record from before this release, with no hash of those texts,
# asks for nothing. The reader's brief and the skill hold the new forms, and what the reader may and must not receive. Env: CHECKS.
# selftest-reads: the files skills/vid-tickets/SKILL.md, skills/vid-tickets/passes/readiness.md — the reader's brief and the caller's steps
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "ready-read: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/v"; RF=.vid/plan/ready
rdy() { RC=0; sh "$CHECKS/plan.sh" ready "$@" > "$T/out" 2>&1 || RC=$?; }
has() { grep -qxF -- "$1" "$T/out" || fail "plan.sh ready did not print '$1'"; }
hasnt() { ! grep -qF -- "$1" "$T/out" || fail "plan.sh ready printed '$1'"; }
add() { sh "$CHECKS/decisions.sh" add "$@" > "$T/add" 2>&1 || { cat "$T/add" >&2; fail "decisions.sh add $* failed"; }; sed -n 's/^decision //p' "$T/add"; }
commit() { g add -A && g commit -qm "$1" || fail "the commit '$1' failed"; }
pt_set ROW-019 "$(grep '^ROW-019 |' INVENTORY.md) | cases: [1] a digest of one job; [2] a digest of no job"
printf '\n```vid-contract\ninterface: postbox v2\noperation send — one mail\n  to, body\nexample EX-1 | one mail\n  a mail, then ok\n```\n' >> ARCHITECTURE.md
printf -- '- **D-005** the feed keeps raw pages for a week | why: replays | enforced: convention | applies-to: ROW-001\n' >> DECISIONS.md
commit 'a row with cases, a contract, a ruling on another row'

# 1. each malformed line refused by line and word, nothing recorded
no() { printf '%s\nmodules | web mail\n' "$1" > "$T/bad"; rdy S03 read "$T/bad"; [ "$RC" = 1 ] || fail "not refused (exit $RC): $1"
  grep -qF -- "line 1: $2" "$T/out" || fail "the refusal of '$1' does not say '$2'"; [ ! -s "$RF" ] || fail "a refused read recorded something: $1"; }
no 'case ROW-019 [3] | the list of jobs | PRD.md' 'no case [3] of ROW-019'
no 'case ROW-007 [1] | the list of jobs | PRD.md' 'no case [1] of ROW-007'
no 'case ROW-019 | the list of jobs | PRD.md' 'a case line is `case <row> [<n>]'
no 'case ROW-019 [1] | the list of jobs' 'a case line is `case <row> [<n>]'
no 'case ROW-019 [1] |  | PRD.md' 'a case line is `case <row> [<n>]'
no 'case ROW-017 [1] | the list of jobs | PRD.md' 'names no row of step S03'
no 'applies ROW-019 | D-099 | the footer is set elsewhere' 'no row of the inventory, requirement, answer, decision or contract — D-099'
no 'applies ROW-019 | postbox v9 | one mail' 'no row of the inventory, requirement, answer, decision or contract — postbox v9'
no 'applies ROW-019 | ROW-019 | the footer is set elsewhere' 'another text than the row itself'
no 'applies ROW-019 | D-005 |' 'an applies line is `applies <row>'
no 'applies ROW-019 | D-005' 'an applies line is `applies <row>'
no 'applies ROW-017 | D-005 | pages are kept' 'names no row of step S03'
no 'guess ROW-019 | something' 'an unknown kind (number, contradiction, world, case, applies, modules) — guess'

# 2. applies leaves the step ready; a case is a gap to settle
printf 'applies ROW-019 | D-005 | raw pages are kept a week | the footer never shows them\napplies ROW-019 | postbox v2 | one mail at a time\nmodules | web mail\n' > "$T/r0"
rdy S03 read "$T/r0"; [ "$RC" = 0 ] || fail "the read with applies lines exited $RC"
rdy S03; hasnt applies; has 'open 1 seam SEAM-001'; [ "$(wc -l < "$T/out" | tr -d ' ')" = 1 ] || fail 'an applies line left something to settle'
rdy S03 settle 1 none 'the provider is tried on the test site'; rdy S03; [ "$RC" = 0 ] || fail 'S03 with applies lines alone is not ready'
grep -qxF 'applies S03 ROW-019 D-005 | raw pages are kept a week | the footer never shows them' "$RF" || fail 'the applies line is not recorded as given'
grep -qxF 'applies S03 ROW-019 postbox v2 | one mail at a time' "$RF" || fail 'the contract applies line is not recorded'
printf 'case ROW-019 [2] | the list of digests with no job | ROW-001, REQ-001, the plan\nnumber ROW-007 | product | how long the page keeps the address\ncontradiction D-004 A-005 RULE-001 | technical | plain words against a link\nmodules | web mail\n' > "$T/r1"
cat "$T/r0" >> "$T/r1"; sed '$d' "$T/r1" > "$T/r1a"
rdy S03 read "$T/r1a"; [ "$RC" = 0 ] || fail "the second read exited $RC"
[ "$(grep -c '^applies S03 ' "$RF")" = 2 ] || fail 'an applies line the step has was added again'
grep -qxF 'finding S03 2 case ROW-019 [2] | the list of digests with no job | ROW-001, REQ-001, the plan' "$RF" || fail 'the case finding is not recorded'
rdy S03; has 'open 2 case ROW-019 [2]'

# 3. what a second reading is given: nothing open, the settled points, the owner's answer in their words, the applies lines
D6=$(add S03 "a digest of no job is not sent" 'nothing to read' ROW-019)
rdy S03 settle 2 decision "$D6" 'none is sent, so none is listed'; [ "$RC" = 0 ] || fail "settling the case exited $RC"
mkdir -p .vid/decide/queue; printf '1\t2026-12-01T00:00:00Z\tROW-007\tHow long does the unsubscribe page keep the address?\n' > .vid/decide/queue/own
rdy S03 settle 3 question own:1 'asked of the owner'; [ "$RC" = 0 ] || fail "settle 3 question exited $RC"
rdy S03 settled; [ "$RC" = 0 ] || fail "ready S03 settled exited $RC"; hasnt '| how long the page'; hasnt 'plain words against'
printf '2026-12-01T01:00:00Z\town:1\t-\tone day, no longer\towner\tanswered\n' >> .vid/decide/queue/answers
rdy S03 settle 3 none 'the answer is enough'; [ "$RC" = 0 ] || fail "settle 3 none exited $RC"
rdy S03 settled
has "settled 2 case ROW-019 [2] | the list of digests with no job | ROW-001, REQ-001, the plan | decision $D6: none is sent, so none is listed"
has 'settled 3 number ROW-007 | product | how long the page keeps the address | none: the answer is enough; the owner answered: "one day, no longer"'
has 'applies ROW-019 | D-005 | raw pages are kept a week | the footer never shows them'
hasnt 'plain words against'
printf 'applies ROW-019 | postbox v2 | two mails at a time\nmodules | web mail\n' > "$T/r2"; rdy S03 read "$T/r2"; rdy S03 settled
has 'applies ROW-019 | postbox v2 | two mails at a time'; hasnt 'one mail at a time'

# 4. a text behind a settled point changed: the reading is asked for, as for a row; the step's own mark asks for none
D7=$(add S03 --replaces D-004 'footers name the support address as a link' 'one form for every footer' RULE-001)
rdy S03 settle 4 decision "$D7" 'the answer wins'; [ "$RC" = 0 ] || fail "settle 4 exited $RC"; rdy S03; [ "$RC" = 0 ] || fail 'S03 is not ready once all is settled'
sed 's/for a week | why: replays/for a month | why: replays/' DECISIONS.md > d && mv d DECISIONS.md; commit 'D-005 changed'
rdy S03; has 'unread text D-005'; [ "$RC" = 3 ] || fail "a changed text left S03 ready (exit $RC)"; hasnt 'unread ROW'
rdy S03 read "$T/r2"; rdy S03; hasnt 'unread text'
awk '{ if ($0 ~ /^A-005 \|/ && !d) { $0 = $0 " and nothing else"; d = 1 } print }' PRD.md > p && mv p PRD.md; commit 'A-005 changed'
rdy S03; has 'unread text A-005'; rdy S03 read "$T/r2"; rdy S03; hasnt 'unread text'
sed 's/^interface: postbox v2/interface: postbox v3/' ARCHITECTURE.md > a && mv a ARCHITECTURE.md; commit 'the contract moved on'
rdy S03; has 'unread text postbox v2'; rdy S03 read "$T/r2"; [ "$RC" = 1 ] || fail 'an applies line of a contract that is gone was taken'

# GitHub manual: the version the team has is the applied commit; a decision settled on and not applied yet is there, so nothing is asked, nor once it is applied
printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup; mkdir -p .vid/tw; cp "$RF" "$T/rfk"; g rev-parse HEAD > .vid/tw/applied
printf 'number ROW-019 | technical | how many mails a digest has\nmodules | web mail\n' > "$T/r3"; rdy S03 read "$T/r3"; [ "$RC" = 0 ] || fail "the read in GitHub manual exited $RC"
K=$(awk '$1 == "finding" { k = $3 } END { print k }' "$RF"); D8=$(add S03 'a digest is one mail' 'one a day' ROW-019); g add -A; g commit -qm 'one mail' || :
rdy S03 settle "$K" decision "$D8" 'one'; [ "$RC" = 0 ] || fail "settling on a decision not applied exited $RC"; ! grep -q "$D8=gone" "$RF" || fail 'a decision not applied yet is recorded as gone'
rdy S03; hasnt 'unread text'; g rev-parse HEAD > .vid/tw/applied; rdy S03; hasnt 'unread text'
sed 's/a digest is one mail/a digest is two mails/' DECISIONS.md > d && mv d DECISIONS.md; commit 'changed'; rdy S03; hasnt 'unread text'; g rev-parse HEAD > .vid/tw/applied; rdy S03; has "unread text $D8"
rm .vid/tw/applied; cp "$T/rfk" "$RF"; grep -v 'key=github-mode value="manual"' .vid/plan/setup > "$T/st"; cat "$T/st" > .vid/plan/setup

# 5. a record from before: no texts line, nothing asked
grep -v '^texts ' "$RF" > "$T/rf" && cp "$T/rf" "$RF"; rdy S03; hasnt 'unread text'

# 6. the texts the reader and the caller go by
[ -d "$CHECKS/../skills" ] || { echo 'ready-read: ok (no skills here)'; exit 0; }
B=$CHECKS/../skills/vid-tickets/passes/readiness.md; K=$CHECKS/../skills/vid-tickets/SKILL.md
for w in 'case <row> [<n>] | <the value, list or record it names> | <where it was looked for>' 'applies <row> | <id of the text> | ' 'PRD.md, ARCHITECTURE.md, DECISIONS.md, INVENTORY.md' 'any earlier read but the settled points, at a second reading'; do
  tr '\n' ' ' < "$B" | tr -s ' ' | grep -qF -- "$w" || fail "the reader's brief does not hold: $w"; done
for w in 'sh checks/plan.sh ready <step> settled' '`case'; do grep -qF -- "$w" "$K" || fail "the vid-tickets skill does not hold: $w"; done
echo 'ready-read: ok'
