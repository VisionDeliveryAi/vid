#!/bin/sh
# Purpose: selftest case — EC-4.4 (ECOSYSTEM), develop: when every step left waits on the hub, the run stops. On the made-up hub
# (fixtures/eco-hub.sh), Shop in develop, its stage 1 needing `I-07 v2 published` (the hub holds v1 alone): `plan.sh start S01`
# is refused, `refused phase=admission by=outside … step=S01`, its words `I-07 v2 not published (hub <main12>)`, and S02 (stage 2)
# is refused for its stage, so nothing can start. A second start, the hub unchanged, is refused again (develop never goes on by
# itself). vid-develop, where skills/ sits beside checks/: `ecosystem.sh read` at the run's start and at each stage close, the
# stop `run: stopped outside-wait <id> v<n>` or `… outside-wait gate <system>/<id>` among its legal stops, the owner told, no
# going on by itself, and the owner's resume a run start that reads the hub again. Made-up data only. Env: CHECKS.
# selftest-reads: its fixture alone — copies checks/'s scripts into its scratch project
# selftest-reads: the files skills/vid-develop/SKILL.md — the skill text it reads by name
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T; export HOME
. "$CHECKS/selftest/fixtures/eco-hub.sh"
fail() { echo "eco-develop-wait: $*" >&2; sed 's/^/    /' "$T/out" >&2 2>/dev/null; exit 1; }
eco_world > "$T/out" 2>&1 || fail 'the scene is wrong: the made-up hub could not be made'
P=$CHECKS/plan.sh
cd "$T/shop"; eco_mode develop || fail 'the scene is wrong: no develop clone'
[ ! -f PLAN.md ] || eco_g rm -q PLAN.md   # develop keeps no ticket-mode PLAN.md: its plan is RUN-STATE's
sed 's|^outside: STAGE-1 needs I-07 v1 published — |outside: STAGE-1 needs I-07 v2 published — |' STAGES.md > "$T/s" && cat "$T/s" > STAGES.md
grep -q '^outside: STAGE-1 needs I-07 v2 published' STAGES.md || fail 'the scene is wrong: no v2 line'
awk '/^```vid-plan$/ { print; print "step S01 | name: place an order | modules: web orders | builds-on: - | rows: ROW-001 ROW-002"
  print "step S02 | name: the receipt | modules: web billing | builds-on: S01 | rows: ROW-003"; print "shared: tests/"; s = 1; next } s && /^```$/ { s = 0 } !s' .vid/RUN-STATE.md > "$T/rs" && cat "$T/rs" > .vid/RUN-STATE.md
eco_g commit -qam 'Shop: stage 1 waits on I-07 v2'
mkdir -p checks; cp "$CHECKS"/*.sh "$CHECKS/lawfiles" checks/ 2>/dev/null || true; echo 'checks/' >> .git/info/exclude   # the stage rule reads its scripts at the home
sh "$CHECKS/event.sh" "stage name=develop state=start session=t records=29"
sh "$P" change create 'two steps' --trigger initial --expect 'both build' > "$T/out" 2>&1 || fail 'the plan could not be recorded'
M=$(git -C "$T/hub-clone" rev-parse refs/heads/main | cut -c1-12)
sh "$CHECKS/ecosystem.sh" status S01 > "$T/out" 2>&1 || fail "develop's status of S01 failed with no PLAN.md"
[ "$(cat "$T/out")" = "unmet I-07 v2 not published (hub $M)" ] || fail "develop's status of S01 does not say I-07 v2 not published (hub $M)"
# a rows: range, as plan.sh's own parser expands it
cp .vid/RUN-STATE.md "$T/rs1"; sed 's/| rows: ROW-001 ROW-002$/| rows: ROW-001..ROW-002/' "$T/rs1" > .vid/RUN-STATE.md
grep -q '| rows: ROW-001\.\.ROW-002$' .vid/RUN-STATE.md || fail 'the scene is wrong: S01'"'"'s rows are not a range'
sh "$CHECKS/ecosystem.sh" status S01 > "$T/out" 2>&1 || fail "develop's status of S01 failed with its rows a range ROW-001..ROW-002"
[ "$(cat "$T/out")" = "unmet I-07 v2 not published (hub $M)" ] || fail "develop's status of S01, its rows a range, does not say I-07 v2 not published (hub $M)"
cp "$T/rs1" .vid/RUN-STATE.md
st() { RC=0; sh "$P" start "$1" > "$T/out" 2>&1 || RC=$?; }
st S01; [ "$RC" != 0 ] || fail 'develop admitted S01 while stage 1 needs I-07 v2, which the hub has not published'
grep -qF "I-07 v2 not published (hub $M)" "$T/out" || fail "the refusal does not say I-07 v2 not published (hub $M)"
grep -q '^refused phase=admission by=outside .* step=S01 ' .vid/metrics-events || fail 'no refused phase=admission by=outside … step=S01 event'
st S02; [ "$RC" != 0 ] || fail 'S02, of stage 2, was admitted'
# the hub unchanged: refused again, nothing started
st S01; [ "$RC" != 0 ] || fail 'a second start went on past the hold with the hub unchanged'
[ "$(grep -c '^refused phase=admission by=outside .* step=S01 ' .vid/metrics-events)" = 2 ] || fail 'the second refusal is not recorded by=outside'
! grep -q '^step-start ' .vid/metrics-events || fail 'a step started while every step waits'
# vid-develop's words
S=$CHECKS/../skills/vid-develop/SKILL.md
[ -f "$S" ] || exit 0   # the project layout: skills/ is not beside checks/
for w in 'sh checks/ecosystem.sh read' 'run: stopped outside-wait <id> v<n>' 'run: stopped outside-wait gate <system>/<id>' 'does not go on by itself'; do
  grep -qF -- "$w" "$S" || fail "vid-develop does not say: $w"; done
awk '/^\*\*The four legal stops/ { f = 1 } f && /outside-wait/ { o = 1 } f && /^The owner.s controls/ { exit } END { exit !o }' "$S" || fail 'vid-develop does not name outside-wait among its legal stops'
grep -A6 -F 'outside-wait' "$S" | grep -qi 'run start' || fail "vid-develop does not make the owner's resume a run start"
exit 0
