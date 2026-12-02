#!/bin/sh
# Purpose: selftest case — moving a taken ticket to another DevAgent (FP-P4 §10, ViD's side), checks/round.sh's label pass and alarms on TW's
# toy and the fake gh, while routing. S03 in lane api, held by b, taken by b (`vid: claimed b`); a plan change moves S03 to lane web, held
# by a: the step posts one `vid: move a` (then `by: RM`) on its ticket, and none at the next step; the ticket keeps dev-b, and the round
# flags `move-waiting <n> b` while no release comes. After `vid: released b` the holder is a: the ticket relabelled dev-a, a `holder` line,
# the flag cleared. A ticket bare-marked before routing, its lane never moved, is never asked to move (its mark the bare-mark token's,
# not its lane holder's). A ticket taken by a, whose lane web is handed to c in the settings with no plan change, is never asked to move
# (PARALLEL-DEVAGENTS §2.1: a DevAgent finishes the issues it marked first). A merged ticket is never asked to move. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "round-move: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
pt_teams 'web | the pages | strict | 1' 'api | the service | core | 1'
pt_rs 's/^\(step S0[124] .*lane:\) devagent/\1 web/'; pt_rs 's/^\(step S0[35] .*lane:\) devagent/\1 api/'
sh "$CHECKS/plan.sh" change other 'the lanes by team' --trigger scope-change --evidence step:S02 --expect 'two lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
printf 'devagent: a | lanes: web | engineer: eng-a\ndevagent: b | lanes: api | engineer: eng-b\ndevagent: s | lanes: - | stage | engineer: eng-s\ndevagent: c | lanes: - | engineer: eng-c\n' >> .vid/tw/settings
labs() { grep -x 'dev-.*' "$T/gh/issues/$1/labels" 2>/dev/null | paste -sd ' ' - || true; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
moves() { grep -lx "vid: move $2" "$T/gh/issues/$1/comments"/* 2>/dev/null | grep -c . || true; }
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'
for x in s a b c; do say "$RN" "vid: devagent $x | engineer: eng-$x"; done; rd step; grep -q '^routing stage=s ' .vid/tw/log || fail 'routing did not begin'
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; X=$(sed -n 's/^published \([0-9]*\) .*step=S02 .*/\1/p' .vid/tw/log); Y=$(sed -n 's/^published \([0-9]*\) .*step=S03 .*/\1/p' .vid/tw/log); [ -n "$X" ] && [ -n "$Y" ] || fail 'S02 and S03 not both published'
[ "$(labs "$Y")" = dev-b ] || fail "#$Y carries '$(labs "$Y")', not dev-b"
# b takes it; a plan change moves S03 to lane web, a's
say "$Y" 'vid: claimed b'; rd step; [ "$(moves "$Y" a)" = 0 ] || fail 'a move asked before any lane moved'
pt_rs 's/^\(step S03 .*lane:\) api/\1 web/'; sh "$CHECKS/plan.sh" change other 'S03 to the pages team' --trigger scope-change --evidence step:S03 --expect 'S03 in web' > "$T/out" 2>&1 || fail 'the lane change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified again'
rd step; [ "$(moves "$Y" a)" = 1 ] || fail "the lane change posted $(moves "$Y" a) vid: move a on #$Y, not 1"
f=$(grep -lx 'vid: move a' "$T/gh/issues/$Y/comments"/*); [ "$(sed -n 2p "$f")" = 'by: RM' ] || fail "the move's second line: $(sed -n 2p "$f")"
[ "$(labs "$Y")" = dev-b ] || fail "#$Y carries '$(labs "$Y")' before b released it, not dev-b"
rd step; [ "$(moves "$Y" a)" = 1 ] || fail 'the move was asked again'; grep -q "^flag move-waiting $Y b: #$Y waits for b to release it" "$T/out" || fail 'no move-waiting flag while no release comes'
# b releases: the holder is a, relabelled, the flag cleared
say "$Y" 'vid: released b'; rd step; [ "$(labs "$Y")" = dev-a ] || fail "#$Y carries '$(labs "$Y")' after b released it, not dev-a"
grep -q "^holder $Y a at=" .vid/decide/holders || fail 'the new holder is not recorded'; grep -q "flag-cleared word=move-waiting on=$Y-b" .vid/metrics-events || fail 'move-waiting not cleared by the release'
[ "$(moves "$Y" a)" = 1 ] || fail 'a move asked after the release'
# a bare mark before routing, no lane moved: X (S02, lane web, a's) bare-marked, published before routing's before: its holder is the
# bare-mark token's, s, and no move is asked, since S02's lane never moved
sed "s/^\(routing .* before=\)[0-9]*/\1$X/" .vid/tw/log > "$T/l" && cat "$T/l" > .vid/tw/log; say "$X" 'vid: claimed'; rd step
[ "$(labs "$X")" = dev-s ] || fail "#$X, bare-marked before routing, carries '$(labs "$X")', not dev-s"; [ "$(moves "$X" a)" = 0 ] || fail "#$X, bare-marked before routing with no lane change, was asked to move to a"
# the holder changes, the lane does not: Y, taken by a after the release; lane web handed from a to c in the settings, no plan change: no
# move, a keeps Y; then web handed back to a
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
say "$Y" 'vid: claimed a'; rd step; setl 's/^devagent: a | lanes: web /devagent: a | lanes: - /; s/^devagent: c | lanes: - /devagent: c | lanes: web /'; rd step
[ "$(moves "$Y" c)" = 0 ] || fail "#$Y, taken by a, was asked to move to c when only the holder of its lane changed"; [ "$(labs "$Y")" = dev-a ] || fail "#$Y carries '$(labs "$Y")' after its lane was handed to c, not dev-a"
setl 's/^devagent: a | lanes: - /devagent: a | lanes: web /; s/^devagent: c | lanes: web /devagent: c | lanes: - /'; rd step
# a merged ticket is never asked to move: Y, taken by a after the release and merged, its lane moved to api
W=$T/w; git clone -q "$T/code.git" "$W" 2>/dev/null; git -C "$W" checkout -q -b "ticket-$Y"; git -C "$W" -c user.name=a -c user.email=a@b commit -q --allow-empty -m t; git -C "$W" push -q origin "ticket-$Y" 2>/dev/null
P=$(gh pr create -R $R --head "ticket-$Y" --base main --title t --body "$(printf 'ticket: #%s\n\nDecisions: none' "$Y")" | sed 's/.*\///'); git -C "$W" rev-parse HEAD > "$T/gh/prs/$P/merge"; echo MERGED > "$T/gh/prs/$P/state"
pt_rs 's/^\(step S03 .*lane:\) web/\1 api/'; sh "$CHECKS/plan.sh" change other 'S03 back to the service team' --trigger scope-change --evidence step:S03 --expect 'S03 in api' > "$T/out" 2>&1 || fail 'the second lane change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified a third time'
RC=0; sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || RC=$?; [ "$(moves "$Y" b)" = 0 ] || fail "a merged ticket was asked to move ($RC)"
exit 0
