#!/bin/sh
# Purpose: selftest case — a run that may be cut looks first whether a second place is there (AUTO-START R4; devagent/test-manager/run.sh), on the fixture project with split: files.
# 40 minutes of tests with no second place free: one piece, no helper folder, and the result says why, a file of alone: by itself after it; with a place free, 5 minutes or more a part, as before. Another run's
# environment that is only starting is no free place; this run's own is not counted. Two hours of tests with no place free are cut all the same, and a helper that finds a place later
# joins. The look takes no place and leaves none: after each run nothing of it holds a place. Too little memory for two is no free place.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=${RUN_SH:-$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh}; T=$(cd "$(mktemp -d)" && pwd -P); Z=''
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $Z $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
unset DEVAGENT_ENVIRONMENTS; HOME=$T/home; mkdir "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-cut-look: $*" >&2; cat "$T/out" "$D"/log >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/split.txt; H=$(printf %.12s "$SP_C"); Q='ROW-021|ROW-022|ROW-023'; D=''; K=0
until_() { i=0; until eval "$2"; do i=$((i + 1)); [ "$i" -le "$1" ] || fail "$3"; sleep 1; done; }
holder() { mkdir -p "$1"; sleep 600 & p=$!; Z="$Z $p"; echo "$p" > "$1/pid"; sh "$R" stamp "$p" > "$1/lstart"; }
go() { K=$((K + 1)); rm -f ran envs free; D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "pr-$K-$H" --select "$Q" --engines alpha); }
end() { until_ 150 '[ -f "$D/exit" ]' 'the run did not end'; cp "$D/result" out; [ "$(cat "$D/exit")" = 0 ] || fail "$1: exit $(cat "$D/exit")"; }
parts() { wc -l < "$D/plan/order" | tr -d ' '; }
# clear: no place is held by what has ended, and none by a look's own name
clear() { for f in slots/*; do [ -f "$f" ] || continue; x=$(sed -n 2p "$f"); case $x in "$D"*) [ -f "$x/exit" ] || fail "$1: a place is held: $f" ;; esac; done; ! ls slots slots/.wait 2>/dev/null | grep -q look || fail "$1: the look left a mark"; }
one() { end "$1"; [ "$(parts)" = 1 ] || fail "$1: $(parts) parts"; [ ! -d "$D+2" ] || fail "$1: a helper was started"; grep -qF "(not cut: no second environment: $2)" out || fail "$1: the result does not say: $2"; clear "$1"; }
cap() { grep -v -e '^max-environments:' -e '^free-memory:' -e '^measured:' "$S" > x; echo "max-environments: $1" >> x; cp x "$S"; }
short() { sp_times ROW-021-one=500 ROW-021-two=500 ROW-022-one=800 ROW-023-one=600; }; long() { sp_times ROW-021-one=1800 ROW-021-two=1800 ROW-022-one=3000 ROW-023-one=2400; }
# 40 minutes, every place taken: one piece
short; cap 2; holder "$T/o/runs/held"; sh "$R" slot take "$S" held run "$T/o/runs/held"; go; one 'no place free' 'all were taken (max-environments: 2)'
# the same with a file of alone: that one goes by itself, last, as when the run is cut
echo 'alone: tests/files/data.sh' >> "$S"; go; end 'a file of alone:'; [ "$(parts)" = 2 ] && [ ! -d "$D+2" ] && [ "$(cut -f2 "$D/plan/$(tail -n 1 "$D/plan/order")")" = alone ] || fail "a file of alone: $(cat "$D"/plan/[0-9])"; clear alone; grep -v '^alone:' "$S" > x; cp x "$S"
# a place free: parts, as before, and a helper
cap 3; sh "$R" slot free held "$T/o/runs/held"; rm -rf slots/.asked; go; end 'a place free'; [ "$(parts)" = 3 ] && [ -d "$D+2" ] || fail "a place free: $(parts) parts"; clear 'a place free'
# another run of this project that is only starting: no free place
holder "$T/work/runs/other"; sh "$R" slot take "$S" other run "$T/work/runs/other"; [ -f work/runs/other/starting ] || fail 'the scene: the other run does not start'
go; one 'another one starting' 'another environment of this project was only starting'; kill "$p"; rm -rf work/runs/other
# memory for one, not for two
printf 'measured: 4 5000 x\nfree-memory: echo 8000\n' >> "$S"; go; one 'memory for one' 'too little memory was free'; cap 2
# two hours, no place free: cut all the same, and the helper joins when a place frees
long; holder "$T/o/runs/held"; sh "$R" slot take "$S" held run "$T/o/runs/held"; echo 'i=0; until [ -f "$SP_T/free" ] || [ $i -ge 55 ]; do sleep 1; i=$((i + 1)); done' > do-ROW-021-one
go; until_ 60 '[ -d "$D+2" ]' 'two hours were not cut'; [ "$(parts)" = 3 ] || fail "two hours: $(parts) parts"; kill "$p"; rm -rf slots/.asked; until_ 50 '[ -f "$D/placed" ]' 'no helper joined when a place freed'; : > free; end 'two hours'; clear 'two hours'
echo 'run-cut-look: ok'
