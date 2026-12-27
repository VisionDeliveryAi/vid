#!/bin/sh
# Purpose: selftest case — test files side by side in one environment (devagent/test-manager/run.sh), on the fixture project with split: files. With together: and shares: in the record a
# head run's files go in up to five rows, one call of run: each: five at the same moment, each with a LANE of its own. Two files that share a name, and two that a third ties, never
# meet. What uses everything, what nobody has sorted, a file with no known time, one of the record's alone: and one that failed in company before start when the last row has ended.
# Each case runs once, and the cases and the covers: counts are those of the same run one after another. With two and three environments each part makes its own rows, and a part
# with nothing left makes no call for the rest. A row whose runner dies counts for nothing, its covers: neither, and the result says how many did: what it left at work is ended, and its files run by themselves. A stop leaves nothing running.
# In a new work folder, with no run of its own, the times come from the reports in the repository, an own run's time wins, a file in no report runs by itself, and a report that cannot be read stops nothing.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); L=''
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-rows: $*" >&2; cat "$T/out" "$T/ran" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/rows.txt; O="git -C $T/origin.git"
sp_rows m1=ROW-031-one m2=ROW-032-one m3=ROW-033-one f1=ROW-034-one f2=ROW-035-one all=ROW-036-one uns=ROW-037-one new=ROW-038-one lone=ROW-039-one seen=ROW-040-one
printf '%s\n' 'm1 model' 'm2 model store' 'm3 store' 'f1 nothing' 'f2 nothing' 'a nothing' 'data nothing' 'sub/a nothing' 'all model everything' 'new nothing' 'lone nothing' 'seen nothing' > shares
echo 'alone: tests/files/lone.sh' >> "$S"; echo tests/files/seen.sh > work/again-seen
sp_times ROW-031-one=200 ROW-032-one=200 ROW-033-one=200 ROW-034-one=400 ROW-035-one=390 ROW-021-one=100 ROW-021-two=100 ROW-022-one=150 ROW-023-one=140 ROW-036-one=5 ROW-037-one=5 ROW-039-one=90 ROW-040-one=5
Q='ROW-021|ROW-022|ROW-023|ROW-031|ROW-032|ROW-033|ROW-034|ROW-035|ROW-036|ROW-037|ROW-038|ROW-039|ROW-040'
run() { rm -f ran envs lanes; RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --engines alpha --select "$Q" "$@" > out 2>&1 || RC=$?; L=$(ls -d work/runs/2* | grep -v '+' | tail -n 1); }
rep() { $O show "vid-results/$1:$1/$2"; }
cs() { rep "$1" cases-alpha.xml | tr '<' '\n' | sed -n 's/^testcase.* name="\([^"]*\)".*\/>.*/\1 passed/p; s/^testcase.* name="\([^"]*\)".*[^\/]>.*/\1 failed/p' | sort; }
at() { awk -v c="$1" -v w="$2" '$4 == c && $5 == w { print $6; exit }' ran; }; line() { awk -v c="$1" -v w="$2" '$4 == c && $5 == w { print NR; exit }' ran; }
# apart <case> <case>: one of them has ended before the other starts, by the order of the lines
apart() { [ "$(line "$1" end)" -lt "$(line "$2" start)" ] || [ "$(line "$2" end)" -lt "$(line "$1" start)" ] || fail "$3: $1 and $2 met"; }
# once <why> [<files once more>]: with a helper, the red file that uses everything runs once more by itself
once() { [ "$(awk '$5 == "start" { print $4 }' ran | sort | uniq -d)" = "${2:-}" ] && [ "$(awk '$5 == "start" { print $4 }' ran | sort -u | wc -l | tr -d ' ')" = 14 ] || fail "$1: a case ran twice, or not at all"; }
# five at one moment: each of these waits until all five have started; each says its lane
for c in ROW-031-one ROW-034-one ROW-035-one ROW-021-one ROW-022-one; do echo 'echo "$LANE" >> "$SP_T/lanes"; i=0; until [ "$(grep -cE "ROW-(031|034|035|021|022)-one start" "$SP_T/ran")" -ge 5 ] || [ $i -ge 40 ]; do sleep 1; i=$((i + 1)); done; [ $i -lt 40 ] || { echo "no company"; r=1; }' > "do-$c"; done
echo 'echo "covers: ROW-023 4"' > do-ROW-023-one; echo 'echo "covers: ROW-036 7"; r=1' > do-ROW-036-one
run --ask "pr-1-$H"; [ "$RC" = 0 ] || fail "exit $RC"; once 'five rows'
[ "$(sort lanes | tr '\n' ' ')" = '1 2 3 4 5 ' ] || fail "the lanes: $(cat lanes)"; grep -q '^rows: 5, [0-9]* files, ' out && ! grep -q '^one test file after another' out || fail 'what the result says of whole rows'; cs "pr-1-$H-1" > rows; [ "$(grep -c passed rows)" = 13 ] && grep -qx 'ROW-036-one failed' rows || fail "the cases: $(cat rows)"
apart ROW-031-one ROW-032-one 'a name shared'; apart ROW-032-one ROW-033-one 'a name shared'; apart ROW-031-one ROW-033-one 'tied by a third'
l=0; for c in ROW-031-one ROW-032-one ROW-033-one ROW-034-one ROW-035-one ROW-021-two ROW-022-one ROW-023-one; do x=$(line "$c" end); [ "$x" -le "$l" ] || l=$x; done
for c in ROW-036-one ROW-037-one ROW-038-one ROW-039-one ROW-040-one; do [ "$(line "$c" start)" -gt "$l" ] || fail "$c did not wait for the rows"; done
rep "pr-1-$H-1" results.txt | grep '^covers: ' > cov; [ "$(sort cov | tr '\n' ' ')" = 'covers: ROW-023 4 covers: ROW-036 7 ' ] || fail "the covers: $(cat cov)"
# the same run one after another
for c in ROW-031-one ROW-034-one ROW-035-one ROW-021-one ROW-022-one; do : > "do-$c"; done; run --ask "pr-2-$H" --together 1; [ "$RC" = 0 ] || fail "one after another: exit $RC"; once 'one after another'; cs "pr-2-$H-1" | cmp -s - rows && rep "pr-2-$H-1" results.txt | grep '^covers: ' | cmp -s - cov || fail 'rows give other results than one after another'
[ "$(awk '$5 == "start" { n++; if (n > 1) x = 1 } $5 == "end" { n-- } END { print x + 0 }' ran)" = 0 ] || fail '--together 1 ran two at once'
# a row whose runner dies after a covers: of 0
echo 'k=$(grep -c " ROW-031-one start " "$SP_T/ran"); [ "$k" = 1 ] && echo "covers: ROW-031 0" || echo "covers: ROW-031 5"' > do-ROW-031-one; echo '[ "$(grep -c " ROW-032-one start " "$SP_T/ran")" != 1 ] || { kill -9 "$PPID"; sleep 8; }' > do-ROW-032-one
run --ask "pr-3-$H"; [ "$RC" = 0 ] || fail "a dead row: exit $RC"; cs "pr-3-$H-1" | cmp -s - rows || fail 'a dead row lost a case, or brought one twice'; grep -q '^rows: 5, 1 not whole, [0-9]* files, ' out || fail 'the result does not say that a row was not whole'
for c in ROW-031-one:2 ROW-032-one:2 ROW-033-one:1 ROW-034-one:1 ROW-036-one:1; do [ "$(grep -c " ${c%:*} start " ran)" = "${c#*:}" ] || fail "a dead row: ${c%:*} ran $(grep -c " ${c%:*} start " ran) times"; done
[ "$(grep -c ' ROW-032-one end ' ran)" = 1 ] || fail 'what a dead row left at work went on beside the rest'
[ "$(rep "pr-3-$H-1" results.txt | grep '^covers: ROW-031')" = 'covers: ROW-031 5' ] || fail 'the count of a dead row stands'; : > do-ROW-031-one; : > do-ROW-032-one
# two and three environments: rows in each part, and no call for the rest where a part has none left
for n in 2 3; do sed "s/^environments: .*/environments: $n/" "$S" > x; cp x "$S"; run --ask "pr-$((n + 2))-$H"; [ "$RC" = 0 ] || fail "$n environments: exit $RC"; once "$n environments" ROW-036-one; cs "pr-$((n + 2))-$H-1" | cmp -s - rows || fail "$n environments give other results"
  [ "$(rep "pr-$((n + 2))-$H-1" results.txt | grep '^covers: ')" = "$(cat cov)" ] || fail "$n environments: the covers:"; k=0; e=0
  for u in "$L"/units/*; do [ ! -s "$u/rows/done" ] || k=$((k + 1)); ! grep -q "only\$" "$L/plan/${u##*/}" || [ ! -s "$u/rows/done" ] || [ -f "$u/rows/rest.xml" ] || e=1; done; [ "$k" -ge 2 ] && [ "$e" = 1 ] || fail "$n environments: $k parts in rows, a part with no rest: $e"; done
sed 's/^environments: .*/environments: 1/' "$S" > x; cp x "$S"
# a new work folder: the times from the reports, one of an own run, a report that cannot be read and a branch with none
mkdir old; mv work/runs/2* work/runs/9* old/; for b in $($O for-each-ref --format='%(refname)' refs/heads/vid-results/); do $O update-ref -d "$b"; done
sp_times ROW-031-one=100 ROW-032-one=100 ROW-033-one=100 ROW-034-one=90 ROW-035-one=95 ROW-021-one=50 ROW-021-two=40 ROW-022-one=80 ROW-023-one=70; mv work/runs/9* times
# br <branch> <time of its commit> <its cases file, or none>
br() { $O read-tree --empty; b=$(echo x | $O hash-object -w --stdin); $O update-index --add --cacheinfo "100644,$b,$1/results.txt"; [ "$3" = none ] || $O update-index --add --cacheinfo "100644,$($O hash-object -w "$3"),$1/cases-alpha.xml"
  $O update-ref "refs/heads/vid-results/$1" "$(GIT_COMMITTER_DATE="$2 +0000" GIT_AUTHOR_DATE="$2 +0000" sp_git -C "$T/origin.git" commit-tree -m x "$($O write-tree)")"; }
sed 's/time="90"/time="7"/' times/cases-alpha.xml > older; printf '\001\377<<testcase\000 <testcase name=' > bad
br pr-7-aaaaaaaaaaaa-1 1700000000 "$T/times/cases-alpha.xml"; br pr-6-aaaaaaaaaaaa-1 1600000000 "$T/older"; br req-8-p1c1-1 1700000100 "$T/bad"; br grade-pr-7-aaaaaaaaaaaa-1 1700000200 none
mkdir -p work/runs/20200101T000000Z-1; echo '<testsuites><testcase file="tests/files/f2.sh" name="ROW-035-one" time="60"/></testsuites>' > work/runs/20200101T000000Z-1/cases-alpha.xml
run --ask "pr-6-$H"; [ "$RC" = 0 ] || fail "a new work folder: exit $RC"; once 'a new work folder'; cs "pr-6-$H-1" | cmp -s - rows || fail 'a new work folder gives other results'
[ "$(cut -f2,3 "$L/rowable" 2>/dev/null | sed 's|tests/files/||' | sort | tr '\t\n' '= ')" = 'a.sh=90 data.sh=80 f1.sh=90 f2.sh=60 m1.sh=100 m2.sh=100 m3.sh=100 sub/a.sh=70 ' ] && [ "$(cat "$L"/units/1/rows/[1-5].files | wc -l | tr -d ' ')" = 8 ] || fail "the times of the reports: $(cat "$L/rowable")"; mv times work/runs/99990101T000000Z-1
# a stop, with the rows at work
for c in ROW-034-one ROW-035-one; do echo 'echo $$ >> "$SP_T/hung"; sleep 300 & echo $! >> "$SP_T/hung"; wait' > "do-$c"; done; rm -f ran; d=$(sh "$R" start --setup "$S" --commit "$SP_C" --engines alpha --select "$Q" --ask "pr-9-$H")
i=0; until [ "$(cat hung 2>/dev/null | grep -c .)" -ge 4 ] || [ $i -ge 60 ]; do sleep 1; i=$((i + 1)); done; sh "$R" stop "$d"; RC=0; sh "$R" wait "$d" > out || RC=$?; [ "$RC" = 3 ] && [ "$i" -lt 60 ] || fail "the stop: exit $RC"
for p in $(cat hung); do ! kill -0 "$p" 2>/dev/null || fail "a row's process $p outlived the stop"; done; grep -qx 'leftovers: none' out || fail 'the stop left something'
echo 'run-rows: ok'
