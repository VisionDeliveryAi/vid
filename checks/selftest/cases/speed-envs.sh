#!/bin/sh
# Purpose: selftest case — when a run shows that one test environment more would have helped (AUTO-START R2; devagent/test-manager/run.sh), on the fixture project with split: files. 40 minutes of tests in
# four files with a place free: due. One file holding most of the time: nothing. One environment, and no place or no memory for one more as the run began: nothing after one such run, off with why after two in a row, once a run;
# never over a due that a run showed, nor for a stuck one, nor when the number is above 1, or held. environments-held: cap: nothing; memory: due after two such runs in a row, not
# after one. environments: at max-environments:, never due. Three set and no second one given in two long runs: off, with why, never due. More set than max-environments: the smaller one counts, of the record as the run began. A helper used: on, with how many. A due written while the record changed counts for nothing.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); Z=''
# what the case started is stopped by its recorded id alone
trap 'for p in $Z $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 2; rm -rf "$T"' EXIT
unset DEVAGENT_ENVIRONMENTS; HOME=$T/home; mkdir "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "speed-envs: $*" >&2; cat "$T/out" "$W"/speed* >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; W=$T/work; O="git -C $T/origin.git"; H=$(printf %.12s "$SP_C"); K=0; F='several environments'; DUE="$F	due	there was room for one more environment, but it was never set up	run"
# r <line>…: the record, with those lines; go: a head run; none, or is <line>: what it leaves of this feature
r() { grep -vE '^(environments|max-environments|environments-held|measured|free-memory):' "$W/split.txt" > x; printf '%s\n' "$@" >> x; cp x "$W/dev-setup.txt"; }
go() { K=$((K + 1)); sh "$R" run --setup "$W/dev-setup.txt" --commit "$SP_C" --ask "pr-$K-$H" --select 'ROW-021|ROW-022|ROW-023' --engines alpha > out 2>&1 || fail "run $K failed"; $O show "vid-results/pr-$K-$H-1:pr-$K-$H-1/results.txt" > rep; }
now() { grep "^$F	" "$W/speed" 2>/dev/null || true; }
# says <state and why> <number>: the newest report's
says() { $O show "vid-results/pr-$K-$H-1:pr-$K-$H-1/results.txt" > rep; grep -qxF "speed: $F | $1" rep && grep -qx "environments: $2" rep || { cat rep >&2; fail "the report does not say: $1, with $2"; }; }
is() { [ "$(now)" = "$1" ] || fail "$2: $(now)"; }
t() { for x in "$@"; do echo "${x#*=}" > "time-${x%%=*}"; done; sp_times "$@"; }
holder() { mkdir -p "$1"; sleep 600 & p=$!; Z="$Z $p"; echo "$p" > "$1/pid"; sh "$R" stamp "$p" > "$1/lstart"; }
long() { t ROW-021-one=500 ROW-021-two=100 ROW-022-one=900 ROW-023-one=900; }
long; r 'environments: 1'; go; is "$DUE" 'long files, a free place'
t ROW-021-one=60 ROW-021-two=60 ROW-022-one=2200 ROW-023-one=90; rm -f "$W"/speed*; go; is '' 'one file holds most of the time'; long
r 'environments: 1' 'environments-held: cap'; go; is '' 'held for the cap'; r 'environments: 1' 'max-environments: 1'; go; is '' 'at the cap'
r 'environments: 1' 'environments-held: memory — 8 GB'; go; is '' 'held for memory, one run'; go; is "$DUE" 'held for memory, two runs'; rm -f "$W"/speed*
r 'environments: 1' 'max-environments: 2'; holder "$T/o/runs/held"; sh "$R" slot take "$W/dev-setup.txt" held run "$T/o/runs/held"; go; is '' 'no place free'
[ "$(cat "$W/speed.runs")" = "$F	one" ] || fail 'one such run is not counted once'; go; is "$F	off	all were taken (max-environments: 2)	run" 'no place free, twice'; says 'off | all were taken (max-environments: 2)' 1
# blocked, free, blocked: due from the second on, never off; and a due that three setups did not mend stays
rm -f "$W"/speed*; go; is '' 'blocked once'; sh "$R" slot free held "$T/o/runs/held"; go; is "$DUE" 'then free'; sh "$R" slot take "$W/dev-setup.txt" held run "$T/o/runs/held"; go; is "$DUE" 'then blocked'; go; is "$DUE" 'blocked again'
sed 's/	due	/	stuck	/' "$W/speed" > x; cp x "$W/speed"; go; is "$(cat x)" 'stuck, then blocked'
# too little memory: by the look; held for memory: nothing from this
rm -f "$W"/speed*; r 'environments: 1' 'measured: 4 5000 x' 'free-memory: echo 8000'; go; is '' 'no memory, once'; go; is "$F	off	too little memory was free	run" 'no memory, twice'
rm -f "$W"/speed*; r 'environments: 1' 'environments-held: memory — 8 GB' 'measured: 4 5000 x' 'free-memory: echo 8000'; go; go; is '' 'held for memory, no room twice'
# a number above 1 and one run without a helper: nothing yet
r 'environments: 2' 'max-environments: 2'; go; is '' 'none given once'; go; is "$F	off	all were taken (max-environments: 2)	run" 'none given twice'
# more set than the limit allows: the first run says so, with no `next` between; a run begun before the change keeps what it had, also when dm.sh has judged the new record meanwhile
rm -f "$W"/speed*; kill "$p"; r 'environments: 2' 'max-environments: 1'; go; says 'off | cap' 1; [ ! -d "$(ls -d "$W"/runs/2* | grep -v '+' | tail -n 1)+2" ] || fail 'over the limit: a helper'; is '' 'over the limit, kept'
r 'environments: 2' 'max-environments: 2'; echo 'sed "s/^max-environments: .*/max-environments: 1/" "$SP_T/work/dev-setup.txt" > "$SP_T/y"; cp "$SP_T/y" "$SP_T/work/dev-setup.txt"; printf "several environments\toff\tcap\trecord\n" > "$SP_T/work/speed"' > do-ROW-021-one; go; grep -qx 'environments: 2' rep && ! grep -q 'cap$' rep || fail 'a run begun before the change reports the new limit'; rm -f do-* "$W"/speed*
r 'environments: 3'; echo 'i=0; until [ "$(grep -c "^up " "$SP_T/envs")" -ge 2 ] || [ $i -ge 40 ]; do sleep 1; i=$((i + 1)); done' > do-ROW-022-one; cp do-ROW-022-one do-ROW-023-one; rm -f envs; go
case $(now) in "$F	on	"[23]" at once	run") ;; *) fail "a helper used: $(now)" ;; esac
# the record changed while it ran
rm -f do-* "$W"/speed*; r 'environments: 1'; echo 'echo "environments-held: cap" >> "$SP_T/work/dev-setup.txt"' > do-ROW-021-one; go; is '' 'the record changed meanwhile'
echo 'speed-envs: ok'
