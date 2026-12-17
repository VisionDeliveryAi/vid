#!/bin/sh
# Purpose: selftest case — those waiting for a test environment are served in the order they first asked (0.26.12.12.0, PH-3), devagent/test-manager/run.sh's
# `slot take`, which its runs' own wait uses too. At two environments: A waits, the two runs up end, two new runs ask: the first free one
# is A's, and only one of the two new gets the other. A waiter whose process is gone, and one that stopped asking a minute ago or more, hold nobody
# back; two free and one waiting: both served; a replacement of an instance that holds its environment is not held; a cap raised while two wait
# serves both; each waiter counts by its own max-environments: an earlier one with a limit of 1, two up, does not hold back a later one with 3, while
# an earlier one with 3 beside it does. A waiter that keeps asking keeps its first time, and another folder's under the same name does not take it;
# a served one's file is gone. Two real runs: the log line says how many are ahead, and the earlier comes up first. Skips where devagent/ is absent (a
# project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$CHECKS/../devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P)
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "devagent-env-queue: $*" >&2; ls "$DEVAGENT_ENVIRONMENTS" "$DEVAGENT_ENVIRONMENTS/.wait" >&2 2>/dev/null || true; exit 1; }
DEVAGENT_ENVIRONMENTS=$T/envs; export DEVAGENT_ENVIRONMENTS
# what the case started is stopped by its recorded pid alone
Z=''; trap 'rm -f "$T"/hold*; for p in $Z; do kill "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
holder() { mkdir -p "$T/f/$1"; sleep 300 & p=$!; Z="$Z $p"; echo "$p" > "$T/f/$1/pid"; sh "$R" stamp "$p" > "$T/f/$1/lstart"; }
ends() { p=$(cat "$T/f/$1/pid"); kill "$p" 2>/dev/null || true; wait "$p" 2>/dev/null || true; }
for k in 1 2 3 4; do printf 'max-environments: %s\n' "$k" > "$T/r$k"; done
# ask <cap> <name>: the run <name> asks once; RC 0 taken, 1 none free. up <name>…: new live runs, each given an environment at once
ask() { RC=0; sh "$R" slot take "$T/r$1" "$2" run "$T/f/$2" || RC=$?; }
new() { rm -rf "$DEVAGENT_ENVIRONMENTS"; for x in "$@"; do holder "$x"; ask 4 "$x"; [ "$RC" = 0 ] || fail "$x could not take an environment ($RC)"; done; }
# is <cap> <name> <exit> <what>: that ask's answer
is() { ask "$1" "$2"; [ "$RC" = "$3" ] || fail "$4 (exit $RC, not $3)"; }
age() { touch -t 202601010000 "$DEVAGENT_ENVIRONMENTS/.wait/$1"; }
# the scene: two up, A waits, both end, two new ones ask
new u1 u2; for x in a b c; do holder "$x"; done; is 2 a 1 'with two up A was given a third'; sleep 1; ends u1; ends u2
is 2 b 0 'two free and one waiting, B was held back'; is 2 c 1 'the second free environment went to C, which asked after A'; is 2 a 0 'A, the first to ask, was not given the environment'
[ ! -f "$DEVAGENT_ENVIRONMENTS/.wait/a" ] || fail 'A, served, is still waiting'
# one free, then: A first, B second
new u1 u2; holder a; holder b; is 2 a 1 'A was given a third'; sleep 1; is 2 b 1 'B was given a third'; ends u1
is 2 b 1 'the first free environment went to B, behind A'; is 2 a 0 'A was not given the first free one'; ends u2; is 2 b 0 'B was not given the second'
# asking again keeps the first time; another folder's ask under the same name has its own
new u1 u2; holder a; holder b; is 2 a 1 'A was given a third'; sleep 1; is 2 b 1 'B was given a third'; sleep 1; is 2 a 1 'A was given a third'; ends u1; is 2 b 1 'A, asking again, lost its place'
mkdir -p "$T/g"; holder a2; cp "$T/f/a2/pid" "$T/f/a2/lstart" "$T/g/"; RC=0; sh "$R" slot take "$T/r2" a run "$T/g" || RC=$?; [ "$RC" = 1 ] || fail "another folder under A's name took A's place (exit $RC)"; is 2 b 0 "B, first now, was held back"
# a waiter whose process is gone, and one that stopped asking, hold nobody back
new u1 u2; holder a; holder b; is 2 a 1 'A was given a third'; ends u1; ends a; is 2 b 0 'a waiter whose process is gone held B back'; [ ! -f "$DEVAGENT_ENVIRONMENTS/.wait/a" ] || fail "a dead waiter's file stayed"
new u1 u2; holder a; holder b; is 2 a 1 'A was given a third'; ends u1; age a; is 2 b 0 'a waiter that stopped asking held B back'
# a replacement is not held
new u1; mkdir -p "$T/i/staging/old/checkout" "$T/i/staging/new/checkout"; echo old > "$T/i/staging/live"; sh "$R" slot take "$T/r2" dp-x.staging instance "$T/i/staging/old" || fail 'the instance could not take its environment'
holder a; is 2 a 1 'A was given a third'; sleep 1; ends u1; sh "$R" slot take "$T/r2" dp-x.staging instance "$T/i/staging/new" "$T/i/staging/old" || fail 'a replacement was held behind a waiter'; is 2 a 0 'A was held back by a replacement'
# a cap raised while two wait
new u1 u2; holder a; holder b; is 2 a 1 'A was given a third'; sleep 1; is 2 b 1 'B was given a third'; is 4 b 0 'the cap raised to 4, B was held back'; is 4 a 0 'the cap raised to 4, A was held back'
# each by its own limit, two up: 1 holds nobody back; 3 does
new u1 u2; holder a; holder b; holder c; is 1 a 1 'A was given one past its limit of 1'; sleep 1; is 3 b 0 'a waiter with a limit of 1, two up, held back one with 3'
new u1 u2 u3; holder a; holder b; holder c; is 1 a 1 'A was given one past its limit of 1'; sleep 1; is 3 b 1 'B was given a fourth'; ends u1; sleep 1
is 3 c 1 'the third environment went to C, behind B'; is 3 b 0 'B was held back by a waiter whose limit is 1'
# two real runs, one environment: the log says how many are ahead, and the earlier comes up first
for p in $Z; do kill "$p" 2>/dev/null || true; done; Z=''; sp_project; cd "$T"; new u1
for w in w1 w2; do mkdir -p "$T/$w"; { grep -v '^max-environments:' "$T/work/dev-setup.txt"; echo 'max-environments: 1'; } > "$T/$w/dev-setup.txt"; done
H=$(printf %.12s "$SP_C"); st() { D=$(sh "$R" start --setup "$T/w$1/dev-setup.txt" --ask "pr-$1-$H" --commit "$SP_C" --select ROW-001 --engines alpha --no-product | sed -n 1p); Z="$Z $(cat "$D/pid")"
  i=0; until grep -q "^waiting for a test environment: 1 are up on this machine (max-environments: 1), $2 ahead of this one\$" "$D/log" 2>/dev/null; do i=$((i + 1)); [ "$i" -le 40 ] || fail "run $1 does not say $2 ahead of it: $(cat "$D/log" 2>/dev/null)"; sleep 1; done; }
st 1 0; D1=$D; sleep 1; st 2 1; D2=$D; ends u1
for d in "$D1" "$D2"; do i=0; until [ -f "$d/exit" ]; do i=$((i + 1)); [ "$i" -le 90 ] || fail "the run in $d did not end"; sleep 1; done; [ "$(cat "$d/exit")" = 0 ] || fail "the run in $d did not end well: $(cat "$d/result")"; done
a=$(sed -n 's/^== alpha, pass 1.*, at //p' "$D1/log"); b=$(sed -n 's/^== alpha, pass 1.*, at //p' "$D2/log"); [ -n "$a" ] && [ -n "$b" ] && [ "$(printf '%s\n%s\n' "$a" "$b" | LC_ALL=C sort | sed -n 1p)" = "$a" ] || fail "the second to ask came up first: $a, $b"
echo 'devagent-env-queue: ok'
