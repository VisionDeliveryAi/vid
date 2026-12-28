#!/bin/sh
# Purpose: selftest case — a test that failed while other test environments were up (devagent/test-manager/run.sh), on the fixture project with split: files. In a head
# run that used a helper, its test file runs once more by the run itself, after the helpers. Every case of the first run passes then: the file's second
# results stand, the report's again: line and first-<engine>.xml keep the first. One fails again, another case fails, or one is missing the second time: the
# file's first results stay, whole. A rule row's covers: count is the one of the results that stand. The second such file on this project makes the analyst due. More than three failed files, a red run, a fault run and a file of the
# record's alone: line: nothing is run again; an own run runs it again as a head run does, when it holds at most half of the test time (run-rows-own); nor a third time when the second run gave no report. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P)
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-again: $*" >&2; cat "$T/out" "$T/ran" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/split.txt; O="git -C $T/origin.git"; H=$(printf %.12s "$SP_C"); sed 's/^environments: .*/environments: 2/' "$S" > x; cp x "$S"
sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=300 ROW-023-one=300
run() { rm -f ran envs drop-*; RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --engines alpha "$@" > out 2>&1 || RC=$?; [ "$(grep '^up ' envs | cut -d' ' -f2 | sort -u | wc -l | tr -d ' ')" = 2 ] || fail "$2: not two environments"; }
show() { $O show "vid-results/$1:$1/$2" 2>/dev/null; }
st() { show "$1" "${3:-cases-alpha.xml}" | tr '<' '\n' | sed -n "s/^testcase.* name=\"$2\".*\\/>.*/passed/p; s/^testcase.* name=\"$2\".*[^\\/]>.*/failed/p"; }
again() { show "$1" results.txt | grep '^again: ' || true; }; ran_() { grep -c " $1 start " ran || true; }
Q='ROW-021|ROW-022|ROW-023'; A=tests/files/a.sh
# two environments up before the file with the longest time goes on; nth <case> <k>: the case fails the first k times it runs
comp='i=0; until [ "$(grep "^up " "$SP_T/envs" | cut -d" " -f2 | sort -u | wc -l)" -ge 2 ] || [ $i -ge 55 ]; do sleep 1; i=$((i + 1)); done'; echo "$comp" > do-ROW-021-one
nth() { echo "[ \"\$(grep -c ' $1 start ' \"\$SP_T/ran\")\" -gt $2 ] || { echo 'no room'; r=1; }" > "do-$1"; }
# it passes by itself
nth ROW-021-two 1; run --ask "pr-1-$H" --select "$Q"; I=pr-1-$H-1; [ "$RC" = 0 ] && [ "$(st "$I" ROW-021-two)" = passed ] && [ "$(st "$I" ROW-021-one)" = passed ] || fail "fails in company, passes alone: exit $RC, $(st "$I" ROW-021-two)"
[ "$(again "$I")" = "again: alpha $A — 1 failed beside other environments, 0 by itself" ] && [ "$(st "$I" ROW-021-two first-alpha.xml)" = failed ] || fail "the first result is not kept: $(again "$I")"
[ "$(ran_ ROW-021-one)" = 2 ] && [ "$(ran_ ROW-022-one)" = 1 ] || fail 'more than the failed file ran again'; grep -qx "again: alpha $A — 1 failed beside other environments, 0 by itself" out && ! grep -q '^analyst due' out || fail 'the result'
[ "$(show "$I" cases-alpha.xml | grep -c '<testcase')" = 4 ] || fail 'the report does not hold each case once'
# the second time on this project
run --ask "pr-2-$H" --select "$Q"; [ "$(st "pr-2-$H-1" ROW-021-two)" = passed ] && grep -qx "analyst due: again $A" out || fail 'the second time, no analyst is due'
# it fails again
nth ROW-021-two 9; run --ask "pr-3-$H" --select "$Q"; I=pr-3-$H-1; [ "$RC" = 0 ] && [ "$(st "$I" ROW-021-two)" = failed ] && [ "$(again "$I")" = "again: alpha $A — 1 failed beside other environments, 1 by itself" ] || fail "fails twice: $(again "$I")"
! grep -q '^analyst due: again' out || fail 'a test that fails by itself too was called one that cannot stand company'
# a rule row's covers: count goes with the results that stand: the second one's where the file's second results stand, though the first was 0, the first where they do not
two() { echo "if [ \"\$(grep -c ' $1 start ' \"\$SP_T/ran\")\" -gt 1 ]; then echo 'covers: $2 $4'; else echo 'covers: $2 $3'; r=1; fi; $5" > "do-$1"; }
two ROW-021-two ROW-021 0 3 ''; two ROW-022-one ROW-022 4 0 'r=1'; run --ask "pr-10-$H" --select "$Q"; I=pr-10-$H-1; [ "$RC" = 0 ] && [ "$(st "$I" ROW-021-two)" = passed ] && [ "$(st "$I" ROW-022-one)" = failed ] || fail "the covers: scene ($RC)"
[ "$(show "$I" results.txt | grep '^covers: ' | sort | tr '\n' ' ')" = 'covers: ROW-021 3 covers: ROW-022 4 ' ] || fail "the covers: counts do not go with the results that stand: $(show "$I" results.txt | grep '^covers: ')"; rm -f do-ROW-022-one
# another case fails the second time
nth ROW-021-two 1; echo "$comp; [ \"\$(grep -c ' ROW-021-one start ' \"\$SP_T/ran\")\" -lt 2 ] || { echo later; r=1; }" > do-ROW-021-one; run --ask "pr-4-$H" --select "$Q"; I=pr-4-$H-1
[ "$(st "$I" ROW-021-two)" = failed ] && [ "$(st "$I" ROW-021-one)" = passed ] || fail 'another case failed the second time, and the first results did not stay whole'
# a case is missing the second time
echo "$comp" > do-ROW-021-one; echo '[ "$(grep -c " ROW-021-two start " "$SP_T/ran")" -gt 1 ] || { r=1; : > "$SP_T/drop-ROW-021-one"; }' > do-ROW-021-two; run --ask "pr-5-$H" --select "$Q"; I=pr-5-$H-1
[ "$(ran_ ROW-021-two)" = 2 ] && [ "$(ran_ ROW-021-one)" = 1 ] || fail 'the scene: no case was missing'; [ "$(st "$I" ROW-021-two)" = failed ] && [ "$(st "$I" ROW-021-one)" = passed ] && [ -z "$(again "$I")" ] || fail 'a case missing the second time, and the first results did not stay'
# the second run writes no report: it is not tried a third time
echo 'k=$(grep -c " ROW-021-two start " "$SP_T/ran"); [ "$k" != 1 ] || r=1; [ "$k" != 2 ] || kill -9 "$PPID"' > do-ROW-021-two; rm -f drop-*; run --ask "pr-8-$H" --select "$Q"; I=pr-8-$H-1
[ "$(ran_ ROW-021-two)" = 2 ] && [ "$(st "$I" ROW-021-two)" = failed ] && [ -z "$(again "$I")" ] || fail 'a second run with no report was tried again, or its results stood'
# a file of the record's alone: ran with no other environment up: its failure is its own
cp "$S" y; echo "alone: $A" >> "$S"; echo "$comp" > do-ROW-022-one; cp do-ROW-022-one do-ROW-023-one; rm -f do-ROW-021-one; nth ROW-021-two 1; run --ask "pr-9-$H" --select "$Q"; I=pr-9-$H-1; [ "$(ran_ ROW-021-two)" = 1 ] && [ "$(st "$I" ROW-021-two)" = failed ] || fail 'a file that ran alone ran again'
cp y "$S"; rm -f do-ROW-022-one do-ROW-023-one; echo "$comp" > do-ROW-021-one
# four failed files; a red run; a fault run: nothing again; an own run: again, its failed file with a third of the test time
nth ROW-021-two 1; nth ROW-022-one 1; nth ROW-023-one 1; echo 'exit 1' > dev/tests/cases/ROW-007-bad.sh; ( cd dev && git add -A && sp_git commit -qm bad && git push -q origin main ); SP_C=$(git -C dev rev-parse HEAD); H=$(printf %.12s "$SP_C")
run --ask "pr-6-$H" --select "$Q|ROW-007"; [ "$(ran_ ROW-021-two)" = 1 ] && [ "$(st "pr-6-$H-1" ROW-022-one)" = failed ] || fail 'four failed files ran again'; rm -f do-ROW-022-one do-ROW-023-one
run --ask red-7 --select "$Q" --line 'rows: ROW-021 ROW-022 ROW-023'; [ "$(ran_ ROW-021-two)" = 1 ] && [ "$(st red-7-1 ROW-021-two)" = failed ] && [ -z "$(again red-7-1)" ] || fail 'a red run ran a failed test again'
git clone -q origin.git work/bu; for c in ROW-021-one=10 ROW-021-two=10 ROW-022-one=20 ROW-023-one=20; do echo "${c#*=}" > "time-${c%=*}"; done; rm -f ran envs; RC=0; sh "$R" run --setup "$S" --here work/bu --select "$Q" > out 2>&1 || RC=$?; [ "$RC" = 0 ] && [ "$(ran_ ROW-021-two)$(ran_ ROW-022-one)" = 21 ] && grep -q '^ran: .* at once, 2 environments; ' out && grep -qx "again: alpha $A — 1 failed beside other environments, 0 by itself" out && grep -q '^cases: 4 passed, 0 failed' out || fail 'an own run did not run the failed test again'; rm -f time-*
rm -f do-ROW-021-two; run --ask "pr-7-$H" --select "$Q"; (cd dev && echo bad > product.txt && git diff > "$T/work/p.patch" && git checkout -q product.txt); echo "$comp; r=1" > do-ROW-021-one
printf 'ROW-021\tp.patch\tROW-022\tROW-021|ROW-022\nROW-023\tp.patch\tROW-022\tROW-023|ROW-022\n' > work/list; rm -f ran envs; RC=0; sh "$R" run --setup "$S" --commit "$SP_C" --ask "pr-7-$H" --faults work/list > out 2>&1 || RC=$?
[ "$RC" = 0 ] && [ "$(ran_ ROW-021-one)" = 1 ] && [ -z "$(again "pr-7-$H-2")" ] && show "pr-7-$H-2" faults/ROW-021/cases-alpha.xml | grep -q '<failure' || fail "a fault run ran a failed test again ($RC)"
echo 'run-again: ok'
