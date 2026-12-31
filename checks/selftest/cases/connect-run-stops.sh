#!/bin/sh
# Purpose: selftest case — the run's start keeps a stop the owner made (GM-4 F2; connect.sh start --run's run state). On the
# GitHub auto toy (fixtures/manual.sh): with RUN-STATE's `run: stopped owner asked to pause`, connect.sh start --run leaves that
# line as it was and records no `run state=active`; with `run: stopped owner asked to hold after stage 1` and stage 1's
# stage-closed line in .vid/tw/handed, the same; with that hold and no stage-closed line for its stage (the stage not closed
# yet), the start writes run: active and records `run state=active`. The question that is out, said in a conversation that ended,
# goes back first among those a wait still names, none twice at a second start. Each start still opens the run's stage. Each run's watcher is
# stopped after its end, and in the clean-up (FP-P2 CASE-1). Env: CHECKS.
# In GitHub auto a run state with no `stage:` line gets the stage in work, at any start: the lowest, or past each closed one; one that
# is there stays, and GitHub manual gets none.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d)
# FP-P2 CASE-1: the case stops its own watcher. wstop, at the project's top level: sh checks/observe.sh stop, the loop's processes (its own:
# the case started the loop) collected again and again from before the stop until the loop is gone, then each waited for (at most 30 s);
# rmall <dir>: the removal tried again, a second apart, until the folder is gone (at most 30 s)
kids() { ps -Ao pid=,ppid= | awk -v r="$1" '{ P[$1] = $2 } END { do { c = 0; for (p in P) if (!(p in K) && (P[p] == r || (P[p] in K))) { K[p] = 1; c = 1 } } while (c); for (p in K) print p }'; }
wstop() { _lp=$(sed -n 1p .vid/observer.pid 2>/dev/null || true); : > "$T/wk"
  if [ -n "$_lp" ] && kill -0 "$_lp" 2>/dev/null; then kids "$_lp" >> "$T/wk"
    ( _n=0; while kill -0 "$_lp" 2>/dev/null && [ "$_n" -lt 150 ]; do kids "$_lp" >> "$T/wk"; sleep 0.2; _n=$((_n + 1)); done ) & _cp=$!
    sh checks/observe.sh stop > /dev/null 2>&1 || :; wait "$_cp" 2>/dev/null || :
  else sh checks/observe.sh stop > /dev/null 2>&1 || :; fi
  _n=0; for _p in $(sort -u "$T/wk"); do while kill -0 "$_p" 2>/dev/null && [ "$_n" -lt 150 ]; do sleep 0.2; _n=$((_n + 1)); done; done; }
rmall() { _n=0; until rm -rf "$1" 2>/dev/null && [ ! -e "$1" ]; do _n=$((_n + 1)); [ "$_n" -lt 30 ] || return 1; sleep 1; done; }
trap 'if cd "$T/p" 2>/dev/null; then wstop; fi; cd /; rmall "$T"' EXIT
. "$CHECKS/selftest/fixtures/planner-toy.sh"; . "$CHECKS/selftest/fixtures/tickets.sh"; . "$CHECKS/selftest/fixtures/manual.sh"
fail() { echo "connect-run-stops: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
actives() { cat .vid/metrics-events 2>/dev/null | grep -c '^run state=active' || true; }
runs() { cat .vid/metrics-events 2>/dev/null | grep -c '^stage name=run state=start ' || true; }
start_run() { RC=0; VID_OBSERVE_INTERVAL=2 CLAUDE_CODE_SESSION_ID=sess-stop sh "$CHECKS/connect.sh" start --run > "$T/out" 2>&1 || RC=$?; }
end_run() { sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || { cat "$T/end" > "$T/out"; fail 'the end exited non-zero'; }; wstop; }
mn_project "$T/p"; gh repo create owner/vid-state --private > /dev/null
printf 'setup-answered key=github-mode value="auto" words="DevAgent works them" at=2026-11-03T10:00:00Z\n' >> .vid/plan/setup
check() { # <run line> <stage 1 closed: 1 or empty> <kept: 1 or empty> <what>
  printf 'mode: tickets\nplan: required\n%s\n' "$1" > .vid/RUN-STATE.md
  if [ -n "$2" ]; then printf 'stage-closed 1 | stand-in: RM at %s candidate 1 at=2026-11-03T11:00:00Z\n' "$AP" > .vid/tw/handed; else rm -f .vid/tw/handed; fi
  A=$(actives); S=$(runs); start_run; [ "$RC" = 0 ] || fail "$4: the run's start exited $RC"
  [ "$(runs)" = $((S + 1)) ] || fail "$4: the run's start did not open the run's stage"
  if [ -n "$3" ]; then
    grep -qx "$1" .vid/RUN-STATE.md || fail "$4: the run's start did not keep '$1' (RUN-STATE: $(grep '^run:' .vid/RUN-STATE.md))"
    ! grep -qx 'run: active' .vid/RUN-STATE.md || fail "$4: the run's start wrote run: active"
    [ "$(actives)" = "$A" ] || fail "$4: the run's start recorded run state=active"
  else
    grep -qx 'run: active' .vid/RUN-STATE.md || fail "$4: the run's start did not write run: active (RUN-STATE: $(grep '^run:' .vid/RUN-STATE.md))"
    [ "$(actives)" = $((A + 1)) ] || fail "$4: the run's start did not record run state=active once"
  fi
  end_run; }
check 'run: stopped owner asked to pause' '' 1 'a pause the owner asked for'
# from there "continue" goes on (PLANNER-BUGS-SPEC P3): the start holds the lock, then the run is active
start_run; [ "$RC" = 0 ] || fail 'the start at a pause'; grep -qx 'run: stopped owner asked to pause' .vid/RUN-STATE.md || fail 'the start ended the pause'; sh "$CHECKS/queue.sh" control continue 'go on' > "$T/out" 2>&1 || fail 'continue was refused after the start'
grep -qx 'run: active' .vid/RUN-STATE.md || fail 'continue left the run paused'; CLAUDE_CODE_SESSION_ID=sess-stop sh "$CHECKS/github.sh" lock-renew > "$T/out" 2>&1 || fail 'the lock is not held after the start and continue'; end_run
# a question said in the conversation before is said in this one, once, before those that wait their turn
QD=.vid/decide/queue; mkdir -p "$QD"; echo Q12 > "$QD/asking"; echo Q13 > "$QD/unsaid"
for i in first second; do start_run; [ "$RC" = 0 ] || fail "the $i start with a question out exited $RC"; end_run
  printf 'Q12\nQ13\n' | cmp -s - "$QD/unsaid" && [ "$(cat "$QD/asking")" = Q12 ] || { cat "$QD/unsaid" > "$T/out"; fail "after the $i start a wait would not name the question that is out, first and once"; }; done
rm -f "$QD/asking" "$QD/unsaid"; start_run; end_run; [ ! -e "$QD/unsaid" ] || fail 'with no question out the start wrote one to be said'
check 'run: stopped owner asked to hold after stage 1' 1 1 'a hold after stage 1, stage 1 closed'
check 'run: stopped owner asked to hold after stage 1' '' '' 'a hold after stage 1, stage 1 not closed'
# the stage in work: st <closed stages> <the line there, or empty> <the line after the start> <what>
st() { { printf 'mode: tickets\nplan: required\nrun: active\n'; [ -z "$2" ] || echo "stage: $2"; printf '\n## The plan\n'; } > .vid/RUN-STATE.md; : > .vid/tw/handed; for i in $1; do echo "stage-closed $i | stand-in: RM at $AP candidate 1 at=2026-11-03T11:00:00Z" >> .vid/tw/handed; done
  CLAUDE_CODE_SESSION_ID=sess-stop sh "$CHECKS/connect.sh" start > "$T/out" 2>&1 || fail "$4: the start was refused"; sed -n '/^## /q;s/^stage: //p' .vid/RUN-STATE.md > "$T/sg"; sh "$CHECKS/connect.sh" end > "$T/end" 2>&1 || { cat "$T/end" > "$T/out"; fail "$4: the end failed"; }
  [ "$(cat "$T/sg")" = "$3" ] || { cat .vid/RUN-STATE.md > "$T/out"; fail "$4: the stage is '$(cat "$T/sg")', not '$3'"; }; }
st '' '' 0 'no stage named, none closed'; [ "$(sed -n '/^run:/{n;p;}' .vid/RUN-STATE.md)" = 'stage: 0' ] || fail 'the stage is not named right after run:'
st '0 1' '' 2 'no stage named, two closed'; st '0 1 2' '' 2 'no stage named, every one closed'; st '0 1' 1 1 'a stage named'
printf 'setup-answered key=github-mode value="manual" words="by hand" at=2026-11-03T12:00:00Z\n' >> .vid/plan/setup; st '' '' '' 'GitHub manual'
echo 'connect-run-stops: ok'
