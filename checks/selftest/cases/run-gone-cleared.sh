#!/bin/sh
# Purpose: selftest case — a run that was killed outright leaves nothing running (devagent/test-manager/run.sh): the wait or the stop that finds it gone
# clears it from its own copy of the record, then gives it its end. On the fixture project, with a stop: that counts its calls. A run killed with its
# tests at work: wait ends the tests, runs stop: once, says so, and exits 3, though the record is gone; two callers at once clear it once. One killed
# while its start: was still at work: the start: is ended first, and never brings the product up after the stop. A group whose number another process
# has since is not signalled. A clearing whose holder died is taken over. A stop: that fails, or is empty, is told as a failed one and holds later runs. run.sh stop
# does the same as wait, and so DevAgent's own stop, for every run with no end. A run that had begun no environment runs no stop:. Two runs' ids are
# digits after `run`, and differ. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh, devagent/dev-manager/dm.sh — the scripts it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); R=$RT/devagent/test-manager/run.sh; DM=$RT/devagent/dev-manager/dm.sh; T=$(cd "$(mktemp -d)" && pwd -P); Z=''
# what the case started is stopped by its recorded id alone
trap 'for p in $Z $(cat "$T"/work/runs/*/pid "$T"/product.pid "$T"/tests.pid "$T"/start.pid 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/envs; HOME=$T/home; mkdir "$HOME"; export DEVAGENT_ENVIRONMENTS HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"
fail() { echo "run-gone-cleared: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
sp_project; cd "$T"; S=$T/work/s.txt; H=$(printf %.12s "$SP_C"); W=$T/work
until_() { i=0; until eval "$2"; do i=$((i + 1)); [ "$i" -le "$1" ] || fail "$3"; sleep 1; done; }
live() { kill -0 "$1" 2>/dev/null; }
rec() { sed -e "s|^run: .*|run: echo \$\$ > '$T/tests.pid'; exec sleep 300|" -e "s|^stop: |stop: echo \"\$RUN_ID \$ENGINE\" >> '$T/stops'; |" "$W/dev-setup.txt" > "$S"; rm -f "$T/stops" "$T/product.pid" "$T/tests.pid"; }
# killed <ask>: a run with its product and tests up, killed outright, its record gone too
killed() { rec; D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "$1" --select ROW-001 --engines "${2:-alpha}"); until_ 60 '[ -s "$T/tests.pid" ] && [ -s "$T/product.pid" ]' 'the run did not come up'
  Q=$(cat tests.pid); P=$(cat product.pid); Z="$Z $P $Q"; rm -f "$S"; kill -9 "$(cat "$D/pid")"; }
down_() { ! live "$P" || fail "$1: the product is still up"; ! live "$Q" || fail "$1: the tests still run"; [ "$(wc -l < "$T/stops" | tr -d ' ')" = 1 ] || fail "$1: stop: ran $(wc -l < "$T/stops") times"; }
# wait, by two at once
killed "pr-1-$H"; sh "$R" wait "$D" > "$T/o2" 2>&1 & W2=$!; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?; wait "$W2" || true
[ "$RC" = 3 ] || fail "wait on the killed run ($RC)"; down_ 'wait'; I1=$(cut -d' ' -f1 stops)
for l in "stopped: the run at $D is gone, with no result" 'its environment was taken down' 'leftovers: none'; do grep -qxF "$l" out && grep -qxF "$l" o2 || fail "the killed run's result lacks: $l"; done
printf '%s\n' "$I1" | grep -Eqx 'run[0-9]+' && [ "$I1" = "$(sed -n 1p "$D/id")" ] && grep -q ' alpha$' stops || fail "the id, or the engine, stop: saw: $(cat stops)"
[ "$(cat "$D/exit")" = 3 ] && [ ! -d "$D/clearing" ] || fail 'the cleared run has no exit, or is held still'
# run.sh stop: the same, in place of refusing; a number another process has since is left alone; a clearer that died is taken over from
killed "pr-2-$H" beta; perl -e 'use POSIX (); POSIX::setsid(); exec @ARGV' sleep 300 & X=$!; Z="$Z $X"; echo "$X" >> "$D/groups"; echo 'another start' > "$D/g.$X"
sh -c 'exit 0' & p=$!; wait "$p"; mkdir "$D/clearing"; echo "$p" > "$D/clearing/pid"; echo 'a start' > "$D/clearing/at"
RC=0; sh "$R" stop "$D" > out 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx 'its environment was taken down' out || fail "stop on the killed run ($RC)"; down_ 'stop'
live "$X" || fail "a group that is another's was signalled"; kill "$X"; I2=$(cut -d' ' -f1 stops); [ "$I2" != "$I1" ] && grep -q ' beta$' stops || fail "the second run's id or engine: $(cat stops)"
# a start: that outlived its run
rec; sed "s|^start: .*|start: echo \$\$ > '$T/start.pid'; sleep 14; sleep 300 \& echo \$! > '$T/product.pid'|" "$S" > "$S.t"; mv "$S.t" "$S"
D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "pr-3-$H" --select ROW-001 --engines alpha); until_ 60 '[ -s "$T/start.pid" ]' 'the start: did not begin'; q=$(cat start.pid); Z="$Z $q"
kill -9 "$(cat "$D/pid")"; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?; [ "$RC" = 3 ] && ! live "$q" || fail 'the start: that outlived the run was not ended'
[ -f stops ] || fail 'the run killed while it started: no stop:'; sleep 14; [ ! -f product.pid ] || fail 'the product came up after the stop'
# a stop: that fails while it is cleared, and an empty one
killed "pr-4-$H"; sed 's/^stop: .*/stop: exit 9/' "$D/setup.txt" > x; cp x "$D/setup.txt"; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?
[ "$RC" = 3 ] && grep -q '^stopped: stop: failed, exit 9; the environment is kept' out && [ -f work/stop-failed ] && ! grep -q 'was taken down' out || fail "a failed stop: of a cleared run ($RC)"; kill "$P" 2>/dev/null || true; rm -f work/stop-failed
killed "pr-5-$H"; sed 's/^stop: .*/stop:/' "$D/setup.txt" > x; cp x "$D/setup.txt"; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?
grep -q '^stopped: stop: failed, it is empty' out && [ -f work/stop-failed ] || fail "an empty stop: of a cleared run ($RC)"; kill "$P" 2>/dev/null || true; rm -f work/stop-failed
# one that had begun no environment
rec; echo 'max-environments: 1' >> "$S"; sleep 300 & X=$!; Z="$Z $X"; mkdir -p f; echo "$X" > f/pid; sh "$R" stamp "$X" > f/lstart; sh "$R" slot take "$S" held run "$T/f"
D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "pr-6-$H" --select ROW-001 --engines alpha); until_ 60 'grep -q "^waiting for a test environment" "$D/log" 2>/dev/null' 'the run did not wait for an environment'
kill -9 "$(cat "$D/pid")"; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?; [ "$RC" = 3 ] && [ ! -f stops ] && ! grep -q 'taken down' out && grep -qx 'leftovers: none' out || fail "a run killed before its environment ($RC)"; kill "$X"
# DevAgent's own stop
{ git init -q --bare "$T/code.git"; git -C "$T/code.git" symbolic-ref HEAD refs/heads/main; git init -q "$T/s"; sp_git -C "$T/s" commit -q --allow-empty -m base; git -C "$T/s" push -q "$T/code.git" HEAD:refs/heads/main; }
gh_fake; mkdir -p "$W/tickets"; DM_WORK=$W; DM_TICK=1; export DM_WORK DM_TICK; printf '#!/bin/sh\nexit 0\n' > "$T/bin/claude"; chmod +x "$T/bin/claude"
printf 'repo: owner/code\nlabels-prefix: \nwork: %s\ntime-limit: 120\nagent-time-limit: 600\nagent-turn-limit: 40\n' "$W" > "$W/note.txt"
killed "pr-7-$H"; echo 'enough' > "$W/dm-stop"; sh "$DM" loop "$W/note.txt" > out 2>&1 || true
grep -q 'the loop stopped: the stop file' "$W/dm-report.txt" || fail 'the loop did not stop'; down_ "DevAgent's stop"; [ "$(cat "$D/exit" 2>/dev/null)" = 3 ] || fail "DevAgent's stop gave the killed run no end"
echo 'run-gone-cleared: ok'
