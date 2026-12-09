#!/bin/sh
# Purpose: selftest case — the step board says who holds a step and why a step waits. On TW's toy in GitHub auto, S01 closed, S02
# building with DevAgent "Ada Lane" its lane's holder (.vid/decide/step-holders), S03 (on S01 alone) read for its readiness with a
# finding asked of the owner, S04 on S02 and S03, S05 on S02: `next-page.sh board` keeps each step line's leading fields and state
# words and adds at its end `devagent: <name>` and `waits: <why>`: S02 names Ada Lane; S03 waits on an owner's answer (no question
# text, no question number); S04 waits after S02 S03, S05 after S02. The owner answers: S03 has a finding to settle; settled, S03 is
# waiting to start. S02 closed: S04 waits after S03 alone (never a closed step), S05's readiness is to read, though S05 was started once and withdrawn. The console's file
# (`next-page.sh console`) gives each step its group (done, ongoing, not started), its DevAgent and its wait, the same as the board.
# In GitHub manual no step shows a readiness reason. On watch-cards' fixture, the engineers' console (`watch.sh refresh`) lists a
# step's wait in its next list as the board line gives it. Needs jq (skips without it). Env: CHECKS.
# selftest-reads: its fixtures alone — TW's toy and watch-cards' fixture, built in a scratch folder
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
command -v jq > /dev/null 2>&1 || { echo 'board-groups: needs jq'; exit 77; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"
fail() { echo "board-groups: $*" >&2; [ ! -f "$T/out" ] || sed -n 1,30p "$T/out" >&2; exit 1; }
tw_toy "$T/toy"; NP=$CHECKS/next-page.sh
mode() { printf 'setup-answered key=github-mode value="%s" words="the toy, %s" at=2026-12-01T09:00:00Z\n' "$1" "$1" >> .vid/plan/setup; }
mode auto
tw_skel || fail 'the skeleton round failed'
tw_start S02 || fail 'S02 was refused'; tw_post step S02 || fail "S02's ticket was refused"
printf 'devagent: Ada Lane | lanes: devagent | engineer: ada-eng\n' >> .vid/tw/settings
mkdir -p .vid/decide; printf 'S02\tdevagent\tada-lane\n' > .vid/decide/step-holders
# S03's readiness: read, its seam finding settled, its product number asked of the owner
rdy() { RC=0; sh "$CHECKS/plan.sh" ready "$@" > "$T/out" 2>&1 || RC=$?; }
printf 'number ROW-007 | product | how long the unsubscribe page keeps the address\nmodules | web mail\n' > "$T/r1"
rdy S03 read "$T/r1"; [ "$RC" = 0 ] || fail "S03's read exited $RC"
for k in $(awk '$1 == "finding" && $2 == "S03" && $4 != "number" { print $3 }' .vid/plan/ready); do rdy S03 settle "$k" none 'the self-test toy'; [ "$RC" = 0 ] || fail "finding $k was not settled"; done
mkdir -p .vid/decide/queue; printf '1\t2026-12-01T00:00:00Z\tROW-007\tHow long does the unsubscribe page keep the address?\n' > .vid/decide/queue/own
rdy S03 settle 1 question own:1 'asked of the owner'; [ "$RC" = 0 ] || fail "the question settlement exited $RC"
rdy S03; [ "$(cat "$T/out")" = 'waiting 1 own:1' ] || fail "S03's readiness is not waiting on the owner alone: $(cat "$T/out")"
bd() { RC=0; sh "$NP" board > "$T/b" 2> "$T/out" || RC=$?; [ "$RC" = 0 ] || fail "board exited $RC"; }
line() { grep "^step: $1 | " "$T/b" || fail "the board has no step line for $1"; }
is() { l=$(line "$1"); case $l in *"$2") ;; *) fail "$1's line does not end '$2': $l" ;; esac; }
bd
is S01 '| closed | #1 | #- | devagent: - | waits: -'
is S02 '| building | #2 | #- | devagent: Ada Lane | waits: -'
is S03 "| after | #- | #- | devagent: - | waits: waiting on an owner's answer"
is S04 '| after | #- | #- | devagent: - | waits: after S02 S03'
is S05 '| after | #- | #- | devagent: - | waits: after S02'
line S01 | grep -q '^step: S01 | stage 0 | save a search and read the first digest | modules: web digest | builds-on: - | wave 1 | closed | ' || fail "S01's leading fields changed: $(line S01)"
! grep '^step: ' "$T/b" | grep -E 'own:|How long|Q[0-9]' >&2 || fail 'a step line names the question'
# the console's file: groups, DevAgent and wait
sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'
cj() { sh "$NP" console > "$T/out" 2>&1 || fail 'the console was not written'; }
st() { jq -r --arg s "$1" '.board.stages[].waves[].steps[] | select(.id == $s) | [.group, .devagent, .waits, .after] | join("|")' .vid/face/console.json; }
cj
[ "$(st S01)" = 'done|||' ] || fail "S01 in the console: $(st S01)"
[ "$(st S02)" = 'ongoing|Ada Lane||' ] || fail "S02 in the console: $(st S02)"
[ "$(st S03)" = "not started||waiting on an owner's answer|" ] || fail "S03 in the console: $(st S03)"
[ "$(st S04)" = 'not started||after S02 S03|S02 S03' ] || fail "S04 in the console: $(st S04)"
# the owner answers: a finding to settle; settled: waiting to start
printf '2026-12-01T01:00:00Z\town:1\ta day\towner\t-\n' >> .vid/decide/queue/answers
bd; is S03 '| after | #- | #- | devagent: - | waits: a readiness finding to settle'
rdy S03 settle 1 none 'a day, as the owner answered'; [ "$RC" = 0 ] || fail 'the answered finding was not settled'
rdy S03; [ "$(cat "$T/out")" = 'ready S03' ] || fail "S03 is not ready: $(cat "$T/out")"
bd; is S03 '| after | #- | #- | devagent: - | waits: waiting to start'
# S02 closed: only the open builds-on step is named; S05's readiness, never read (S05 started once and withdrawn: still not started)
tw_closed S02; tw_close 2; printf 'step-start at=2026-12-01T02:00:00Z step=S05\n' >> .vid/metrics-events
bd; is S02 '| closed | #2 | #- | devagent: - | waits: -'
is S04 '| after | #- | #- | devagent: - | waits: after S03'
is S05 '| after | #- | #- | devagent: - | waits: the readiness to read'
cj; [ "$(st S02)" = 'done|||' ] && [ "$(st S05)" = 'not started||the readiness to read|' ] || fail "the console after S02 closed: $(st S02); $(st S05)"
# GitHub manual: no readiness reason
mode manual; git rev-parse HEAD > .vid/tw/applied; bd; is S05 '| after | #- | #- | devagent: - | waits: waiting to start'
! grep '^step: ' "$T/b" | grep -q 'readiness' || fail 'a step shows a readiness reason in GitHub manual'
# the engineers' console, through the same parse (watch-cards' fixture): its next list gives a step's wait as its board line says it
( T=$T/wp; mkdir -p "$T"; HOME=$T/home; mkdir -p "$HOME"; export HOME; . "$CHECKS/selftest/fixtures/watch-project.sh"; wp_build
  sed 's/^\(step: S1\.3 .*| after | #- | #-\)$/\1 | devagent: - | waits: waiting on an owner'"'"'s answer/' "$T/gh/issues/2/body" > "$T/b2" && cp "$T/b2" "$T/gh/issues/2/body"
  grep -q "^step: S1.3 .*waits: waiting on an owner's answer$" "$T/gh/issues/2/body" || exit 2
  ( cd "$T/w" && FAKE_GH_LOGIN=ana-eng sh "$CHECKS/watch.sh" refresh ) > "$T/out" 2>&1 < /dev/null || { cat "$T/out" >&2; exit 1; }
  jq -r '.next[]' "$T/w/.vid-watch/console.json" | grep -qx "S1.3 waiting on an owner's answer" ) || fail "the engineers' console's next list does not give S1.3's wait as its board line says it"
exit 0
