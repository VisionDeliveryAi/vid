#!/bin/sh
# Purpose: selftest case — a published test the spec moves to a later phase leaves its ticket in GitHub manual (SP-F72). On the form
# fixture's toy (fixtures/form.sh), S04 posted as #N, ROW-018 (REQ-011 alone) among its tests; then the spec lands REQ-011 `phase: later`.
# The candidate takes ROW-018 out of S04 and puts it in no step. With no `without`, rule 2 refuses it, as any published test. With
# `without #N ROW-018` the analysis writes the proposal; the apply, on the owner's words, passes its dry run and its plan change, amends
# #N without ROW-018 and leaves ROW-018 off the to-place list, since a later-phase test waits for no step; read again, nothing is pending
# and no drop of it is the team's change. What the plan's own checks refuse, the analysis refuses too, before the owner is asked:
# a candidate that takes a row off the plan's protected: line is refused with the plan change's own reason, nothing written, nothing
# recorded (with no stage of a call on it is not tried, and that is said); and a row that is not later-phase, left in no step with no word on the to-place list, is still refused by the plan change.
# GitHub auto's own plan change (plan.sh change, no analysis before it) takes the later-phase row, and no other, as it did. Env: CHECKS.
# selftest-limit: 1800 s
# selftest-reads: its fixture alone — the form toy with the amend fixture and the fake gh; checks/*.sh is copied, not read
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/form.sh"; . "$CHECKS/selftest/fixtures/amend.sh"
fail() { echo "replan-later-published-row: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TB=$(printf '\t'); fm_toy "$T/toy" || fail 'the toy could not be made'
# the plan's protected: line, recorded and ratified before anything is posted
pt_rs 's/^shared: web$/shared: web\
protected: ROW-001 ROW-002/'
sh "$CHECKS/plan.sh" change other 'two protected rows' --trigger initial --expect 'the same steps' > "$T/out" 2>&1 && tw_ratify 'Yes, publish it' || fail 'the protected: line could not be recorded'
fm_post S04 || { cp "$T/post" "$T/out"; fail 'S04 was not posted in manual'; }; N=$FM_N
grep "^published $N .* rows=[^ ]*ROW-018" .vid/tw/log > /dev/null || fail "#$N does not hold ROW-018"
CLAUDE_CODE_SESSION_ID=later-published-row-case; export CLAUDE_CODE_SESSION_ID; HOME=$T/home; export HOME; mkdir -p "$HOME"
blk() { awk '/^## The plan/ { s = 1; next } s && /^```vid-plan[ \t]*$/ { b = 1; next } b && /^```[ \t]*$/ { exit } b' .vid/RUN-STATE.md; }
hash_of() { grep '^plan-change ' .vid/metrics-events | tail -n 1; }
out18='s/^\(step S04 .*\) ROW-018 /\1 /; s/^\(needs .*\) ROW-018 /\1 /'
# try <dir> <row>: in a copy of the project (with AUTO, in GitHub auto, <row>'s test written, so the row is not owed, which auto takes too), the plan changed by hand with <row> in no step; RC its exit, $T/out what it said
try() { rm -rf "$1"; cp -R "$T/toy" "$1"; ( cd "$1"; [ -z "${AUTO:-}" ] || { mkdir checks; cp "$CHECKS"/*.sh checks/; printf 'setup-answered key=github-mode value="auto" words="auto" at=2026-11-20T09:00:00Z\n' >> .vid/plan/setup; grep -v '^github-mode:' .vid/tw/settings > s.x || :; cat s.x > .vid/tw/settings; rm s.x
      sed "/^$2 |/s/ owed: [^|]*|/ tests\/invariants\/test_toy.py |/" INVENTORY.md > i.x; cat i.x > INVENTORY.md; rm i.x; g commit -qam "$2 has its test"; }
    pt_rs "s/^\(step S04 .*\) $2 /\1 /; s/^\(needs .*\) $2 /\1 /"; [ -z "${TGT:-}" ] || git rev-parse HEAD > .vid/tw/applied
    sh "$CHECKS/plan.sh" change rows "$2 leaves S04" --trigger scope-change --evidence "commit:$(git rev-parse --short HEAD)" --expect "S04 without $2" ) > "$T/out" 2>&1; }
# before the spec says later: refused in both modes
TGT=1; AUTO=''; ! try "$T/m0" ROW-018 && grep -q 'rows of started steps in no step: ROW-018' "$T/out" || fail 'GitHub manual took a published row out to no step with no word on it'
AUTO=1; ! try "$T/a0" ROW-018 && grep -q 'in no step' "$T/out" || fail 'GitHub auto took a row of a started step out to no step that is not later'
# the spec: REQ-011 later
sed '/^REQ-011 |/s/ phase: pilot / phase: later /' PRD.md > "$T/prd" && cat "$T/prd" > PRD.md; ! git diff --quiet -- PRD.md || fail 'REQ-011 could not be made later'; g commit -qam 'REQ-011 waits for a later phase'
H=$(git rev-parse --short HEAD); AUTO=1; try "$T/a1" ROW-018 || fail 'GitHub auto refused a later-phase row left in no step'
! try "$T/a2" ROW-002 || fail 'GitHub auto took ROW-002, which is not later, out to no step'
AUTO=''; ! try "$T/m2" ROW-002 && grep -q 'ROW-002' "$T/out" || fail 'GitHub manual took ROW-002, which is not later, out to no step with no word on it'
sh "$CHECKS/github.sh" lock-take > "$T/out" 2>&1 || fail 'the lock could not be taken'
sh "$CHECKS/next.sh" read > "$T/out" 2>&1 || fail 'next.sh read failed'
cand() { _d=$1; mkdir -p "$_d"; blk | sed -e "$2" > "$_d/block"; printf 'S04\tscope-change\tcommit:%s\tROW-018 waits for a later phase\n' "$H" > "$_d/changes"; [ -z "${3:-}" ] || printf '%s\tscope-change\tcommit:%s\tthe line shrinks\n' "$3" "$H" >> "$_d/changes"; printf 'none\n' > "$_d/review"; pt_placed "$_d/placement"; }
an() { _c=$1; shift; RC=0; sh "$CHECKS/replan.sh" analyse --candidate "$_c" "$@" > "$T/out" 2>&1 || RC=$?; }
cand "$T/later" "$out18"; hash_of > "$T/h0"; cp .vid/RUN-STATE.md "$T/rs0"
an "$T/later"; [ "$RC" = 1 ] && grep -q '^rule-2 ROW-018 ' "$T/out" || fail "a later-phase row out of #$N with no without exited $RC, or named no rule-2 line"
# the plan change's own refusal, met by the analysis
cand "$T/shrunk" "$out18; s/^protected: ROW-001 ROW-002\$/protected: ROW-001/" protected:
an "$T/shrunk" without "#$N" ROW-018; [ "$RC" = 1 ] && grep -q 'protected: line only grows; this change removes ROW-002' "$T/out" || fail "the analysis exited $RC on a candidate the plan change refuses, or did not give its reason"
[ ! -e .vid/next/proposal ] && ! ls -d .vid/next/.proposal.* > /dev/null 2>&1 || fail 'a candidate the plan change refuses left a proposal'
# with no stage of a call on, the plan change is not tried, which is said, and no stage is opened for it
cp -R "$T/toy" "$T/off"; ( cd "$T/off"; sh "$CHECKS/event.sh" "stage name=$(sed -n 's/^stage name=\([a-z]*\) state=start .*/\1/p' .vid/metrics-events | tail -n 1) state=end session=later-published-row-case" > /dev/null 2>&1; ! sh "$CHECKS/plan.sh" gate > /dev/null 2>&1 || fail 'the fixture: the gate is on'; grep -c '^stage ' .vid/metrics-events > "$T/s0"
  an "$T/shrunk" without "#$N" ROW-018; [ "$RC" = 0 ] && grep -q "^ViD replan: the plan change was not tried, the call's stage is not on: " "$T/out" && [ "$(grep -c '^stage ' .vid/metrics-events)" = "$(cat "$T/s0")" ] || fail "with no stage on, the analysis exited $RC, did not say what it left untried, or opened a stage" )
# the analysis, the dry run and the apply agree
S0=$(date +%s); an "$T/later" without "#$N" ROW-018; [ "$RC" = 0 ] || fail "the analysis without #$N ROW-018 exited $RC"; [ -z "${RL_TIME:-}" ] || echo "analysis: $(( $(date +%s) - S0 ))s"
hash_of | cmp -s - "$T/h0" && cmp -s .vid/RUN-STATE.md "$T/rs0" && [ "$(git rev-parse --short HEAD)" = "$H" ] || fail 'the analysis recorded something'
P=.vid/next/proposal; grep -qx "$N${TB}dropped${TB}ROW-018" "$P/amend" || { cp "$P/amend" "$T/out"; fail "the proposal does not drop ROW-018 from #$N"; }
RC=0; sh "$CHECKS/replan.sh" apply --words 'Yes, leave it for later' > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the apply exited $RC after the analysis passed"
grep "^amended $N " .vid/tw/log | tail -n 1 > "$T/am"; [ -s "$T/am" ] && ! grep -q 'rows=[^ ]*ROW-018' "$T/am" || { cp .vid/tw/log "$T/out"; fail "#$N was not amended without ROW-018"; }
! blk | grep -q 'ROW-018' && [ "$(git rev-parse HEAD)" = "$(cat .vid/tw/applied)" ] || fail 'the plan still holds ROW-018, or the applied commit is not the target'
! grep -q '^ROW-018' .vid/tw/to-place 2>/dev/null || fail 'a later-phase row is on the to-place list, which would wait for a step'
am_read || { cat "$T/rd" "$T/ch" > "$T/out"; fail 'next.sh read or changes failed after the apply'; }
! grep -q 'ROW-018' "$T/ch" || { cp "$T/ch" "$T/out"; fail 'ROW-018 is still said as a change of the team'; }
sh "$CHECKS/next.sh" pending > "$T/out" 2>&1 || fail 'next.sh pending failed after the apply'; ! grep -q 'ROW-018' "$T/out" || fail 'ROW-018 is still pending after the apply'
sh "$CHECKS/planner.sh" check > "$T/out" 2>&1 || :; ! grep -q 'ROW-018' "$T/out" || fail 'the plan is flagged for ROW-018'
echo 'replan-later-published-row: ok'
