#!/bin/sh
# Purpose: selftest case — lane names never change (PD §9.1, F9): <team> and <team>-1 are one lane wherever a lane is read, on the writer's
# toy and the fake gh in GitHub auto. A plan whose steps say `lane: devagent`, then the team devagent grows to two: planner.sh check raises
# no lane flag and next.sh triggers no lane-gone; the other way, steps saying `lane: devagent-1` with a team of one, the same; and the
# registry may name either form (planner.sh setup devagent). A lane no team gives still raises lane-gone. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "lane-alias: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
tw_toy "$T/toy"; GS=$CHECKS/github.sh
sh "$GS" spec-setup > "$T/out" 2>&1 && sh "$GS" tw-sync >> "$T/out" 2>&1 && tw_start S01 && tw_post skeleton || fail "the skeleton's ticket could not be published"
sh "$GS" lock-take t > "$T/out" 2>&1 || fail 'no lock'
sed 's/^run:.*/run: active/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md
sh "$CHECKS/round.sh" step > "$T/out" 2>&1 || fail 'the step failed'
grep -q '^step S0[0-9] .*| lane: devagent\( \||$\)' .vid/RUN-STATE.md || fail 'the toy plan names no lane devagent'
team() { { grep -v '^team:' .vid/tw/settings || true; printf 'team: devagent | the whole product | core | %s\n' "$1"; } > "$T/st"; cat "$T/st" > .vid/tw/settings; }
look() { sh "$CHECKS/planner.sh" check > "$T/chk" 2>&1 || :; RC=0; sh "$CHECKS/next.sh" triggers > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "next.sh triggers exited $RC"; }
TB=$(printf '\t')
# the team grows from one to two: the steps' lane devagent is devagent-1
team 2; look
! grep -q '^lane ' "$T/chk" || fail "the planner flags a lane once the team grew: $(grep '^lane ' "$T/chk" | head -n 1)"
! grep -q "^trigger${TB}critical${TB}lane-gone${TB}" "$T/out" || fail "lane-gone once the team grew: $(grep lane-gone "$T/out" | head -n 1)"
# the other way: steps saying devagent-1 with a team of one
sed -E 's/(\| lane: )devagent( \||$)/\1devagent-1\2/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md; grep -q '| lane: devagent-1' .vid/RUN-STATE.md || fail 'the plan change was not made'
team 1; look
! grep -q '^lane ' "$T/chk" || fail "the planner flags devagent-1 for a team of one: $(grep '^lane ' "$T/chk" | head -n 1)"
! grep -q "^trigger${TB}critical${TB}lane-gone${TB}" "$T/out" || fail "lane-gone for devagent-1 with a team of one: $(grep lane-gone "$T/out" | head -n 1)"
# a lane no team gives is still gone
sed 's/^\(step S05 .*| lane: \)devagent-1/\1another-team/' .vid/RUN-STATE.md > "$T/rs"; cat "$T/rs" > .vid/RUN-STATE.md
look; grep -q "^trigger${TB}critical${TB}lane-gone${TB}S05${TB}" "$T/out" || fail 'a lane no team gives raised no lane-gone'
grep -q '^lane S05 ' "$T/chk" || fail 'the planner does not flag a lane no team gives'
# the registry names either form
mkdir -p .vid/plan; sh "$CHECKS/planner.sh" setup devagent 'toy a | lanes: devagent-1 | stage | engineer: eng-one' --words 'one DevAgent' > "$T/out" 2>&1 || fail 'the registry may not name devagent-1 for a team of one'
team 2; sh "$CHECKS/planner.sh" setup devagent 'toy a | lanes: devagent | stage | engineer: eng-one
toy b | lanes: devagent-2 | engineer: eng-two' --words 'two DevAgents' > "$T/out" 2>&1 || fail 'the registry may not name devagent for a team of two'
echo 'lane-alias: ok'
