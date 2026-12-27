#!/bin/sh
# Purpose: selftest case — one run over several test environments gives the report of a run in one piece (devagent/test-manager/run.sh), on the fixture
# project whose record says split: files. Three test files with known times, two more nobody has timed, over three environments and over two: every
# case ran exactly once, the joined cases are the one-piece run's, the covers: line is there, the result says how many environments; look-alike names
# (a, sub/a, data) are told apart. A run the record or the choice keeps whole stays one: --whole, a short run, unknown times, a selection that is not
# row ids, no split: line, one environment. Three engines are three parts of one report. A runner that does not keep to the lists: nothing pushed, the
# setup named. A listed file that gives no case: the engine runs again in one piece, and the result says why. An own run in parts runs from a frozen copy: an
# uncommitted change and a new file are in it, an edit made meanwhile is not, the clone is unchanged. The files the record calls alone, one nobody has timed among them, run last, with no other
# environment up. Nothing is left running. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P)
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-split: $*" >&2; cat "$T/out" "$T/ran" "$T/envs" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/split.txt; O="git -C $T/origin.git"
sed 's/ROW-021-one ROW-021-two/x/' dev/tests/files/data.sh | sed 's/^# case .*/# case ROW-024-one/' > dev/tests/files/new.sh; ( cd dev && git add -A && sp_git commit -qm new && git push -q origin main ); SP_C=$(git -C dev rev-parse HEAD)
H() { printf %.12s "$SP_C"; }
run() { rm -f ran envs; RC=0; sh "$R" run --setup "$S" --commit "$SP_C" "$@" > out 2>&1 || RC=$?; }
has() { $O rev-parse -q --verify "refs/heads/vid-results/$1" > /dev/null; }
cases() { $O show "vid-results/$1:$1/cases-$2.xml" | tr '<' '\n' | sed -n 's/^testcase.* name="\([^"]*\)".*\/>.*/\1 passed/p; s/^testcase.* name="\([^"]*\)".*[^/]>.*/\1 failed/p' | sort; }
ups() { grep -c '^up ' envs || true; }; ids() { grep '^up ' envs | cut -d' ' -f2 | sort -u | wc -l | tr -d ' '; }
# ROW-023-one fails, so a run in parts does its file once more by itself (run-again)
once() { [ -z "$(grep -v ' ROW-023-one ' "$T/ran" | sort | awk '$5 == "start" { print $2, $4 }' | sort | uniq -d)" ] || fail "$1: a case ran twice"; }
calm() { [ -z "$(ls "$T/up" | grep -v '\.was$' || true)" ] || fail "$1: a product is left up"; grep -qx 'leftovers: none' out || fail "$1: leftovers"; [ -z "$(ls "$T"/slots/run-* 2>/dev/null | while read -r f; do d=$(sed -n 2p "$f"); [ -f "$d/exit" ] || echo "$f"; done)" ] || fail "$1: a place is held"; }
Q='ROW-021|ROW-022|ROW-023|ROW-024|ROW-001|ROW-006'
# comp <n>: each part's first case waits until n environments came up, at most 55 seconds, so that the parts overlap; `comp` alone ends that
comp() { rm -f hold; [ -z "${1:-}" ] || echo "i=0; until [ \"\$(grep '^up ' \"\$SP_T/envs\" | cut -d' ' -f2 | sort -u | wc -l)\" -ge $1 ] || [ \$i -ge 55 ]; do sleep 1; i=\$((i + 1)); done" > hold; }
do_() { echo "[ ! -f \"\$SP_T/hold\" ] || . \"\$SP_T/hold\"; ${2:-}" > "do-$1"; }; do_ ROW-021-one; do_ ROW-022-one 'echo "covers: ROW-022 4"'; do_ ROW-023-one 'echo "saw 2 > 1"; r=1'
# in one piece: --whole, though the times are known
sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=500 ROW-023-one=400
run --ask "pr-1-$(H)" --select "$Q" --engines alpha --whole; [ "$RC" = 0 ] && [ "$(ups)" = 1 ] || fail "--whole: exit $RC, $(ups) environments"; cases "pr-1-$(H)-1" alpha > whole; [ "$(wc -l < whole | tr -d ' ')" = 7 ] || fail "the whole run's cases: $(cat whole)"
# three environments, then two
for n in 3 2; do sed "s/^environments: .*/environments: $n/" "$T/work/split.txt" > work/n.txt; S=$T/work/n.txt; comp "$n"; run --ask "pr-1$n-$(H)" --select "$Q" --engines alpha; [ "$RC" = 0 ] || fail "over $n environments: exit $RC"
  [ "$(ids)" = "$n" ] || fail "over $n environments: $(ids) came up"; once "over $n"; calm "over $n"; cases "pr-1$n-$(H)-1" alpha | cmp -s - whole || fail "over $n environments the cases differ: $(cases "pr-1$n-$(H)-1" alpha)"
  $O show "vid-results/pr-1$n-$(H)-1:pr-1$n-$(H)-1/results.txt" | grep -qx 'covers: ROW-022 4' || fail 'the covers: line is lost'; grep -q "^ran: [0-9.]* minutes of tests in [0-9.]*, [0-9.]* at once, $n environments; .* one behind another, " out || fail 'the result does not say how it ran'
  $O show "vid-results/pr-1$n-$(H)-1:pr-1$n-$(H)-1/cases-alpha.xml" | grep -q 'name="ROW-023-one" time="[0-9]*"><failure message="saw 2 > 1"/></testcase>' || fail 'a failed case lost its failure'
  L=$(ls -d work/runs/2*/ | grep -v '+' | tail -n 1); [ "$(grep -c '^== alpha, pass 1' "$L/log")" -ge 3 ] || fail "the run's log holds not every part's"; done; S=$T/work/split.txt
comp
# one piece: a short run, unknown times, runner words, no split: line, one environment
one() { run --ask "$1" --select "$2" --engines alpha; [ "$RC" = 0 ] && [ "$(ups)" = 1 ] || fail "$3: exit $RC, $(ups) environments"; }
one "pr-3-$(H)" 'ROW-02[1234]' 'a selection that is no row ids'; { grep -v '^split:' work/split.txt; } > work/m.txt; S=$T/work/m.txt; one "pr-4-$(H)" "$Q" 'no split: line'
sed 's/^environments: .*/environments: 1/' work/split.txt > work/m.txt; one "pr-5-$(H)" "$Q" 'one environment'; S=$T/work/split.txt
rm -rf work/runs/*; one "pr-6-$(H)" "$Q" 'times nobody knows'; rm -rf work/runs/*; sp_times ROW-021-one=100 ROW-021-two=100 ROW-022-one=100 ROW-023-one=100; one "pr-7-$(H)" "$Q" 'a short run'
# files that took no time make no part of their own
rm -rf work/runs/*; sp_times ROW-021-one=900 ROW-022-one=0 ROW-023-one=0; one "pr-20-$(H)" 'ROW-021|ROW-022|ROW-023' 'files that took no time'; [ "$(cases "pr-20-$(H)-1" alpha | wc -l | tr -d ' ')" = 4 ] || fail 'files that took no time: not each case'
# three engines, with no time known, three parts of one report
comp 3; run --ask "pr-8-$(H)" --select 'ROW-021|ROW-022'; [ "$RC" = 0 ] && [ "$(ids)" = 3 ] || fail "three engines: exit $RC, $(ids) environments"; once 'three engines'
for e in alpha beta gamma; do [ "$(cases "pr-8-$(H)-1" $e | wc -l | tr -d ' ')" = 3 ] || fail "three engines: $e"; done; $O show "vid-results/pr-8-$(H)-1:pr-8-$(H)-1/results.txt" | grep -qx 'engines: alpha beta gamma' || fail 'three engines: no engines: line'; comp
# a runner that does not keep to the lists
rm -rf work/runs/*; sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=500 ROW-023-one=400; sed 's/^run: /run: SP_DEAF=1 /' work/split.txt > work/d.txt; S=$T/work/d.txt; run --ask "pr-9-$(H)" --select "$Q" --engines alpha
[ "$RC" = 1 ] && ! has "pr-9-$(H)-1" && grep -q "^not pushed: run: does not keep to the record's split: files" out || fail "a runner that ignores the lists ($RC)"; calm 'the deaf runner'; S=$T/work/split.txt
# alone: last, by the run itself, no other environment up, however many the parts before took. First with the reports' times: small files nobody had timed make a third part, so three
# environments come up. Then with no report and no run: one file alone took no time, and nobody has timed the other
echo 'alone: tests/files/data.sh tests/files/new.sh' >> work/split.txt; do_ ROW-022-one '[ -f "$SP_T/then" ] || cp "$SP_T/envs" "$SP_T/then"'; cp do-ROW-022-one do-ROW-024-one
# the neighbour stays at work up to 10 seconds, or until a file that is alone starts, so that one that did not wait is seen
do_ ROW-023-one 'i=0; until grep -q " ROW-02[24]-one start " "$SP_T/ran" || [ $i -ge 10 ]; do sleep 1; i=$((i + 1)); done; echo "saw 2 > 1"; r=1'
lone() { comp "$2"; rm -f then; run --ask "$1-$(H)" --select "$Q" --engines alpha; [ "$RC" = 0 ] || fail "alone, $3: exit $RC"; once "alone, $3"; cases "$1-$(H)-1" alpha | cmp -s - whole || fail "alone, $3: the cases differ"; [ "$(ids)" = "$2" ] || fail "alone, $3: $(ids) environments, not $2"
  [ "$(($(grep -c '^up ' then) - $(grep -c '^down ' then)))" = 1 ] && [ "$(grep -v ' ROW-023-one ' ran | tail -n 4 | cut -d' ' -f4 | sort -u | tr '\n' ' ')" = 'ROW-022-one ROW-024-one ' ] || fail "alone, $3: a file that is alone ran beside another environment"; }
lone pr-10 3 'times known'; for b in $($O for-each-ref --format='%(refname)' refs/heads/vid-results/); do $O update-ref -d "$b"; done; rm -rf work/runs/*; sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=0 ROW-023-one=400
lone pr-21 2 'no time, and none known'; sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=500 ROW-023-one=400
sed '$d' work/split.txt > x; cp x work/split.txt; rm -f do-ROW-024-one; comp; do_ ROW-023-one 'echo "saw 2 > 1"; r=1'
# an own run in parts
git clone -q origin.git work/bu; ( cd work/bu && echo '*.log' > .gitignore && git add .gitignore && sp_git commit -qm ig && echo secret > it.log && echo changed > product.txt && sed 's/^# case .*/# case ROW-025-one/' tests/files/data.sh > tests/files/mine.sh )
echo 'cat product.txt > "$SP_T/saw"; [ ! -f it.log ] || r=1' > do-ROW-025-one; do_ ROW-022-one 'echo later > "$SP_T/work/bu/product.txt"'; comp 3; git -C work/bu status --porcelain > st0; rm -f ran envs; RC=0; sh "$R" run --setup "$S" --here work/bu --select "$Q|ROW-025" > out 2>&1 || RC=$?
[ "$RC" = 0 ] && [ "$(ids)" = 3 ] || fail "an own run in parts: exit $RC, $(ids) environments"; X=$(sed -n 's/.*nothing pushed: //p' out); grep -q 'name="ROW-025-one" time="[0-9]*"/>' "$X" && [ "$(cat saw)" = changed ] || fail "an own run in parts: the new file, or the uncommitted change: $(cat saw)"; once 'own'
git -C work/bu status --porcelain | cmp -s - st0 || fail 'an own run in parts changed the clone'; calm 'own'; do_ ROW-022-one; comp
# a listed file that gives no case
( cd dev && sed 's/^# case .*/# none/' tests/files/sub/a.sh > x && mv x tests/files/sub/a.sh && git add -A && sp_git commit -qm gone && git push -q origin main ); SP_C=$(git -C dev rev-parse HEAD); run --ask "pr-11-$(H)" --select "$Q" --engines alpha
[ "$RC" = 0 ] && grep -q '^one piece: alpha runs again whole: tests/files/sub/a.sh gave no case' out || fail "a listed file with no case ($RC)"; grep -v ROW-023 whole > w2; cases "pr-11-$(H)-1" alpha | cmp -s - w2 || fail 'the one piece is not the whole run'; calm 'one piece'
echo 'run-split: ok'
