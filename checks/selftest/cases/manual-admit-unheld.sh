#!/bin/sh
# Purpose: selftest case — in GitHub manual a step is admitted with no hold, inside the call's stage (GM-2 T2; GM-4 F2, I4: no
# stage of its own). On the ticket
# writer's toy (fixtures/tw-toy.sh), with stages.sh and prd.sh at its home so the stage rule reads, open-tickets: 1 and the skeleton S01 started with no ticket, so the limit is reached, and
# the planning sitting ended, as /vid mode leaves it: S05, of stage 2 while stage 0 is current, building on S02, which is not
# closed, past the limit: with no stage open `plan.sh start` refuses it, naming the call's stage, and records no start; inside the
# call's stage (`stage name=replan`, as vid-connect's start opens it) it is admitted, its step-start recorded, no stage opened or
# ended by plan.sh, the gate still on after; a start refused (no such step) records no start. `plan.sh change` in manual, inside
# the call's stage, records the owner's change with the trigger owner-answer, the evidence ticket:<n> of a published ticket and
# the owner's words as its why; a change refused (evidence naming no published ticket) records none, and with no stage open a
# change is refused. S03's start inside an open planning sitting opens and ends no stage, the sitting still open after. Under
# breadth first, S04, building on the unclosed S02 and S03, is admitted past the graded gate, inside the call's stage. In GitHub auto, inside a
# planning sitting, with the plan as recorded, the same S05 is refused by the stage rule (refused by=stage) and no start is
# recorded; plan-admit-tickets proves each other hold in auto alone (rule B, the open-ticket limit, rule A, the graded gate).
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "manual-admit-unheld: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
P() { RC=0; sh "$CHECKS/plan.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
at() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }
ev() { printf '%s at=%s\n' "$1" "$(at)" >> .vid/metrics-events; }
starts() { grep -c "^step-start step=$1 " .vid/metrics-events || true; }
reps() { grep -c '^stage name=replan ' .vid/metrics-events || true; }
# ended <count> <what>: plan.sh opened and ended no stage of its own since <count>, and the call's stage still holds the gate on
ended() { [ "$(reps)" = "$1" ] || fail "$2: plan.sh opened or ended a stage of its own"
  sh "$CHECKS/plan.sh" gate > /dev/null 2>&1 || fail "$2: the gate reads off after the move: the call's stage was ended"; }
tw_toy "$T/toy"; mkdir -p checks; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/   # the stage rule reads them at the home
sed 's/^open-tickets: .*/open-tickets: 1/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
P start S01; [ "$RC" = 0 ] && [ "$(starts S01)" = 1 ] || fail 'the skeleton S01 was not started'
ev 'stage name=plan state=end session=S1'; cp .vid/metrics-events "$T/ev0"; cp .vid/RUN-STATE.md "$T/rs0"
git rev-parse HEAD > .vid/tw/applied
cp .vid/plan/setup "$T/setup0"
printf 'setup-answered key=state-repo value="owner/vid-state" words="that one" at=2026-11-19T09:00:00Z\nsetup-answered key=github-mode value="manual" words="by hand" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
# manual, no stage open: refused, nothing recorded
K=$(reps); P start S05; [ "$RC" = 1 ] || fail "in manual with no stage open S05 was not refused ($RC)"
grep -q "the call's stage" "$T/out" || fail 'the refusal does not name the call'"'"'s stage'
[ "$(starts S05)" = 0 ] && [ "$(reps)" = "$K" ] || fail 'with no stage open the start recorded a start or opened a stage'
# manual, inside the call's stage: S05 admitted past its stage, its unclosed builds-on and the limit
ev 'stage name=replan state=start session=call records=29'
K=$(reps); P start S05; [ "$RC" = 0 ] || fail "in manual S05 was refused ($RC)"
[ "$(starts S05)" = 1 ] || fail 'in manual S05 was not admitted: no step-start recorded'
grep -q 'admitted S05' "$T/out" || fail 'in manual the start does not say S05 is admitted'
ended "$K" 'the start of S05'
# a refused start records nothing, and ends its stage
K=$(reps); P start S99; [ "$RC" = 1 ] || fail "in manual a start of no step was not refused ($RC)"
[ "$(starts S99)" = 0 ] || fail 'a refused start recorded a start'; ended "$K" 'a refused start'
# a plan change in manual: owner-answer, ticket:<n>, the owner's words
printf 'published 7 kind=step step=S02 rows=ROW-001 plan=x base=none export=x parts=1 at=%s\n' "$(at)" >> .vid/tw/log
pt_rs 's/^\(step S05 | name: \)synonym-aware search/\1search by other names/'
K=$(reps); P change rows 'Yes, call it search by other names' --trigger owner-answer --evidence ticket:7 --expect 'the step named as the owner said'
[ "$RC" = 0 ] || fail "in manual the owner's plan change was refused ($RC)"
grep -q '^plan-change what=rows .* why="Yes, call it search by other names"' .vid/metrics-events || fail "the plan change is not recorded with the owner's words"
D=$(sed -n 's/.* decision=\([^ ]*\) why="Yes, call it search.*/\1/p' .vid/metrics-events | tail -n 1)
grep -qx 'trigger=owner-answer' ".vid/plans/decisions/$D.why" && grep -qx 'evidence=ticket:7' ".vid/plans/decisions/$D.why" || fail 'the change does not carry owner-answer and ticket:7'
ended "$K" 'the plan change'
pt_rs 's/^\(step S05 | name: \)search by other names/\1search by any name/'
K=$(reps); P change rows 'Yes, any name' --trigger owner-answer --evidence ticket:99 --expect 'the step named'
[ "$RC" = 1 ] || fail "a change naming no published ticket was not refused ($RC)"; ended "$K" 'a refused plan change'
pt_rs 's/^\(step S05 | name: \)search by any name/\1search by other names/'
# a call's change is held to the plan check, as a run's is, in both modes: a flag it adds refuses it, the recorded plan kept; in manual a row the
# owner accepted to place is no flag. S02 has not started, so no other check of the change names its row
pcs() { grep -c '^plan-change ' .vid/metrics-events; }
cp .vid/RUN-STATE.md "$T/rs1"; cp .vid/plan/setup "$T/setup1"
for MD in manual auto; do cp "$T/rs1" .vid/RUN-STATE.md; [ "$MD" = manual ] || cp "$T/setup0" .vid/plan/setup; pt_rs 's/ ROW-012//'
  N=$(pcs); P change rows 'ROW-012 left out' --trigger owner-answer --evidence ticket:7 --expect 'S02 smaller'
  [ "$RC" = 1 ] && [ "$(pcs)" = "$N" ] && grep -q 'planner.sh check: this change adds .* ROW-012 — in no step' "$T/out" || fail "in $MD a call's change that leaves a planned row in no step was recorded ($RC)"
  cp "$T/setup1" .vid/plan/setup; done
printf 'ROW-012\tno-step\t%s\tplace it later\n' "$(at)" > .vid/tw/to-place
P change rows 'ROW-012 waits, as the owner accepted' --trigger owner-answer --evidence ticket:7 --expect 'S02 smaller'
[ "$RC" = 0 ] || fail "in manual a change leaving a row the owner accepted to place was refused ($RC)"
rm .vid/tw/to-place; cp "$T/rs1" .vid/RUN-STATE.md; P change rows 'ROW-012 back' --trigger owner-answer --evidence ticket:7 --expect 'S02 as before'; [ "$RC" = 0 ] || fail 'the row put back was refused'
ev 'stage name=replan state=end session=call'
P change rows 'Yes, any name' --trigger owner-answer --evidence ticket:7 --expect 'the step named'
[ "$RC" = 1 ] && grep -q "the call's stage" "$T/out" || fail "in manual with no stage open a plan change was not refused ($RC)"
pt_rs 's/^\(step S05 | name: \)search by any name/\1search by other names/'
# a caller that holds a stage open is left alone
ev 'stage name=plan state=start session=caller records=29'; K=$(reps)
P start S03; [ "$RC" = 0 ] && [ "$(starts S03)" = 1 ] || fail "in manual S03 was not admitted inside the caller's sitting"
[ "$(reps)" = "$K" ] || fail "a start inside the caller's open sitting opened a stage of its own"
sh "$CHECKS/plan.sh" gate > /dev/null 2>&1 || fail "the caller's sitting was ended by the start"
ev 'stage name=plan state=end session=caller'
# breadth first: S04, building on the unclosed S02 and S03, past the graded gate
pt_rs 's/^plan: required$/plan: required\nstrategy: breadth-first/'; grep -q '^strategy: breadth-first' .vid/RUN-STATE.md || fail 'the toy is not breadth first'
ev 'stage name=replan state=start session=call2 records=29'
K=$(reps); P start S04; [ "$RC" = 0 ] && [ "$(starts S04)" = 1 ] || fail "in manual under breadth first S04 was not admitted ($RC)"
ended "$K" 'the start of S04 under breadth first'
# auto: inside a planning sitting, the same S05 refused, nothing recorded
cp "$T/ev0" .vid/metrics-events; cp "$T/setup0" .vid/plan/setup; cp "$T/rs0" .vid/RUN-STATE.md
printf 'setup-answered key=github-mode value="auto" words="DevAgent" at=2026-11-19T09:00:00Z\n' >> .vid/plan/setup
ev 'stage name=plan state=start session=S2 records=29'
P start S05; [ "$RC" = 1 ] || fail "in auto S05 was not refused ($RC)"
[ "$(starts S05)" = 0 ] || fail 'in auto the refused S05 has a start recorded'
grep -q 'holds rows outside stages' "$T/out" || fail 'in auto S05 is not refused by the stage rule'
tail -n 1 .vid/metrics-events | grep -q '^refused phase=admission by=stage .* step=S05 ' || fail 'in auto the refusal of S05 is not recorded by=stage'
exit 0
