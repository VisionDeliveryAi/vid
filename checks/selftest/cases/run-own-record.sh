#!/bin/sh
# Purpose: selftest case — a run works from its own copy of the dev setup record (devagent/test-manager/run.sh), on the fixture project with a local
# bare repository as origin. The record deleted once the environment is up: the product is stopped all the same, the record's leftovers: is run, and
# the report is pushed. A stop: with no words in it is a failed stop: the environment kept, stop-failed written, nothing pushed, no later run. An own
# run, --here, takes --engines, the record's engines alone, a cases file each; without it, the first. A fault run brings the head report another run
# pushed after its start: its own report is that one with the faults. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P)
# what the case started is stopped by its recorded id alone
trap 'for p in $(cat "$T"/work/runs/*/pid "$T/product.pid" 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/envs; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-own-record: $*" >&2; cat "$T/out" >&2 2>/dev/null || true; exit 1; }
sp_project; cd "$T"; S=$T/work/dev-setup.txt; H=$(printf %.12s "$SP_C"); O="git -C $T/origin.git"
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
until_() { i=0; until eval "$2"; do i=$((i + 1)); [ "$i" -le "$1" ] || fail "$3"; sleep 1; done; }
# the record deleted while the environment is up: the record of another helper, tidied away
{ cat "$S"; echo 'leftovers: : > "$SP_T/looked"; [ ! -f "$SP_T/product.pid" ] || echo "the product is up"'; } > work/mine.txt
D=$(sh "$R" start --setup "$T/work/mine.txt" --commit "$SP_C" --ask "pr-1-$H" --select ROW-003 --engines 'alpha beta'); until_ 60 '[ -f "$T/product.pid" ]' 'the product did not come up'
P=$(cat product.pid); rm -f work/mine.txt; RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?
! kill -0 "$P" 2>/dev/null || fail 'the record deleted, the product was left running'
[ "$RC" = 0 ] && has "pr-1-$H-1" || fail "the record deleted, the run did not end well ($RC)"
[ -f looked ] && grep -qx 'leftovers: none' out || fail "the record's leftovers: was not run"
[ ! -f product.pid ] || fail 'the second engine left its product'
# an empty stop: is no stop
awk '/^stop:/ { print "stop: \t"; next } { print }' "$S" > work/e.txt; RC=0; sh "$R" run --setup work/e.txt --commit "$SP_C" --ask "pr-2-$H" --select ROW-001 --engines alpha > out 2>&1 || RC=$?
[ "$RC" = 3 ] && grep -q '^stopped: stop: failed, it is empty' out && [ -f work/stop-failed ] && ! has "pr-2-$H-1" || fail "an empty stop: was taken for a stop ($RC)"
grep -qx 'leftovers: the environment, kept' out || fail 'an empty stop: does not say the environment is kept'
RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --ask "pr-2-$H" --select ROW-001 --engines alpha > out 2>&1 || RC=$?; [ "$RC" = 1 ] || fail 'a run went after an empty stop:'
kill "$(cat product.pid)"; rm -f work/stop-failed product.pid
# an own run names its engines
git clone -q origin.git work/bu; echo 'entry: the product line of start:' >> "$S"
own() { RC=0; sh "$R" run --setup "$S" --here work/bu --select ROW-001 "$@" > out 2>&1 || RC=$?; X=$(sed -n 's/.*nothing pushed: //p' out); }
own --engines beta; [ "$RC" = 0 ] && [ "$(basename "$X")" = cases-beta.xml ] && [ -f "$X" ] || fail "an own run in the second engine ($RC): $X"
own --engines 'alpha beta'; [ "$RC" = 0 ] && [ "$(printf '%s\n' "$X" | wc -w | tr -d ' ')" = 2 ] && for f in $X; do [ -f "$f" ] || fail "an own run in two engines names $f"; done || fail "an own run in two engines ($RC): $X"
own; [ "$(basename "$X")" = cases-alpha.xml ] || fail "an own run with no engine named: $X"
own --engines gamma; [ "$RC" = 1 ] && grep -q 'no engine gamma' out || fail 'an own run took an engine the record does not declare'
# a report pushed while a fault run goes: the fault run's holds it
RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --ask "pr-3-$H" --select 'ROW-00[15]' > out 2>&1 || RC=$?; has "pr-3-$H-1" || fail "the head run ($RC)"
(cd dev && echo bad > product.txt && git diff > "$T/work/p.patch" && git checkout -q product.txt); printf 'ROW-005\tp.patch\tROW-001\tROW-00[135]\n' > work/list
D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "pr-3-$H" --faults "$T/work/list"); until_ 60 'grep -q "^== alpha" "$D/log" 2>/dev/null' 'the fault run did not begin'
git clone -q -b "vid-results/pr-3-$H-1" origin.git r2; ( cd r2 && git mv "pr-3-$H-1" "pr-3-$H-2" && echo 'stand-in: mail — a fake — the real service' >> "pr-3-$H-2/results.txt" && git add -A && sp_git commit -qm two && git push -q origin "HEAD:refs/heads/vid-results/pr-3-$H-2" )
RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?; [ "$RC" = 0 ] && has "pr-3-$H-3" || fail "a report pushed meanwhile, and the fault run is lost ($RC)"
$O show "vid-results/pr-3-$H-3:pr-3-$H-3/results.txt" | grep -q '^stand-in: mail' && $O show "vid-results/pr-3-$H-3:pr-3-$H-3/faults/ROW-005/cases-alpha.xml" | grep -q '<failure' || fail "the fault run's report is not the newest one with its fault"
echo 'run-own-record: ok'
