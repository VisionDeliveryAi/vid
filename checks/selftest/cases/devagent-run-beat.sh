#!/bin/sh
# Purpose: selftest case — a run whose process this side cannot see is alive while its own beat is fresh (a run in another pid space, as one
# in WSL read from Git Bash). Run folders are planted as run.sh's start makes one: a pid that `kill -0` cannot see (a process that has ended),
# a start stamp, run.txt, and a beat, the current time in seconds. With the beat fresh: dm.sh list names it `run`, never `gone`; dm.sh live
# lists it going and appends no `gone` line to runs.txt; run.sh wait does not retire it, and returns the result the run writes later; its
# test environment's slot stays taken; run.sh stop refuses it, and a live process whose start stamp is not the folder's, with a fresh beat,
# is refused and not signalled. With the beat 120 seconds old, or with none, the run is gone: listed gone, retired by wait (3), appended
# `gone`, its slot free. A real run of the fixture project writes its beat before start returns and keeps it under 10 seconds old until it
# ends; a run whose process is killed leaves no beat that keeps it alive. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/dev-manager/dm.sh — the script it runs by name
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); DM=$RT/devagent/dev-manager/dm.sh; RUN=$RT/devagent/test-manager/run.sh
T=$(cd "$(mktemp -d)" && pwd -P); PS=''
# what the case started is stopped by its recorded pid alone
trap 'for p in $PS $(cat "$T/product.pid" 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; for g in $(cat "$T"/work/runs/*/groups 2>/dev/null || true); do kill -- "-$g" 2>/dev/null || true; done; rm -rf "$T"' EXIT
mkdir "$T/home" "$T/env"; HOME=$T/home; DEVAGENT_ENVIRONMENTS=$T/env; export HOME DEVAGENT_ENVIRONMENTS
fail() { echo "devagent-run-beat: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
TAB=$(printf '\t')
W=$T/work; mkdir -p "$W/runs"; DM_WORK=$W; export DM_WORK
printf 'agents: conversation\n' > "$W/dm-note.txt"; printf 'max-environments: 1\n' > "$T/rec"
# dead: a pid that kill -0 cannot see
dead() { sh -c 'exit 0' & q=$!; wait "$q" || true; echo "$q"; }
# plant <name> <beat, or none>: a run folder as start makes one, its process not seen here
plant() { d=$W/runs/$1; mkdir -p "$d"; dead > "$d/pid"; echo 'Mon Dec  7 10:00:00 2026' > "$d/lstart"; printf 'ask req-%s-p1c1\nstarted 2026-12-07T10:00:00Z\n' "$1" > "$d/run.txt"
  [ "$2" = none ] || echo "$2" > "$d/beat"; }
# a writer that keeps a folder's beat fresh, as the run's own would
keep() { ( while :; do date +%s > "$1/beat.t" && mv -f "$1/beat.t" "$1/beat"; sleep 2; done ) > /dev/null 2>&1 & PS="$PS $!"; }
lst() { sh "$DM" list 2>&1 | grep -v '^loop: ' || true; }
# fresh: alive whatever kill -0 says
plant hid "$(date +%s)"; keep "$W/runs/hid"
[ "$(lst)" = "run $W/runs/hid" ] || fail "a run whose pid is not seen and whose beat is fresh is not listed run: $(lst)"
sh "$DM" live > "$T/out" 2>&1 || fail 'dm.sh live'
grep -q "^run${TAB}hid${TAB}" "$W/live.txt" || fail "a run with a fresh beat is not listed going: $(cat "$W/live.txt")"
! grep -q "^hid$TAB" "$W/runs.txt" 2>/dev/null || fail "a run with a fresh beat was written in runs.txt: $(cat "$W/runs.txt")"
RC=0; sh "$RUN" slot take "$T/rec" s-hid run "$W/runs/hid" || RC=$?; [ "$RC" = 0 ] || fail "the slot of the run with a fresh beat ($RC)"
mkdir -p "$W/runs/other"; RC=0; sh "$RUN" slot take "$T/rec" s-other run "$W/runs/other" || RC=$?; [ "$RC" = 1 ] || fail "a run with a fresh beat lost its slot to another ($RC)"
# wait: not retired; the result the run writes later is what wait returns
sh "$RUN" wait "$W/runs/hid" > "$T/wait" 2>&1 & WP=$!; PS="$PS $WP"; sleep 5
[ ! -f "$W/runs/hid/exit" ] || fail "run.sh wait retired a run with a fresh beat: $(cat "$W/runs/hid/result" 2>/dev/null)"
echo 'pushed vid-results/req-hid-p1c1-1' > "$W/runs/hid/result"; echo 0 > "$W/runs/hid/exit"
RC=0; wait "$WP" || RC=$?; [ "$RC" = 0 ] && grep -qx 'pushed vid-results/req-hid-p1c1-1' "$T/wait" || fail "wait on a run with a fresh beat did not return its own result ($RC): $(cat "$T/wait")"
# stop: a beat permits no signal
plant hid2 "$(date +%s)"; RC=0; sh "$RUN" stop "$W/runs/hid2" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] && grep -q 'beat is fresh' "$T/out" || fail "run.sh stop of a run whose pid is not seen went on, or did not say its beat is fresh ($RC): $(cat "$T/out")"
mkdir -p "$W/runs/other2"; sleep 120 & q=$!; PS="$PS $q"; echo "$q" > "$W/runs/other2/pid"; echo 'Mon Dec  7 10:00:00 2026' > "$W/runs/other2/lstart"; date +%s > "$W/runs/other2/beat"
RC=0; sh "$RUN" stop "$W/runs/other2" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 1 ] || fail "run.sh stop signalled a pid whose start is not the folder's, on a fresh beat ($RC)"
sleep 1; kill -0 "$q" 2>/dev/null || fail 'the process whose start is not the folder'"'"'s was signalled'
kill "$q"; wait "$q" 2>/dev/null || true; rm -rf "$W/runs/hid" "$W/runs/hid2" "$W/runs/other" "$W/runs/other2" "$T/env"/*
# stale and absent: gone
plant old $(($(date +%s) - 120)); plant nob none
[ "$(lst)" = "gone $W/runs/nob
gone $W/runs/old" ] || fail "a run with a stale beat or none, its pid not seen, is not listed gone: $(lst)"
RC=0; sh "$RUN" slot take "$T/rec" s-old run "$W/runs/old" || RC=$?; [ "$RC" = 0 ] || fail "a slot for the stale run ($RC)"
mkdir -p "$W/runs/other"; RC=0; sh "$RUN" slot take "$T/rec" s-other run "$W/runs/other" || RC=$?; [ "$RC" = 0 ] || fail "a run with a stale beat kept its slot ($RC)"
sh "$DM" live > "$T/out" 2>&1 || fail 'dm.sh live'
grep -q "^old${TAB}req-old-p1c1${TAB}-${TAB}.*${TAB}gone${TAB}-$" "$W/runs.txt" && grep -q "^nob${TAB}req-nob-p1c1${TAB}-${TAB}.*${TAB}gone${TAB}-$" "$W/runs.txt" || fail "a run with a stale beat or none was not appended gone: $(cat "$W/runs.txt" 2>/dev/null)"
RC=0; sh "$RUN" wait "$W/runs/old" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] && [ "$(cat "$W/runs/old/exit")" = 3 ] || fail "wait did not retire a run with a stale beat ($RC)"
# a real run's beat, on the fixture project: written before start returns, under 10 seconds old to its end
. "$CHECKS/selftest/fixtures/devagent-project.sh"; sp_project; S=$T/work/dev-setup.txt; H=$(printf %s "$SP_C" | cut -c1-12)
age() { echo $(($(date +%s) - $(cat "$1/beat" 2>/dev/null || echo 0))); }
D=$(sh "$RUN" start --setup "$S" --ask "pr-1-$H" --commit "$SP_C" --select quiet --engines alpha); PS="$PS $(cat "$D/pid")"
[ -s "$D/beat" ] && [ "$(age "$D")" -le 2 ] || fail 'run.sh start returned before the run had a beat'
n=0; while [ "$n" -lt 12 ]; do a=$(age "$D"); grep -q '^ended ' "$D/run.txt" && break; [ "$a" -le 11 ] || fail "a running run's beat is $a seconds old"; sleep 2; n=$((n + 1)); done
grep -q '^ended ' "$D/run.txt" && fail 'the quiet run ended before its beat was read for 24 seconds'
sh "$RUN" stop "$D" > "$T/out" 2>&1 || fail 'the run could not be stopped'; RC=0; sh "$RUN" wait "$D" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 3 ] || fail "the stopped run ($RC)"
# a run whose process is killed: no beat keeps it alive
D=$(sh "$RUN" start --setup "$S" --ask "pr-2-$H" --commit "$SP_C" --select quiet --engines alpha); P=$(cat "$D/pid"); PS="$PS $P"; sleep 3; kill -9 "$P"
n=0; until sh "$DM" list 2>&1 | grep -qx "gone $D"; do n=$((n + 1)); [ "$n" -lt 15 ] || fail "a killed run was not gone 15 seconds later: $(lst)"; sleep 1; done
echo 'devagent-run-beat: ok'
