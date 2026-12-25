#!/bin/sh
# Purpose: selftest case — the next stage offered to the owner (PD-22), checks/plan.sh ahead and round.sh next while routing, on the writer's
# toy (six lanes) and the fake gh. Two DevAgents; one's steps are done and the other's stage 1 goes on. `plan.sh ahead` reads only: each step of
# the next stage every prerequisite of which is finished, with its lane and the parts it shares with stage 1's steps in work, and those that wait.
# The round prints one `beside-offer` line then, with the shared parts and what is done again if stage 1 finds something (in GitHub manual, a warning beside the publish move); none while the free
# DevAgent's own step of stage 1 is about to go out, none for a step whose prerequisite is unfinished. Asked as ViD's own question (`--for beside:1`)
# it comes no more, whatever the answer; asked twice is refused; a delegate's or the run manager's answer is refused; the owner's yes prints
# the command that starts it. It is a stage's question no more once its candidate is named. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "stage-beside-offer: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
GS=$CHECKS/github.sh; QS=$CHECKS/queue.sh; R=owner/code; TAB=$(printf '\t')
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }; ok() { grep -q -- "$1" "$T/out" || fail "no line: $1"; }; no() { ! grep -q -- "$1" "$T/out" || fail "a line: $1"; }
q() { RC=0; sh "$QS" "$@" > "$T/out" 2>&1 || RC=$?; }
ah() { sh "$CHECKS/plan.sh" ahead > "$T/out" 2>&1 || fail 'ahead failed'; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
num() { sed -n "s/^published \([0-9]*\) .*step=$1 .*/\1/p" .vid/tw/log; }
fin() { tw_closed "$1"; tw_close "$(num "$1")"; }
tw_toy "$T/toy"; pt_teams 'a | the pages | strict | 2' 'b | the feeds | core | 2'
cat > "$T/blk" <<'B'
step S01 | name: save a search and read the first digest | modules: web digest | builds-on: - | rows: ROW-003 ROW-004 | lane: a-1 | kind: skeleton
step S02 | name: new jobs only | modules: ingest | builds-on: S01 | rows: ROW-001 ROW-005 ROW-008 | lane: b-1
step S03 | name: each listed once | modules: digest | builds-on: S01 | rows: ROW-012 ROW-013 ROW-015 | lane: a-1
step S04 | name: limits, backups, failures and the data move | modules: digest ingest | builds-on: S02 S03 | rows: ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | lane: a-1
step S06 | name: the rest | modules: mail web | builds-on: S03 | rows: ROW-016 HOS-001 SEAM-002 DIF-002 RULE-005 ROW-006 ROW-007 ROW-010 ROW-014 ROW-019 RULE-001..RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | lane: a-1
step S05 | name: synonym-aware search | modules: search digest | builds-on: S02 | rows: ROW-017 | lane: b-1
needs ROW-003 ROW-004 | -
needs ROW-001 ROW-005 ROW-008 | -
needs ROW-012 ROW-013 ROW-015 | -
needs ROW-002 ROW-009 ROW-011 ROW-018 HOS-003 DIF-001 RULE-004 | -
needs ROW-016 HOS-001 SEAM-002 DIF-002 RULE-005 ROW-006 ROW-007 ROW-010 ROW-014 ROW-019 RULE-001 RULE-002 RULE-003 HOS-002 HOS-004 SEAM-001 HOS-005 | -
needs ROW-017 | -
shared: web
B
awk -v B="$T/blk" '/^```vid-plan/ { print; while ((getline l < B) > 0) print l; s = 1; next } s && /^```/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
sh "$CHECKS/plan.sh" change other 'two teams' --trigger scope-change --evidence step:S02 --expect 'two teams' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
mkdir -p checks; cp "$CHECKS/stages.sh" "$CHECKS/prd.sh" checks/; sed 's/^stage: 0$/stage: 1/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md
M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges
sed 's/^open-tickets:.*/open-tickets: 6/' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; printf 'devagent: A | lanes: a-1 | stage | engineer: e-a\ndevagent: B | lanes: b-1 | engineer: e-b\n' >> .vid/tw/settings
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; for x in a b; do say "$RN" "vid: devagent $x | engineer: e-$x"; done
# DevAgent B's one step of stage 1 is not ready yet: it is about to have work, nothing is offered; nor while it builds it
tw_ready S03 S04 S05 S06 || fail 'the steps were not made ready'; rd next; ok '^published'; no 'beside-offer'; [ -z "$(num S02)" ] || fail 'S02 went out unready: nothing is proved'
ah; ok "^waits${TAB}S05${TAB}synonym-aware search${TAB}b-1${TAB}S02$"; no '^ahead'
tw_ready S02 || fail 'S02 was not made ready'; rd next; [ -n "$(num S02)" ] || fail 'S02 did not go out'; no 'beside-offer'
# S02 finished: B is free, S05 rests on nothing unfinished and shares digest with S03, in work
fin S02; cp .vid/RUN-STATE.md "$T/r1"; E=$(wc -l < .vid/metrics-events); ah; ok "^ahead${TAB}S05${TAB}synonym-aware search${TAB}b-1${TAB}digest with S03${TAB}-$"; no '^waits'; [ "$(wc -l < .vid/metrics-events)" = "$E" ] && cmp -s "$T/r1" .vid/RUN-STATE.md || fail 'ahead wrote something'
rd next; ok '^beside-offer 2 beside 1: S05 synonym-aware search, lane b-1, B free · shares digest with S03 · if stage 1 finds something in a part it uses, that part is done again$'; [ "$(grep -c '^beside-offer' "$T/out")" = 1 ] || fail 'more than one offer line'; [ -z "$(num S05)" ] || fail 'S05 went out with no yes'
# GitHub manual, which holds no step for its stage: the same said beside the publish move; GitHub auto's warnings are as they were
wn() { VID_CALLER=$1 sh "$CHECKS/plan.sh" warnings S05 > "$T/out" 2>&1 || fail "no warnings ($1)"; ok "^warning${TAB}publish${TAB}S05${TAB}stage-ahead"; }
git rev-parse HEAD > .vid/tw/applied; wn mode; ok "^warning${TAB}publish${TAB}S05${TAB}beside${TAB}it can be built beside stage 1, and shares digest with S03, still in work${TAB}that part done again if stage 1 finds something there$"; rm .vid/tw/applied; wn mode-auto; no "${TAB}beside${TAB}"
# asked once: the line comes no more; a second question for the stage is refused
Q='Shall B start stage 2 now, beside stage 1?'; q ask own "$Q" --gates nothing --for beside:1; [ "$RC" = 0 ] || fail 'the question was refused'; QN=$(sed -n 's/^asked \(Q[0-9]*\) own .*/\1/p' "$T/out")
rd next; no 'beside-offer'; q ask own 'Once more: stage 2 now?' --for beside:1; [ "$RC" != 0 ] || fail 'the stage was offered twice'; ok 'asked already'
for b in delegate RM stand-in; do q answer "$QN" --by $b 'yes, start it'; [ "$RC" != 0 ] || fail "$b started stage 2"; ok "two stages at once is the owner's"; done; ! grep -q 'own:' .vid/decide/queue/answers || fail 'an answer not theirs was recorded'
cp -R .vid "$T/vid"; q answer "$QN" 'yes, start stage 2 beside it'; [ "$RC" = 0 ] || fail "the owner's yes was refused"; ok 'control beside on 2 "<their words>"'; no 'door: /vid fix'; ! grep -q '^beside:' .vid/RUN-STATE.md || fail 'the answer alone started it: its words may be a no'
q control beside on 2 'yes, start stage 2 beside it'; [ "$RC" = 0 ] || fail 'the yes was not taken'; rd next; [ -n "$(num S05)" ] || fail 'S05 did not go out on the yes'; no 'beside-offer'; grep -qx dev-b "$T/gh/issues/$(num S05)/labels" || fail "S05 is not B's"
# not answered, and stage 1 has its candidate: the question is moot, and goes
rm -rf .vid; cp -R "$T/vid" .vid; tw_hand 'candidate 1'; q list; no 'stage 2 now'
echo 'stage-beside-offer: ok'
