#!/bin/sh
# Purpose: selftest case — two stages in work at once on the owner's own words (PD-22), checks/queue.sh control beside, plan.sh's admission and
# the round, on the writer's toy and the fake gh, GitHub auto. Stage 1 in work, S05 of stage 2 ready, its one prerequisite closed: refused for
# its stage, as ever, and waiting. `control beside on 2 "<words>"`: refused without words, with a delegate's name, for a stage that is not the next,
# on the last stage, with a hold recorded, once stage 1 has its candidate, twice; each refusal writes nothing. Said once it holds: the round
# tries S05 again by itself and publishes it while stage 1 is open; a step whose prerequisite is unfinished stays refused, and so does a step two
# stages ahead. `off`: S05's ticket stays open and started, no new step of stage 2 goes out. The status says both stages, and which closes first;
# a hold after stage 1 stops stage 2's new steps. A run state that names no
# stage, as the switch from GitHub manual leaves it, is given the stage in work by the start of a call, so both on and off work there. In GitHub manual there is no hold to lift, and none is recorded. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
HOME=$(mktemp -d); export HOME; T=$(mktemp -d); trap 'rm -rf "$T" "$HOME"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "stage-beside: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $* failed: $RC"; }
q() { RC=0; sh "$CHECKS/queue.sh" "$@" > "$T/out" 2>&1 || RC=$?; }
ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
RS=.vid/RUN-STATE.md; A=.vid/decide/queue/answers
rs() { sed "$1" $RS > "$T/rs" && cat "$T/rs" > $RS; }
sum() { cat $RS $A 2>/dev/null | cksum; }
refd() { w=$1; shift; s0=$(sum); q control beside "$@"; [ "$RC" != 0 ] && [ "$(sum)" = "$s0" ] || fail "not refused, or something was written: control beside $*"; ok "$w"; }
adm() { RC=0; sh "$CHECKS/plan.sh" start "$1" > "$T/out" 2>&1 || RC=$?; }
tw_toy "$T/toy"; tw_skel || fail "the skeleton round failed: $(cat "$T/werr" "$T/sk" 2>/dev/null | tail -n 3)"
mkdir -p checks; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/   # the stage rule reads them at the home
rs 's/^stage: 0$/stage: 1/'; grep -qx 'stage: 1' $RS || fail 'the toy is not at stage 1'
sed 's/^open-tickets:.*/open-tickets: 5/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=33'; sh "$CHECKS/github.sh" lock-take t > "$T/out" 2>&1 || fail 'no lock'
tw_ready || fail 'the steps were not made ready for the round'
# as ever: S05 is refused for its stage, and stays so once its prerequisite is closed
rd next; ok '^refused start S05: .*holds rows outside stages 0 to 1'; tw_closed S02; rd next; no 'S05'
q status; no 'beside'; cp $RS "$T/rs0"
# the refusals
W='yes, start stage 2 next to stage 1, 100% sure'
refd "the owner's words" on 2; refd "the owner's words" on 2 ' '; refd 'no --by' on 2 --by RM "$W"; refd 'no --by' on 2 "$W" --by delegate; refd 'no --by' --by stand-in on 2 "$W"
refd 'the next stage is 2' on 3 "$W"; refd 'the next stage is 2' on 1 "$W"; refd 'the stage' on "$W"; refd 'not on' off "$W"
rs 's/^stage: 1$/stage: 2/'; refd 'the last stage' on 3 "$W"; rs 's/^stage: 2$/stage: 1/'
q control hold 'stop after stage 1'; [ "$RC" = 0 ] || fail 'the hold was not recorded'; refd 'a hold' on 2 "$W"; cat "$T/rs0" > $RS
cp .vid/tw/handed "$T/h"; tw_hand 'candidate 1'; refd 'has its candidate' on 2 "$W"; cat "$T/h" > .vid/tw/handed
# the owner's yes: both stages named, the words kept as given; twice is refused
q control beside on 2 "$W"; [ "$RC" = 0 ] || fail 'the yes was refused'; ok '^stage 2 beside stage 1: on'; ok '^nothing unfinished under: S05 '; grep -qx 'beside: 1' $RS || fail 'no beside line'
awk -F'\t' -v w="$W" '$2 == "control:beside" && $3 == "on 1" && $4 == w && $5 == "owner" { f = 1 } END { exit !f }' $A || fail "the record: $(tail -n 1 $A)"
refd 'on already' on 2 "$W"
q status; ok '^stage 2: in work beside stage 1 on the owner.s word; it closes after stage 1: .*one test site'
# a prerequisite unfinished: refused still; two stages ahead: refused still
cp .vid/tw/handed "$T/h"; grep -v '^closed S02 ' "$T/h" > .vid/tw/handed; adm S05; [ "$RC" != 0 ] || fail 'S05 started with S02 unfinished'; ok 'S02'
# nor when its every row was a started step's before a split
cp .vid/metrics-events "$T/ev"; PH=$(sed -n 's/^plan-change .*hash=\([^ ]*\).*/\1/p' .vid/metrics-events | tail -n 1); sed 's/^step S05 /step S09 /' ".vid/plans/$PH.plan" > .vid/plans/feedfeedfeed.plan; echo 'step-start step=S09 plan=feedfeedfeed base=x at=2026-11-09T10:00:00Z' >> .vid/metrics-events
adm S05; [ "$RC" != 0 ] || fail 'a split step of stage 2 started with S02 unfinished'; ok 'S05 builds on S02'; sh "$CHECKS/plan.sh" ahead > "$T/out" 2>&1; no '^ahead'; ok 'S05.*S02$'; cat "$T/ev" > .vid/metrics-events; rm .vid/plans/feedfeedfeed.plan
cat "$T/h" > .vid/tw/handed
cp $RS "$T/rs1"; rs 's/^stage: 1$/stage: 0/; s/^beside: 1$/beside: 0/'; adm S05; [ "$RC" != 0 ] || fail 'a step two stages ahead started'; ok 'holds rows outside stages 0 to 1'; cat "$T/rs1" > $RS
# the round tries it again by itself, and publishes it while stage 1 is open
rd next; ok '^published '; N5=$(sed -n 's/^published \([0-9]*\) .*step=S05 .*/\1/p' .vid/tw/log); [ -n "$N5" ] || fail 'S05 was not published on the yes'; ! grep -q '^candidate 1' .vid/tw/handed || fail 'stage 1 is not open: nothing is proved'
# a hold after stage 1 while both are in work: nothing more of stage 2, its ticket out goes on
cp $RS "$T/rs1"; q control hold 'stop after stage 1'; [ "$RC" = 0 ] || fail 'the hold was refused'; ok 'stage 2.*already out go on'; cat "$T/rs1" > $RS
# off: the line gone; what is out stays, started; off twice is refused
refd "the owner's words" off; refd 'no --by' off --by RM "$W"; q control beside off 'no more of stage 2 for now'; [ "$RC" = 0 ] || fail 'off was refused'; ok '^stage 2 beside stage 1: off.*already out go on'; ! grep -q '^beside:' $RS || fail 'the line stayed'
grep -q '^OPEN' "$T/gh/issues/$N5/state" 2>/dev/null || [ ! -f "$T/gh/issues/$N5/state" ] || fail 'off closed a ticket out'; adm S05; [ "$RC" = 0 ] || fail 'a started step was refused after off'; ! grep -q "^withdrawn $N5 " .vid/tw/log || fail 'off withdrew a ticket'
q status; no 'beside'; refd 'not on' off "$W"
# a run state the switch to GitHub manual made names no stage: the start of a call names it, and on and off both work
cp $RS "$T/rs1"; cp .vid/tw/handed "$T/h"; tw_hand "stage-closed 0 | stand-in: RM at 0123456789ab candidate 1"; rs '/^stage:/d'; ! grep -q '^stage:' $RS || fail 'the scene is wrong: a stage is named'
RC=0; CLAUDE_CODE_SESSION_ID=t sh "$CHECKS/connect.sh" start --yes > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "the start was refused: $RC"
q control beside on 2 "$W"; [ "$RC" = 0 ] || fail 'the yes was refused where no stage was named'; q control beside off 'no more of it'; [ "$RC" = 0 ] || fail 'off was refused where no stage was named'; ok '^stage 2 beside stage 1: off'; grep -qx 'stage: 1' $RS || fail 'the start named another stage'
cat "$T/rs1" > $RS; cat "$T/h" > .vid/tw/handed
# GitHub manual: nothing holds a later stage's step there, so nothing is lifted
VID_CALLER=mode; export VID_CALLER; refd 'GitHub manual' on 2 "$W"
echo 'stage-beside: ok'
