#!/bin/sh
# Purpose: selftest case — where test files do not go side by side (devagent/test-manager/run.sh), on the fixture project with split: files. One after another as ever: a record with no
# together:, one with none, or with no measured:, a shares: that fails, that does not end or that puts all in one row, under two minutes for the rows, --together 1, --whole, a red and a
# fault run, and the short run after a change to test files alone; where a part of a run that may go in rows does not, the result says why, once a reason: a shares: that gave nothing, no measured:, no known time, too little, all in one row, rows with no whole report; elsewhere it says nothing. Rows that all count for nothing are said too. An own run goes in rows as a head run does (run-rows-own); --whole --together 5 makes them there whatever
# the time and with no measured:. Four files that fail in rows, in one environment, run again by themselves, each named in again:; those that pass then are alone the next time, the one that
# failed again goes back in a row; the covers: count of 0 of a first run gives way to the second's; a second run with no report is said and the first stands. The result says what went
# in rows and what by itself, and sort due: when nobody has sorted much of it. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); L=''
# what the case started is stopped by its recorded id alone
trap 'for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-rows-not: $*" >&2; cat "$T/out" "$T/ran" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/rows.txt; O="git -C $T/origin.git"; sp_rows f1=ROW-034-one f2=ROW-035-one; cp "$S" base
printf '%s\n' 'f1 nothing' 'f2 nothing' 'a nothing' 'data nothing' 'sub/a nothing' > shares; cp shares free; Q='ROW-021|ROW-022|ROW-023|ROW-034|ROW-035'
long() { sp_times ROW-021-one=100 ROW-021-two=100 ROW-022-one=100 ROW-023-one=100 ROW-034-one=100 ROW-035-one=100; }; long
mkdir -p work/tickets; printf '## Header\n- kind: step\n## Rows\n> ROW-021 | a\n> ROW-022 | b\n> ROW-023 | c\n> ROW-034 | d\n> ROW-035 | e\n' > work/tickets/5-plain.md
run() { rm -f ran envs; RC=0; sh "$R" run --setup "$S" "$@" > out 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "exit $RC: $*"; L=$(ls -d work/runs/2* | grep -v '+' | tail -n 1); }
head_() { i=$1; shift; run --ask "pr-$i-$H" --commit "$SP_C" --select "$Q" --engines alpha "$@"; }
rows() { [ -s "$L/units/1/rows/done" ] || fail "$1: no rows"; }
plain() { ! ls "$L"/units/*/rows/n > /dev/null 2>&1 && [ "$(awk '$5 == "start" { n++; if (n > 1) x = 1 } $5 == "end" { n-- } END { print x + 0 }' ran)" = 0 ] || fail "$1: test files ran side by side"
  if [ -n "${2:-}" ]; then grep -qx "one test file after another: $2" out || fail "$1: the result does not say why"; else ! grep -q '^one test file after another' out || fail "$1: a word nobody asked for"; fi; cp base "$S"; }
head_ 1 --ticket 5; rows 'the scene'; [ "$(grep -c ' start ' ran)" = 6 ] || fail 'the scene: not each case once'
( cd dev && echo '# x' >> tests/files/f1.sh && echo '# x' >> tests/files/f2.sh && git add -A && sp_git commit -qm two && git push -q origin main ); OC=$SP_C; OH=$H; SP_C=$(git -C dev rev-parse HEAD); H=$(printf %.12s "$SP_C")
head_ 1 --ticket 5; $O show "vid-results/pr-1-$H-1:pr-1-$H-1/results.txt" | grep -q '^kept: ' || fail 'the scene: nothing was kept'; plain 'the short run after a change to test files alone'; SP_C=$OC; H=$OH
grep -v '^together:' base > "$S"; head_ 2; plain 'no together:'; sed 's/^together: .*/together: none — why/' base > "$S"; head_ 3; plain 'together: none'; grep -v '^measured:' base > "$S"; head_ 4; plain 'no measured:' 'the record has no measured:'
sed 's/^shares: .*/shares: exit 3/' base > "$S"; head_ 5; plain 'a failing shares:' "the record's shares: failed, exit 3"
sed 's/^shares: .*/shares: sleep 60/' base > "$S"; VID_SHARES_SECONDS=2; export VID_SHARES_SECONDS; head_ 6; plain 'an endless shares:' "the record's shares: ran past its limit, 2s"; unset VID_SHARES_SECONDS
sed 's/nothing/model/' free > shares; head_ 7; plain 'all in one row' 'alpha — all that may stand side by side use the same thing, or it is one file'; sed 's/nothing/everything/' free > shares; head_ 11; plain 'no known time' 'alpha — no test file that may stand beside another has a known time'; cp free shares; head_ 8 --together 1; plain '--together 1'; head_ 9 --whole; plain '--whole'
run --ask red-5 --commit "$SP_C" --select "$Q" --line 'rows: ROW-021 ROW-022 ROW-023 ROW-034 ROW-035'; plain 'a red run'
( cd dev && echo bad > product.txt && git diff > "$T/work/p.patch" && git checkout -q product.txt ); printf 'ROW-021\tp.patch\tROW-022\t%s\n' "$Q" > work/list; run --ask "pr-1-$H" --commit "$SP_C" --faults work/list; plain 'a fault run'
git clone -q origin.git work/bu; run --here work/bu --select "$Q"; rows 'an own run'; sp_times ROW-021-one=20 ROW-021-two=20 ROW-022-one=20 ROW-023-one=20 ROW-034-one=20 ROW-035-one=19; head_ 10; plain 'too little for rows' 'alpha — 119 s of tests that may stand side by side, under 120'
sp_times ROW-021-one=20 ROW-021-two=20 ROW-022-one=20 ROW-023-one=20 ROW-034-one=20 ROW-035-one=20; echo 'rm -f "$SP_T/do-start"; exit 1' > do-start; head_ 12; rows 'as much as rows need, after a start that failed'; [ ! -f do-start ] || fail 'the start did not fail once'; ! grep -q '^one test file after another' out || fail 'rows, and a reason for none'
grep -v '^measured:' base > "$S"; run --here work/bu --select "$Q" --whole --together 5; rows 'an own run told to'; cp base "$S"
# rows that all die, and rows whose rest gives no whole report either
long; for c in ROW-021-one ROW-022-one ROW-023-one ROW-034-one ROW-035-one; do echo "[ \"\$(grep -c ' $c start ' \"\$SP_T/ran\")\" -gt 1 ] || kill -9 \"\$PPID\"" > "do-$c"; done
head_ 13; grep -q '^rows: 5, 5 not whole, 0 files, 0.0 minutes of tests; by themselves: 5 files, ' out && ! grep -q '^one test file after another' out || fail 'rows that all died are not said'; rm -f do-*
echo '[ "$(grep -c " ROW-034-one start " "$SP_T/ran")" -gt 2 ] || kill -9 "$PPID"' > do-ROW-034-one; head_ 14; [ "$(grep -c '^one test file after another: ' out)" = 1 ] && grep -qx 'one test file after another: alpha — its rows gave no whole report' out && ! grep -q '^rows: ' out || fail 'rows with no whole report'; rm -f do-*
# four that fail in company
show() { $O show "vid-results/pr-$i-$H-1:pr-$i-$H-1/$1" 2>/dev/null; }; ran_() { grep -c " $1 start " ran || true; }; F=tests/files
st() { show "${2:-cases-alpha.xml}" | tr '<' '\n' | sed -n "s/^testcase.* name=\"$1\".*\\/>.*/passed/p; s/^testcase.* name=\"$1\".*[^\\/]>.*/failed/p"; }
in_() { cat "$L"/units/1/rows/[1-5].files | sort | tr '\n' ' '; }; long
once_() { echo "k=\$(grep -c ' $1 start ' \"\$SP_T/ran\"); [ \"\$k\" -gt 1 ] || r=1; $2" > "do-$1"; }
once_ ROW-034-one 'if [ "$k" = 1 ]; then echo "covers: ROW-034 0"; else echo "covers: ROW-034 3"; fi'; once_ ROW-035-one ''; once_ ROW-022-one ''; echo r=1 > do-ROW-023-one
head_ 20; show results.txt | grep '^again: ' | sort > ag; printf 'again: alpha %s — 1 failed beside other tests, %s by itself\n' $F/data.sh 0 $F/f1.sh 0 $F/f2.sh 0 $F/sub/a.sh 1 | cmp -s - ag || fail "four that failed in rows: $(cat ag)"
[ "$(st ROW-034-one)" = passed ] && [ "$(st ROW-034-one first-alpha.xml)" = failed ] && [ "$(st ROW-023-one)" = failed ] && [ "$(st ROW-021-one)" = passed ] || fail 'the wrong results stand'
[ "$(ran_ ROW-034-one)$(ran_ ROW-035-one)$(ran_ ROW-022-one)$(ran_ ROW-023-one)$(ran_ ROW-021-one)" = 22221 ] || fail 'not each failed file once more, or more than those'
[ "$(show results.txt | grep '^covers: ')" = 'covers: ROW-034 3' ] || fail "the count of the first run stands: $(show results.txt | grep '^covers: ')"
[ "$(tr '\n' ' ' < work/again-seen)" = "$F/data.sh $F/f1.sh $F/f2.sh " ] && ! grep -q '^analyst due: again' out || fail 'again-seen, or an analyst at the first time'
rm -f do-*; head_ 21; [ "$(in_)" = "$F/a.sh $F/sub/a.sh " ] || fail "the next time in rows: $(in_)"; grep -q '^rows: 2, 2 files, [0-9.]* minutes of tests; by themselves: 3 files, [0-9.]* minutes, of them 0 that nobody has sorted, 0.0$' out && ! grep -q '^sort due' out || fail 'what the result says of the rows'
rm -f work/again-seen; echo 'k=$(grep -c " ROW-034-one start " "$SP_T/ran"); [ "$k" != 1 ] || r=1; [ "$k" != 2 ] || kill -9 "$PPID"' > do-ROW-034-one; head_ 22
[ "$(show results.txt | grep '^again: ')" = "again: alpha $F/f1.sh — 1 failed beside other tests, no whole result by itself" ] && [ "$(st ROW-034-one)" = failed ] && [ -n "$(show first-alpha.xml)" ] && [ "$(ran_ ROW-034-one)" = 2 ] && [ ! -s work/again-seen ] || fail 'a second run with no report'
rm -f do-*; grep -v '^a ' free > shares; echo 700 > time-ROW-021-one; head_ 23; grep -qx 'sort due: 1 files' out && grep -q ', of them 1 that nobody has sorted, 11.7$' out && [ "$(cat "$L/unsorted")" = "$F/a.sh" ] || fail 'much that nobody has sorted calls for nothing'
echo 'a everything' >> shares; head_ 24; grep -q '^rows: 4, 4 files, ' out && ! grep -q '^sort due' out || fail 'a file that is sorted calls for a sort'
echo 'run-rows-not: ok'
