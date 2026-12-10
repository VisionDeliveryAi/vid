#!/bin/sh
# Purpose: selftest case — a run, a grade or an okay asked outside the round carries its holder label when the ask returns
# (checks/github.sh run-ask, grade-ask, deploy-ask), on the label pass's scene: TW's toy and the fake gh, lanes web and api,
# DevAgents a (web), b (api), s (the stage holder) and c (none), routing begun, github.sh called directly with no round.
# A run of a plan step goes to its lane's holder (S03, lane api: b), any other run, a grade and an okay to the stage holder (s);
# each a `holder <n> <token> at=` line; before routing, and for a lane with no holder, no holder label; with the prefix `vid:`
# the label is vid:dev-b, never the prefix twice, never two holder labels; once the asker has recorded its ask (the close ask
# record), the following round step's label pass edits none of them; DevAgent b's next lists the S03 run before any round
# (where devagent/ is present). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "ask-holder-label (prefix '$PX'): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
DM=''; [ ! -d "$CHECKS/../devagent" ] || DM=$(cd "$CHECKS/.." && pwd -P)/devagent/dev-manager/dm.sh
for PX in '' 'vid:'; do
T=$T0/p${PX%:}; mkdir -p "$T"; tw_toy "$T/toy"; GS=$CHECKS/github.sh; R=owner/code
rd() { RC=0; sh "$CHECKS/round.sh" "$@" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "round.sh $1 failed ($RC)"; }
sed "s/^labels-prefix:.*/labels-prefix: $PX/" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
pt_teams 'web | the pages | strict | 1' 'api | the service | core | 1'
pt_rs 's/^\(step S0[124] .*lane:\) devagent/\1 web/'; pt_rs 's/^\(step S0[35] .*lane:\) devagent/\1 api/'
sh "$CHECKS/plan.sh" change other 'the lanes by team' --trigger scope-change --evidence step:S02 --expect 'two lanes' > "$T/out" 2>&1 || fail 'the plan change was refused'; tw_ratify 'Yes, publish it' || fail 'not ratified'
sh "$CHECKS/event.sh" 'stage name=run state=start session=t records=29'; tw_skel || fail 'the skeleton round failed'; M=$(git --git-dir="$T/code.git" rev-parse main); mkdir -p .vid/decide; echo 900 >> .vid/decide/merged-prs; printf '900\t1\t%s\t%s\n' "$M" "$M" >> .vid/decide/merges; sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
printf 'devagent: a | lanes: web | engineer: eng-a\ndevagent: b | lanes: api | engineer: eng-b\ndevagent: s | lanes: - | stage | engineer: eng-s\ndevagent: c | lanes: - | engineer: eng-c\n' >> .vid/tw/settings
labs() { grep -x "${PX}dev-.*" "$T/gh/issues/$1/labels" 2>/dev/null | paste -sd ' ' - || true; }
is() { [ "$(labs "$1")" = "${2:+${PX}dev-$2}" ] || fail "#$1 carries '$(labs "$1")', not '${2:+${PX}dev-$2}' ($3)"; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
printf 'An ask of the self-test.\n' > "$T/b"
ask() { RC=0; sh "$GS" "$@" --commit "$M" --title "an ask, $2" --body-file "$T/b" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "$1 $2 failed ($RC)"; tail -n 1 "$T/out"; }
# routing begins: the registry made by a round step, each DevAgent declared, a second step
rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'
for x in s a b c; do say "$RN" "vid: devagent $x | engineer: eng-$x"; done; rd step; grep -q '^routing stage=s ' .vid/tw/log || fail 'routing did not begin'
# while routing, asked with no round: S03's close run for b, a stage run, a grade and an okay for s
CR=$(ask run-ask --step S03); is "$CR" b "S03's close run, as the ask returns"
SR=$(ask run-ask --step stage-1); is "$SR" s 'a stage run'
GR=$(ask grade-ask --stage 1); is "$GR" s 'a grade'
DP=$(ask deploy-ask --stage 1); is "$DP" s 'a staging okay'
for n in "$CR:b" "$SR:s" "$GR:s" "$DP:s"; do grep -q "^holder ${n%%:*} ${n#*:} at=" .vid/decide/holders 2>/dev/null || fail "no holder line for #${n%%:*}"; done
# the asker records its ask as close-step.sh does; the step closed, so no close machinery reads the planted record
mkdir -p .vid/decide/close/S03/1; printf 'issue\t%s\n' "$CR" > .vid/decide/close/S03/1/ask; tw_hand 'closed S03'
# DevAgent b's next lists the S03 run before any round (where devagent/ is present)
if [ -n "$DM" ]; then mkdir -p "$T/wb"; RC=0; (cd "$T/wb" && sh "$DM" here $R b) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "dm.sh here $R b failed ($RC)"
  RC=0; (cd "$T/wb" && DM_WORK=$T/wb sh "$DM" next) > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "b's next failed ($RC)"
  grep -q " $CR\$" "$T/out" || fail "b's next does not list S03's close run #$CR"; fi
# the following round step's label pass finds every label right: none of the four issues edited
grep -c '^gh issue edit ' "$T/gh/log" > "$T/e0" || :; rd step
for n in "$CR" "$SR" "$GR" "$DP"; do ! sed -n "$(( $(cat "$T/e0") + 1 )),\$p" "$T/gh/log" | grep -q "^gh issue edit $n\\( \\|\$\\)" || fail "the label pass edited #$n"; done
is "$CR" b 'after a round step'; is "$GR" s 'after a round step'
# a lane with no holder: a run of its step unlabelled
sed 's/^devagent: b | lanes: api /devagent: b | lanes: - /' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
NR=$(ask run-ask --step S05); is "$NR" '' 'a lane with no holder'; sed 's/^devagent: b | lanes: - /devagent: b | lanes: api /' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
# before routing (the routing line set aside): no ask carries a holder label
grep '^routing ' .vid/tw/log > "$T/rl"; grep -v '^routing ' .vid/tw/log > "$T/l" && cat "$T/l" > .vid/tw/log
for a in 'run-ask --step S03' 'run-ask --step stage-1' 'grade-ask --stage 1' 'deploy-ask --stage 1'; do n=$(ask $a); is "$n" '' "before routing, $a"; done
cat "$T/rl" >> .vid/tw/log
for d in "$T"/gh/issues/*; do [ "$(grep -c "^${PX}dev-" "$d/labels" 2>/dev/null || true)" -le 1 ] || fail "#${d##*/} carries two holder labels"; ! grep -q "^${PX}${PX}dev-" "$d/labels" 2>/dev/null || [ -z "$PX" ] || fail "#${d##*/} carries the prefix twice"; done
done
exit 0
