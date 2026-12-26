#!/bin/sh
# Purpose: selftest case — a run that died with no result is named (FP-P4 §5). In a work folder with three run folders, each made as run.sh's
# start of an older version made one (a pid and its start stamp, no copy of the record): one whose process lives, one whose process has ended with no `exit` file, and one ended with its
# `exit` and `result`. dm.sh list names the live one `run <folder>`, then the dead one `gone <folder>`, after the live ones, and the ended one
# not at all. run.sh wait on the gone folder says it is gone, with no result, exit 3, that its environment was not looked at, and writes those lines as the run's `result` and 3 as its
# `exit`: list then no longer names it, a second wait gives the same line from the record, and with the live run gone too list reads `none`.
# A run folder with no start stamp lists `run <folder>` while its pid lives, and `gone <folder>` once its pid is dead.
# The dev manager's step 2 waits on a helper's run still out and retires a gone one, routing it only by a record that names it.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/agents/dev-manager.md — the document it reads by name
set -eu
RT=$(cd "$CHECKS/.." && pwd -P); [ -d "$RT/devagent" ] || { echo 'needs devagent/'; exit 77; }
DM=$RT/devagent/dev-manager/dm.sh; RUN=$RT/devagent/test-manager/run.sh; DMA=$RT/devagent/agents/dev-manager.md
T=$(cd "$(mktemp -d)" && pwd -P); P1=''; trap '[ -z "$P1" ] || kill "$P1" 2>/dev/null || true; rm -rf "$T"' EXIT
fail() { echo "devagent-run-gone: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
W=$T/work; mkdir -p "$W/runs/a-live" "$W/runs/b-gone" "$W/runs/c-ended"; DM_WORK=$W; export DM_WORK
sleep 120 & P1=$!; echo "$P1" > "$W/runs/a-live/pid"; sh "$RUN" stamp "$P1" > "$W/runs/a-live/lstart"
sleep 120 & P2=$!; echo "$P2" > "$W/runs/b-gone/pid"; sh "$RUN" stamp "$P2" > "$W/runs/b-gone/lstart"; kill "$P2"; wait "$P2" 2>/dev/null || true
sh -c 'exit 0' & P3=$!; wait "$P3" || true; echo "$P3" > "$W/runs/c-ended/pid"; echo 0 > "$W/runs/c-ended/exit"; echo 'pushed vid-results/red-1-1' > "$W/runs/c-ended/result"
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed'
[ "$(grep -v '^loop: ' "$T/out")" = "run $W/runs/a-live
gone $W/runs/b-gone" ] || fail 'list did not name the live run, then the gone one, and nothing of the ended one'
RC=0; sh "$RUN" wait "$W/runs/b-gone" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] && grep -qx "stopped: the run at $W/runs/b-gone is gone, with no result" "$T/out" || fail "wait on the gone run ($RC)"
[ "$(cat "$W/runs/b-gone/exit")" = 3 ] && [ "$(cat "$W/runs/b-gone/result")" = "stopped: the run at $W/runs/b-gone is gone, with no result
its environment was not looked at: the run is an older version's, with no record of its own" ] || fail 'wait did not retire the gone run: no exit 3 and result'
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed after the wait'; [ "$(grep -v '^loop: ' "$T/out")" = "run $W/runs/a-live" ] || fail 'list still names the retired run'
RC=0; sh "$RUN" wait "$W/runs/b-gone" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] && grep -qx "stopped: the run at $W/runs/b-gone is gone, with no result" "$T/out" || fail "a second wait on the retired run ($RC)"
kill "$P1"; wait "$P1" 2>/dev/null || true; P1=''; rm -rf "$W/runs/a-live"
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed with nothing'; [ "$(grep -v '^loop: ' "$T/out")" = none ] || fail 'list did not read none with nothing left'
# a run with no start stamp: its live pid alone makes it `run`; with the pid dead it is `gone`
mkdir "$W/runs/d-nostamp"; sleep 120 & P1=$!; echo "$P1" > "$W/runs/d-nostamp/pid"
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed on the unstamped run'; [ "$(grep -v '^loop: ' "$T/out")" = "run $W/runs/d-nostamp" ] || fail 'a live run with no start stamp is not listed run'
kill "$P1"; wait "$P1" 2>/dev/null || true; P1=''
sh "$DM" list > "$T/out" 2>&1 || fail 'list failed on the dead unstamped run'; [ "$(grep -v '^loop: ' "$T/out")" = "gone $W/runs/d-nostamp" ] || fail 'a dead run with no start stamp is not listed gone'
# the dev manager's step 2
S=$(awk '/^## A pass/ { on = 1; next } on && /^## / { exit } on' "$DMA" | tr '\n' ' ' | tr -s ' ')
for w in 'A hand-back that says its run is still out is waited on with `sh run.sh wait <its folder>` until that run ends' 'the helper'"'"'s step goes on from its result' \
  'A `gone <folder>` line of `list`: `sh run.sh wait <folder>` once' 'the run is retired, and a line goes in `dm-report.txt`' \
  "a close chunk's \`run <chunk> <folder>\`" 'by its lost route' 'A run no record names is noted alone: nothing is redone and nothing is counted'; do
  printf '%s' "$S" | grep -qF -- "$w" || fail "a pass lacks: $w"; done
echo 'devagent-run-gone: ok'
