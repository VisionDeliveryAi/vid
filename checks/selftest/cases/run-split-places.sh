#!/bin/sh
# Purpose: selftest case — the places a run over several test environments takes on the machine (devagent/test-manager/run.sh), on the fixture project with
# split: files. With one place it goes in one environment; a place that frees later is used. Another work folder that asked in the past 12 hours keeps
# the last place free, and the result says so; one that asked before, or whose folder is gone, does not; one that waits is served before a helper takes a second unit. Too little memory: no helper. A
# helper killed in the middle, or whose environment does not start: its environment is taken down, its unit runs again in the run, no helper takes another, the result says so and the
# report is whole. A helper's failed stop: ends the run, nothing pushed. A stop, and a run killed outright with its helpers up: no product, no tests and no
# place of any of them is left. dm.sh list names each helper a run. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh, devagent/dev-manager/dm.sh — the scripts it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); R=$RT/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); Z=''
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $Z $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
# as a case run by hand, with no places folder given: the fixture gives one, $T/slots, and the home folder stays empty
unset DEVAGENT_ENVIRONMENTS; HOME=$T/home; mkdir "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-split-places: $*" >&2; cat "$T/out" "$T/ran" "$T/envs" "$D"/log >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/split.txt; O="git -C $T/origin.git"; H=$(printf %.12s "$SP_C"); Q='ROW-021|ROW-022|ROW-023'; D=''; K=0
sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=500 ROW-023-one=400
until_() { i=0; until eval "$2"; do i=$((i + 1)); [ "$i" -le "$1" ] || fail "$3"; sleep 1; done; }
ids() { grep '^up ' envs 2>/dev/null | cut -d' ' -f2 | sort -u | wc -l | tr -d ' '; }
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
holder() { mkdir -p "$1"; sleep 600 & p=$!; Z="$Z $p"; echo "$p" > "$1/pid"; sh "$R" stamp "$p" > "$1/lstart"; }
go() { K=$((K + 1)); I=pr-$K-$H; rm -f ran envs free; D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "$I" --select "$Q" --engines alpha); }
end() { until_ "${1:-150}" '[ -f "$D/exit" ]' 'the run did not end'; cp "$D/result" out; RC=$(cat "$D/exit"); }
whole() { [ "$RC" = 0 ] && has "$I-1" && [ "$($O show "vid-results/$I-1:$I-1/cases-alpha.xml" | grep -c 'name="ROW-02[123]-[a-z]*" time="[0-9]*"/>')" = 4 ] || fail "$1: exit $RC, or the report is not whole"; }
calm() { [ -z "$(ls up | grep -v '\.was$' || true)" ] || fail "$1: a product is left up"; for g in $(awk '$5 == "start" { print $1 }' ran | sort -u); do ! grep -q . "up/$g" 2>/dev/null || fail "$1: $g"; done
  for f in slots/run-*; do [ -f "$f" ] || continue; x=$(sed -n 2p "$f"); [ -f "$x/exit" ] && [ ! -f "$x/kept" ] || fail "$1: $x holds a place"; done; }
# the case with the longest file holds its environment until `free` is there
echo 'i=0; until [ -f "$SP_T/free" ] || [ $i -ge 55 ]; do sleep 1; i=$((i + 1)); done' > do-ROW-021-one
cap() { grep -v -e '^max-environments:' -e '^free-memory:' -e '^measured:' "$S" > x; echo "max-environments: $1" >> x; cp x "$S"; }
# one place, taken by the run; one frees later. The holder is a run of this work folder
cap 2; holder "$T/work/runs/held"; sh "$R" slot take "$S" held run "$T/work/runs/held"; go; until_ 60 '[ "$(ids)" = 1 ]' 'the run did not come up'; sleep 14; [ "$(ids)" = 1 ] || fail 'a helper went over the limit of the machine'
kill "$p"; until_ 40 '[ "$(ids)" = 2 ]' 'a place that freed was not used'; : > free; end; whole 'a place freed later'; calm 'a place freed later'; rm -rf work/runs/held
sh "$RT/devagent/dev-manager/dm.sh" list > /dev/null 2>&1 || true
# another work folder asked: the last place stays free; 12 hours ago: it is taken
holder "$T/o/runs/x"; sh "$R" slot take "$S" other run "$T/o/runs/x"; sh "$R" slot free other "$T/o/runs/x"; go; until_ 60 '[ "$(ids)" = 1 ]' 'the run did not come up'; sleep 14; [ "$(ids)" = 1 ] || fail 'a helper took the last place, another work folder having asked'; : > free; end; whole 'the last place kept'
N='not spread: this run had one test environment and no second one of this machine: '; told() { [ "$(grep -c '^not spread: ' out)" = 1 ] && grep -qxF "$N$1" out && grep -qxF "$N$1" "$D/log" || fail "not told: $1"; }
told 'another project asked for one in the past 12 hours, so the last one is kept free'
# the mark of a work folder that is gone counts no more, and goes
mv o gone; go; until_ 60 '[ "$(ids)" = 2 ]' 'the mark of a folder that is gone keeps the last place'; [ "$(cat slots/.asked/*)" = "$T/work" ] || fail 'the mark of a folder that is gone is still there'; : > free; end; whole 'a folder gone'; ! grep -q '^not spread' out || fail 'a run that was spread says it was not'; mv gone o
sh "$R" slot take "$S" other run "$T/o/runs/x"; sh "$R" slot free other "$T/o/runs/x"
for f in slots/.asked/*; do [ "$(cat "$f")" != "$T/o" ] || touch -t 202601010000 "$f"; done; go; until_ 60 '[ "$(ids)" = 2 ]' 'a work folder that asked long ago keeps the last place'
# the waiter first: it asks while the helper is up, and has the place once that unit ends; the helper takes no other
echo 'i=0; until [ -f "$SP_T/next" ] || [ $i -ge 55 ]; do sleep 1; i=$((i + 1)); done' > do-ROW-022-one; : > free; end; go; until_ 60 '[ "$(ids)" = 2 ]' 'no helper'
got=''; i=0; until [ -n "$got" ]; do i=$((i + 1)); [ "$i" -le 40 ] || fail 'the one that waited was not served'; ! sh "$R" slot take "$S" other run "$T/o/runs/x" || got=1; [ "$i" != 2 ] || : > next; sleep 1; done
sleep 14; [ "$(grep -c '^up ' envs)" = 2 ] || fail 'a helper came up again before the one that waited had its place'; : > free; end; whole 'the waiter first'; calm 'the waiter first'; sh "$R" slot free other "$T/o/runs/x"; rm -rf slots/.asked do-ROW-022-one
# one that waits by a lower limit of its own, with places free by this run's: no helper before it is served
cap 6; sed 's/^max-environments: .*/max-environments: 2/' "$S" > low.txt; for x in h1 h2 w; do holder "$T/o/runs/$x"; [ "$x" = w ] || sh "$R" slot take "$S" "$x" run "$T/o/runs/$x"; done; ! sh "$R" slot take low.txt w run "$T/o/runs/w" || fail 'the scene: nobody waits'
go; until_ 60 '[ "$(ids)" = 1 ]' 'the run did not come up'; sleep 14; [ "$(ids)" = 1 ] || fail 'a helper went before one that waits'; kill "$p"; until_ 40 '[ "$(ids)" -ge 2 ]' 'no helper once nobody waits'; : > free; end; whole 'a lower limit'; calm 'a lower limit'; for x in h1 h2; do kill "$(cat "$T/o/runs/$x/pid")"; done; rm -rf slots/.asked
# no memory
cap 3; printf 'measured: 4 100 x\nfree-memory: echo 10\n' >> "$S"; go; until_ 60 '[ "$(ids)" = 1 ]' 'the run did not come up'; sleep 14; [ "$(ids)" = 1 ] || fail 'a helper came up with no memory for it'; : > free; end; whole 'no memory'; told 'too little memory was free'; cap 3
# a helper killed in the middle; the list names helpers runs
echo '[ "$(grep -c " $1 start " "$SP_T/ran")" -gt 1 ] || sleep 600' > do-ROW-022-one; cp "$S" y; sed 's/^environments: .*/environments: 2/' y > "$S"; go; until_ 60 'grep -q " ROW-022-one start " ran 2>/dev/null' 'the helper did not begin'
DM_WORK=$T/work sh "$RT/devagent/dev-manager/dm.sh" list > out 2>&1 || true; grep -qx "run $D" out && grep -qx "run $D+2" out || fail 'dm.sh list does not name the helper a run'
kill -9 "$(cat "$D+2/pid")"; : > free; end; whole 'a helper killed'; grep -q '^unit lost: .*, run again' out || fail 'the lost unit is not told'; calm 'a helper killed'; [ "$(ids)" = 2 ] || fail 'a helper came up after one was lost'
[ -f "$D+2/exit" ] || fail 'the killed helper has no end'; rm -f do-ROW-022-one
# a helper whose environment does not start; and one whose stop: fails
echo '[ "$(grep -c "^up " "$SP_T/envs")" -lt 2 ] || [ "$(cat "$SP_T/first")" = "$RUN_ID" ] || exit 7; [ -f "$SP_T/first" ] || echo "$RUN_ID" > "$SP_T/first"' > do-start; go; until_ 60 '[ -f "$D/units/2/lost" ] || [ -f "$D/units/1/lost" ] || [ -f "$D/units/3/lost" ]' 'the environment that did not start lost no unit'
: > free; end; whole 'an environment that did not start'; grep -q '^unit lost: ' out || fail 'the unit of an environment that did not start is not told'; calm 'no start'; rm -f do-start first
echo ': > "$SP_T/helped"' > do-ROW-022-one; sed 's/^stop: /stop: [ "$(cat "$SP_T\/first" 2>\/dev\/null)" = "$RUN_ID" ] || exit 9; /' "$S" > x; cp x "$S"; echo '[ -f "$SP_T/first" ] || echo "$RUN_ID" > "$SP_T/first"' > do-start
go; until_ 60 '[ -f "$D+2/kept" ]' "the helper's stop: did not fail"; : > free; end; [ "$RC" = 3 ] && ! has "$I-1" && grep -q 'stop: failed, exit 9' out && [ -f work/stop-failed ] || fail "a helper's failed stop: ($RC)"
kill "$(cat "up/$(sed -n 1p "$D+2/id")")" 2>/dev/null || true; rm -f work/stop-failed do-* first up/*; cp y "$S"
# a stop, and the run killed outright, with two helpers up
echo 'sleep 600' > do-ROW-021-one; cp do-ROW-021-one do-ROW-022-one; cp do-ROW-021-one do-ROW-023-one
go; until_ 90 '[ "$(grep -c " start " ran 2>/dev/null)" = 3 ]' 'three environments did not come up'; [ "$(ls up | grep -vc '\.was$')" = 3 ] || fail 'not three products'; sh "$R" stop "$D"; end 60; [ "$RC" = 3 ] && ! has "$I-1" || fail "the stopped run ($RC)"; calm 'a stop'
go; until_ 90 '[ "$(grep -c " start " ran 2>/dev/null)" = 3 ]' 'three environments did not come up'; kill -9 "$(cat "$D/pid")" "$(cat "$D+3/pid")"; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?
[ "$RC" = 3 ] && grep -qx 'its environment was taken down' out && grep -qx 'leftovers: none' out || fail "the killed run ($RC)"; calm 'a run killed'; for h in "$D+2" "$D+3"; do [ -f "$h/exit" ] || fail "$h has no end"; done
# every ask of this case was counted in its own folder
[ -f "$(ls -d slots/.asked/* | head -n 1)" ] && [ -z "$(ls -A home)" ] || fail "the case left something in the home folder: $(ls -A home)"
echo 'run-split-places: ok'
