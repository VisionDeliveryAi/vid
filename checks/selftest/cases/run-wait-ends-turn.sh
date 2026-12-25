#!/bin/sh
# Purpose: selftest case — /vid run can be spoken to while it waits. A message from another session reaches a desktop conversation only
# once its turn has ended, so the run's wait goes in the background and the turn ends beside it. The run skill's text says so: the wait's
# step names run_in_background and the turn's end, and no sentence forbids a wait in the background or says a wait never ends the turn;
# `round.sh step` stays a command of the turn. Skips where skills/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files skills/vid-run/SKILL.md — the document it reads by name
set -eu
S=$(cd "$CHECKS/.." && pwd -P)/skills/vid-run/SKILL.md; [ -f "$S" ] || { echo 'needs skills/'; exit 77; }
fail() { echo "run-wait-ends-turn: $*" >&2; exit 1; }
! grep -q 'A wait never ends your turn' "$S" || fail 'a wait never ends the turn, so a message from another session is held until the run stops'
! grep -q 'round.sh wait` and `round.sh step` yourself, in the foreground' "$S" || fail 'the wait is told to run in the foreground'
w=$(grep -m 1 '^1\. .*round.sh wait' "$S" || true); [ -n "$w" ] || fail 'the loop has no first step that waits'
printf '%s\n' "$w" | grep -q 'run_in_background' || fail "the wait's step does not run it in the background"
grep -q 'round.sh step` .*in the foreground\|round.sh step` yourself, in the foreground' "$S" || fail 'the step is no longer a command of the turn'
printf '%s\n' "$w" | grep -qF 'round.sh wait --long' || fail "the wait in the background is not the long one, so quiet hours cost a turn each 9 minutes"
grep 'claude -p' "$S" | grep -q 'round.sh wait`, in the foreground' || fail 'a run nobody can write to is not told to keep its wait in the foreground: its turn would end with work left'
echo 'run-wait-ends-turn: ok'
