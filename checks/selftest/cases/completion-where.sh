#!/bin/sh
# Purpose: selftest case — what is proved, and where (the testing strategy, part P), the completion report's part 4, checks/end.sh, in GitHub
# auto and in GitHub manual, on the writer's toy. With no run on record, as in a project of today, every requirement reads `nothing recorded`
# at all four places, and nothing is said to pass. A row proved on the test site alone reads so there, and nowhere else; a deploy-owed row is
# owed until it is paid; the test environment's newest result counts, a ticket's decision, a step's close or a full run; a journey with one red
# transition, or one not run, does not pass, nor does a row accepted by ruling alone, or a result older than the criterion's newest landing; the rehearsal and production each with their run and commit; a sign-off not given is owed, and one given is not.
# A finding that escaped, `escaped: <step>` at the end of a landed correction's why, is counted by its step; a draft not landed is not. The deploy-owed list and the later items stay. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T0:?}"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
. "$CHECKS/selftest/fixtures/tw-toy.sh"; T=$T0; MODE=''; D=.vid/decide; C=$D/completion.md
fail() { echo "completion-where${MODE:+ ($MODE)}: $*" >&2; cat "$T/p4" "$T/out" >&2 2>/dev/null || :; exit 1; }
en() { sh "$CHECKS/end.sh" complete > "$T/out" 2>&1 || :; [ -f "$C" ] || fail 'no report'; sed -n '/^## 4\. What is proved, and where$/,/^## 5/p' "$C" > "$T/p4"; [ -s "$T/p4" ] || fail 'the report has no part What is proved, and where'; }
l() { grep -F -- "- $1 (" "$T/p4" > "$T/l" || fail "no line for $1"; grep -qF -- "): $2" "$T/l" || fail "$1 does not read: $2"; }
run() { mkdir -p "$D/$1"; printf 'issue\t%s\ncommit\t%s\nasked\t2026-11-%sZ\n' "$2" "$3" "$4" > "$D/$1/ask"; shift 4; printf '%s\n' "$@" | tr ' ' '\t' > "$D/$W/result"; }
N='nothing recorded'; a=aaaaaaaaaaaa; b=bbbbbbbbbbbb; c=cccccccccccc
for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"; : > "$T/p4"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p $D/queue $D/drafts
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
# no run on record
en; l REQ-002 "test environment: $N · test site: $N · rehearsal: $N · production: $N · owed: ROW-010 on the test site"; l INV-001 "test environment: $N"; ! grep -q ' passed ' "$T/p4" || fail 'a test passes with no record'
grep -qx "Found after production: $N." "$T/p4" || fail 'no line for what escaped'; grep -q 'rows at deploy$' "$T/p4" && grep -q '^- REQ-020 (PRD.md, phase: later)$' "$T/p4" || fail 'the deploy-owed rows or the later items are gone'; ! grep -q '^- REQ-020 (The' "$T/p4" || fail 'a later item reads as one to prove'
# the test site alone
W=stage/1/1/cs; run $W 95 ${b}0000 12T10:00:00 'ROW-010 green'; en; l REQ-002 "test environment: $N · test site: 1 of 1 passed (#95 at $b) · rehearsal: $N · production: $N · owed: ROW-010 on the test site"
tw_hand 'row ROW-010 paid'; en; l REQ-002 "test environment: $N · test site: 1 of 1 passed (#95 at $b) · rehearsal: $N · production: $N"; ! grep -q 'owed' "$T/l" || fail 'a paid row is owed'
# the test environment: a decision, then a close, then a full run, each newer; a journey with a red transition
[ "$MODE" = auto ] && { p=40; pw='pull request #40'; } || { p=step-7; pw='ticket #7'; }
printf 'ROW-017\taccepted\taccepted\t%s\t%s\t2026-11-10T09:00:00Z\nROW-002\taccepted\taccepted\t%s\t%s\t2026-11-10T09:00:00Z\nROW-009\towed\towed\t%s\t%s\t2026-11-10T09:00:00Z\n' $p $a $p $a $p $a > $D/state
en; l REQ-003 "test environment: 1 of 1 passed ($pw at $a) · test site: $N"; l REQ-005 "test environment: $N · test site: $N · rehearsal: $N · production: $N · owed: ROW-009 in the rehearsal"
W=close/S02/1; run $W 80 ${a}1 11T09:00:00 'ROW-002 red'; en; l REQ-006 "test environment: 0 of 2 passed (#80 at $a)"
W=stage/1/1; run $W 90 ${b}1 11T10:00:00 'ROW-002 green' 'HOS-003 green' 'ROW-005-T1 green' 'ROW-005-T2 red' 'ROW-013 green' 'HOS-001 green'; en; l REQ-006 "test environment: 2 of 2 passed (#90 at $b) · test site: $N"; l INV-001 "test environment: 2 of 3 passed (#90 at $b)"; l REQ-003 "test environment: 1 of 1 passed ($pw at $a)"
# a journey with a transition not run; a row accepted by ruling, which passed nowhere; a result from before the criterion's newest landing, until it runs again
cp $D/state "$T/st"; printf 'ROW-005-T1\taccepted\taccepted\t%s\t%s\t2026-11-12T09:00:00Z\nROW-005-T2\taccepted\taccepted\t%s\t%s\t2026-11-12T09:00:00Z\nROW-018\taccepted by ruling\taccepted by ruling\t%s\t%s\t2026-11-12T09:00:00Z\n' $p $a $p $a $p $a >> $D/state; en
l INV-001 "test environment: 2 of 3 passed ($pw at $a, #90 at $b)"; l REQ-011 "test environment: $N"; printf 'ROW-005-T3\taccepted\taccepted\t%s\t%s\t2026-11-12T09:00:00Z\n' $p $a >> $D/state; en; l INV-001 "test environment: 3 of 3 passed ($pw at $a, #90 at $b)"; cp "$T/st" $D/state
printf 'ROW-002 %s 2026-11-11T12:00:00Z\n' $c > $D/landed; en; l REQ-006 "test environment: 1 of 2 passed (#90 at $b)"; printf 'ROW-002 %s 2026-11-11T08:00:00Z\n' $c > $D/landed; en; l REQ-006 "test environment: 2 of 2 passed (#90 at $b)"; rm $D/landed
# the rehearsal and production
W=stage/2/1/cr; run $W 96 ${c}1 13T10:00:00 'ROW-009 green'; W=stage/2/1/cp; run $W 97 ${c}1 14T10:00:00 'ROW-011 red'; tw_hand 'row ROW-009 paid'
en; l REQ-005 "test environment: $N · test site: $N · rehearsal: 1 of 1 passed (#96 at $c) · production: $N"; ! grep -q 'owed' "$T/l" || fail 'a paid row is owed'; l REQ-010 "test environment: $N · test site: $N · rehearsal: $N · production: 0 of 1 passed (#97 at $c) · owed: ROW-011 in production"
# a sign-off, not given and given
for g in '' ' · signed 2026-12-01'; do grep -v '^ROW-030 |' INVENTORY.md | awk -v l="ROW-030 | behavior | REQ-011 | (process) | n/a | The records owner signs the release form. Fails if the form is not signed. | REQ-011 | owed: sign-off — the records owner · the signed release form · /vid deploy gate 3$g" '{ print } /^ROW-020 \|/ { print l }' > "$T/iv"; cat "$T/iv" > INVENTORY.md
  git -c user.name=a -c user.email=a@b commit -q --no-verify -m 'the sign-off' -- INVENTORY.md; [ "$MODE" = auto ] || git rev-parse HEAD > .vid/tw/applied; en
  if [ -z "$g" ]; then l REQ-011 "test environment: $N · test site: $N · rehearsal: $N · production: $N · owed: ROW-030's sign-off by the records owner, at /vid deploy gate 3"; else l REQ-011 "test environment: $N"; ! grep -q 'sign-off' "$T/l" || fail 'a sign-off given is owed'; fi; done
# what escaped: three landed corrections, one with no such step, and one not landed
dr() { mkdir -p $D/drafts/$1; printf '/vid fix: seen: late ; right: at once ; stays: the rest%s\n' "$2" > $D/drafts/$1/why; [ -z "$3" ] || echo abc > $D/drafts/$1/landed; }
dr 1 ' ; escaped: criteria [the owner, 1 December]' 1; dr 2 ' ; escaped: the plan' 1; dr 3 ' ; escaped: criteria' 1; dr 4 '' 1; dr 5 ' ; escaped: criteria' ''
en; grep -qx 'Found after production: 3, by the step that should have caught it: criteria 2, the plan 1\.' "$T/p4" || fail "what escaped is not counted: $(grep '^Found' "$T/p4")"
done
echo 'completion-where: ok'
