#!/bin/sh
# Purpose: selftest case — the holder label (PARALLEL-DEVAGENTS §2.3), checks/round.sh's label pass at every step and at the end of next,
# on TW's toy and the fake gh, with an empty prefix and with `vid:`. Two lanes, two holders and a stage holder: nothing labelled before
# routing; untaken tickets labelled by their lane, each move a `holder` line; a step close's run by its step's lane; a stage run, a grade
# and a staging okay for the stage holder; a ticket published by next labelled when next returns; a ticket whose earliest mark is
# `vid: claimed b` keeps b after its lane moves to c, while the lane's untaken work moves in one pass; a bare mark on work published before
# routing is the bare-mark token's, and stays so after `stage` moves; a lane with no holder leaves its untaken work unlabelled; a pass
# with nothing to change edits no issue; never two holder labels; the label is <prefix>dev-<token>, never the prefix twice; with the
# empty prefix, dev-docs beside a holder label is never removed and its issue, kept as it is, counts for its holder (ticket-hours).
# Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T0=$(mktemp -d); trap 'rm -rf "$T0"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "devagent-label-pass (prefix '$PX'): $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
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
mk() { n=$(gh issue create -R $R --title "$1" --body x --label "$PX$2" | sed 's/.*\///'); printf 'asked %s %s stage=1 commit=0000000 at=2026-11-03T09:00:00Z\n' "$n" "$2" >> .vid/tw/log; echo "$n"; }
say() { printf '%s\nby: DM\n' "$2" > "$T/c"; gh issue comment "$1" -R $R --body-file "$T/c" > /dev/null; }
setl() { sed "$1" .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; }
# before routing: the registry made, nothing labelled
SR=$(mk 'a stage run' run); rd step; RN=$(sed -n 's/^registry \([0-9][0-9]*\) at=.*/\1/p' .vid/tw/log); [ -n "$RN" ] || fail 'no registry issue'; is "$SR" '' 'before routing'
for x in s a b c; do say "$RN" "vid: devagent $x | engineer: eng-$x"; done; rd step; grep -q '^routing stage=s ' .vid/tw/log || fail 'routing did not begin'; is "$SR" s 'a stage run'
# next publishes S02 and S03, each labelled by its lane when next returns
tw_ready || fail 'the steps were not made ready for the round (FP-P3 R7.5)'
rd next; X=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | head -n 1); Y=$(sed -n 's/^published \([0-9]*\)$/\1/p' "$T/out" | sed -n 2p); [ -n "$Y" ] || fail 'S02 and S03 not both published'
[ "$(sed -n "s/^published $X .*step=\([^ ]*\).*/\1/p" .vid/tw/log)" = S02 ] || { Z=$X; X=$Y; Y=$Z; }
is "$X" a 'S02, lane web'; is "$Y" b 'S03, lane api'; grep -q "^holder $X a at=" .vid/decide/holders && grep -q "^holder $Y b at=" .vid/decide/holders || fail 'the moves are not recorded'
# PD §2.3, the empty prefix: dev-docs, no DevAgent's token and no label ViD made, is no holder label: the pass never removes it, and an
# issue kept as it is (a bare mark after routing's before) counts for its one holder label beside it, in its ticket-hours alarm
if [ -z "$PX" ]; then has() { grep -qx "$2" "$T/gh/issues/$1/labels" 2>/dev/null; }
  gh issue edit "$X" -R $R --add-label dev-docs > /dev/null; rd step; has "$X" dev-docs && has "$X" dev-a || fail "#$X carries '$(paste -sd ' ' "$T/gh/issues/$X/labels")' after a pass, not dev-a and dev-docs"
  say "$X" 'vid: claimed'; sed "s/^\(published $X .*\) at=.*/\1 at=2026-01-01T00:00:00Z/" .vid/tw/log > "$T/l" && cat "$T/l" > .vid/tw/log
  awk -v n="$X" '$1 == "holder" && $2 == n { $4 = "at=2026-01-01T00:00:00Z" } { print }' .vid/decide/holders > "$T/h" && cat "$T/h" > .vid/decide/holders
  rd step; has "$X" dev-docs || fail "#$X lost dev-docs, kept as it is"
  grep -q "^flag ticket-hours $X a" "$T/out" || fail "#$X, kept as it is with dev-a beside dev-docs and open for months, is not a's in the ticket-hours alarm: $(grep "^flag ticket-hours $X" "$T/out")"
  gh issue edit "$X" -R $R --remove-label dev-docs > /dev/null; fi
# a step close's run, a stage run's grade and a staging okay
CR=$(mk "S03's close" run); mkdir -p .vid/decide/close/S03/1; printf 'issue\t%s\n' "$CR" > .vid/decide/close/S03/1/ask; tw_hand 'closed S03'   # closed, so no close machinery reads the planted ask
GR=$(mk 'a grade' grade); DP=$(mk 'a staging okay' deploy); rd step; is "$CR" b "S03's close run"; is "$GR" s 'a grade'; is "$DP" s 'a staging okay'
# nothing changed: no issue edited
grep -c '^gh issue edit ' "$T/gh/log" > "$T/e0"; rd step; [ "$(grep -c '^gh issue edit ' "$T/gh/log")" = "$(cat "$T/e0")" ] || fail 'a pass with nothing to change edited an issue'
# taken by b, then lane api moves to c: the taken ticket stays b's, the untaken run moves in one pass, recorded
say "$Y" 'vid: claimed b'; setl 's/^devagent: b | lanes: api /devagent: b | lanes: - /; s/^devagent: c | lanes: - /devagent: c | lanes: api /'; rd step
is "$Y" b 'taken by b, its lane moved'; is "$CR" c 'untaken, its lane moved'; grep -q "^holder $CR c at=" .vid/decide/holders || fail 'the move to c is not recorded'
# a bare mark on the stage run, published before routing: the bare-mark token's, kept after stage moves to c
say "$SR" 'vid: started'; setl 's/^devagent: s | lanes: - | stage /devagent: s | lanes: - /; s/^devagent: c | lanes: api /devagent: c | lanes: api | stage /'; rd step
is "$SR" s 'bare-marked before routing, after stage moved'; is "$GR" c 'the grade, after stage moved'
# a lane with no holder: its untaken work unlabelled, taken work kept
setl 's/^devagent: c | lanes: api /devagent: c | lanes: - /'; rd step; is "$CR" '' 'a lane with no holder'; is "$Y" b 'taken, its lane held by none'
for d in "$T"/gh/issues/*; do [ "$(grep -c "^${PX}dev-" "$d/labels" 2>/dev/null || true)" -le 1 ] || fail "#${d##*/} carries two holder labels"; ! grep -q "^${PX}${PX}dev-" "$d/labels" 2>/dev/null || [ -z "$PX" ] || fail "#${d##*/} carries the prefix twice"; done
done
exit 0
