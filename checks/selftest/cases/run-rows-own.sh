#!/bin/sh
# Purpose: selftest case — an own run, --here, with its test files side by side (devagent/test-manager/run.sh), on the fixture project with split: files. With two minutes of tests or more it goes in rows, each case once,
# nothing pushed, from a frozen copy; under that, and with --together 1, one after another, from the clone as it stands. A file that fails in a row and passes by itself: its second results stand in the cases file the result
# names, again: says it, the first are kept, and the next run has it by itself; one that fails both times is failed. They run again when they hold at most half of the run's test time: over that, or with a case that has no time, none does
# and the result says seen beside others only; also of one file in two engines over two environments, counted once. A check with --whole and one engine named has that engine and one environment alone, and no such line. A second run with no report is said beside another environment too.
# An edit of the clone meanwhile reaches neither the rows nor the second run. --whole --together 5: rows, no second run, no copy. A selection in the record's select-form: is the row ids in it; any other reaches the runner as given.
# Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); L=''
# what the case started is stopped by its recorded id alone
trap 'for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-rows-own: $*" >&2; cat "$T/out" "$T/ran" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/rows.txt; O="git -C $T/origin.git"; sp_rows f1=ROW-034-one f2=ROW-035-one; cp "$S" base; F=tests/files
printf '%s\n' 'f1 nothing' 'f2 nothing' 'a nothing' 'data nothing' 'sub/a nothing' > shares; Q='ROW-021|ROW-022|ROW-023|ROW-034|ROW-035'; ALL='ROW-021-one ROW-021-two ROW-022-one ROW-023-one ROW-034-one ROW-035-one'
long() { sp_times ROW-021-one=100 ROW-021-two=100 ROW-022-one=100 ROW-023-one=100 ROW-034-one=100 ROW-035-one=100; }; long
git clone -q origin.git work/bu; REFS=$($O for-each-ref)
own() { rm -f ran envs where; RC=0; sh "$R" run --setup "$S" --here work/bu "$@" > out 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "exit $RC: $*"; L=$(ls -d work/runs/2* | grep -v '+' | tail -n 1); X=$(sed -n 's/.*nothing pushed: \([^ ]*\).*/\1/p' out); }
st() { tr '<' '\n' < "${2:-$X}" | sed -n "s/^testcase.* name=\"$1\".*\\/>.*/passed/p; s/^testcase.* name=\"$1\".*[^\\/]>.*/failed/p"; }
ran_() { grep -c " $1 start " ran || true; }; ups() { grep '^up ' envs | cut -d' ' -f2 | sort -u | wc -l | tr -d ' '; }
each() { [ "$(awk '$5 == "start" { print $4 }' ran | sort | tr '\n' ' ')" = "$ALL " ] || fail "$1: not each case once"; }
inrows() { [ -s "$L/units/1/rows/done" ] || fail "$1: no rows"; }; noword() { ! grep -qE '^(again|seen beside)' out || fail "$1: a word on a second run"; }
plain() { ! ls "$L"/units/*/rows/n > /dev/null 2>&1 && [ "$(awk '$5 == "start" { n++; if (n > 1) x = 1 } $5 == "end" { n-- } END { print x + 0 }' ran)" = 0 ] || fail "$1: test files ran side by side"; }
# where it ran, its start: too: the clone itself, or its copy
echo 'pwd -P >> "$SP_T/where"' > do-start
at_() { [ "$(sort -u where)" = "$2" ] || fail "$1: it ran in $(sort -u where)"; }; clone() { at_ "$1" "$T/work/bu"; }; copy() { at_ "$1" "$T/$L/checkout"; }
echo 'pwd -P >> "$SP_T/where"' > do-ROW-021-one; for c in $ALL; do echo 10 > "time-$c"; done
# 1: in rows from two minutes on, from a copy; under them, and with --together 1, one after another in the clone
own --select "$Q"; inrows 'an own run'; each 'an own run'; copy 'an own run'; noword 'an own run'; grep -q '^rows: 5, 5 files, ' out && ! grep -q '^one test file after another' out || fail 'the result does not say what went in rows'
[ "$($O for-each-ref)" = "$REFS" ] || fail 'an own run pushed'; [ -z "$(git -C work/bu status --porcelain)" ] || fail 'an own run changed the clone'
own --select "$Q" --together 1; plain '--together 1'; each '--together 1'; clone '--together 1'
sp_times ROW-021-one=20 ROW-021-two=20 ROW-022-one=20 ROW-023-one=20 ROW-034-one=20 ROW-035-one=19; own --select "$Q"; plain 'a short run'; each 'a short run'; clone 'a short run'
grep -qx 'one test file after another: alpha — 119 s of tests that may stand side by side, under 120' out || fail 'a short run does not say why it has no rows'; long
# 2: one that fails in company alone, one that fails by itself too
once_() { echo "[ \"\$(grep -c ' $1 start ' \"\$SP_T/ran\")\" -gt ${2:-1} ] || r=1" > "do-$1"; }
once_ ROW-034-one; echo r=1 > do-ROW-023-one; own --select "$Q"; inrows 'two that failed'
[ "$X" = "$T/$L/cases-alpha.xml" ] && [ "$(st ROW-034-one)" = passed ] && [ "$(st ROW-023-one)" = failed ] && [ "$(st ROW-021-two)" = passed ] || fail 'the wrong results stand'
[ "$(st ROW-034-one "$L/first-alpha.xml")" = failed ] || fail 'the first results are not kept'; grep -q '^cases: 5 passed, 1 failed' out || fail 'the count is not that of the results that stand'
grep '^again: ' out | sort > ag; printf 'again: alpha %s — 1 failed beside other tests, %s by itself\n' $F/f1.sh 0 $F/sub/a.sh 1 | cmp -s - ag || fail "the lines: $(cat ag)"
[ "$(ran_ ROW-034-one)$(ran_ ROW-023-one)$(ran_ ROW-021-one)" = 221 ] && ! grep -q '^seen beside' out || fail 'not each failed file once more, or more than those'
rm -f do-ROW-034-one do-ROW-023-one; own --select "$Q"; [ "$(cat work/again-seen)" = $F/f1.sh ] && inrows 'the next run' && ! cat "$L"/units/1/rows/[1-5].files | grep -qx $F/f1.sh || fail 'the next run has it in a row again'; each 'the next run'
# 3: how much runs again
seen() { grep -qxF "seen beside others only: $2 test files failed and were not run again ($T/$L/failed); run the one you turn to first with --whole, in the engine it failed in (--engines), before you look for its cause" out && ! grep -q '^again: ' out && [ "$(tr '\t\n' ' ;' < "$L/failed")" = "$3" ] || fail "$1: the result, or its list: $(cat "$L/failed")"; }
rm -f work/again-seen; once_ ROW-034-one; echo 51 > time-ROW-034-one; own --select "$Q"; inrows 'over half'; each 'over half'; seen 'over half' 1 "alpha $F/f1.sh;"; [ "$(st ROW-034-one)" = failed ] && [ ! -s work/again-seen ] || fail 'over half: the first result does not stand'
echo 50 > time-ROW-034-one; own --select "$Q"; [ "$(ran_ ROW-034-one)" = 2 ] && [ "$(st ROW-034-one)" = passed ] || fail 'just half did not run again'
rm -f work/again-seen; echo 10 > time-ROW-034-one; : > time-ROW-022-one; own --select "$Q"; each 'a case with no time'; seen 'a case with no time' 1 "alpha $F/f1.sh;"; echo 10 > time-ROW-022-one
# one file in two engines, over two environments
sed 's/^environments: .*/environments: 2/' base > "$S"; sp_times ROW-034-one=300; comp='i=0; until [ "$(grep "^up " "$SP_T/envs" | cut -d" " -f2 | sort -u | wc -l)" -ge 2 ] || [ $i -ge 55 ]; do sleep 1; i=$((i + 1)); done'
two() { own --select ROW-034 --engines 'alpha beta'; [ "$(ups)" = 2 ] || fail "$1: not two environments"; }
echo "$comp; r=1" > do-ROW-034-one; two 'both engines'; [ "$(ran_ ROW-034-one)" = 2 ] || fail 'both engines: it ran again'; seen 'both engines' 1 "alpha $F/f1.sh;beta $F/f1.sh;"
echo "$comp; [ \"\$ENGINE\" != beta ] || r=1" > do-ROW-034-one; two 'the second engine'; [ "$(grep '^again: ' out)" = "again: beta $F/f1.sh — 1 failed beside other environments, 1 by itself" ] && [ "$(ran_ ROW-034-one)" = 3 ] || fail 'the second engine alone: its file, and that alone, did not run again'
echo '[ "$ENGINE" != beta ] || r=1' > do-ROW-034-one; own --select ROW-034 --engines beta --whole; [ "$(cut -d' ' -f2 ran | sort -u)" = beta ] && [ "$(ups)$(ran_ ROW-034-one)" = 11 ] && [ "$(st ROW-034-one)" = failed ] || fail 'the check of one file in its engine'; noword 'the check of one file'
echo "$comp; [ \"\$ENGINE\" != beta ] || { r=1; [ \"\$(grep -c ' beta .* start ' \"\$SP_T/ran\")\" -lt 2 ] || kill -9 \"\$PPID\"; }" > do-ROW-034-one; two 'a second run with no report'
[ "$(grep '^again: ' out)" = "again: beta $F/f1.sh — 1 failed beside other environments, no whole result by itself" ] && [ "$(st ROW-034-one "$T/$L/cases-beta.xml")$(st ROW-034-one "$L/first-beta.xml")" = failedfailed ] && [ ! -s work/again-seen ] || fail 'a second run with no report'
cp base "$S"; long
# 4: an edit of the clone while the run is on
echo changed > work/bu/product.txt; echo 'pwd -P >> "$SP_T/where"; echo later > "$SP_T/work/bu/product.txt"; : > "$SP_T/edited"' > do-ROW-021-one
echo 'i=0; until [ -f "$SP_T/edited" ] || [ $i -ge 40 ]; do sleep 1; i=$((i + 1)); done; cat product.txt >> "$SP_T/saw"; [ "$(grep -c " ROW-034-one start " "$SP_T/ran")" -gt 1 ] || r=1' > do-ROW-034-one
own --select "$Q"; inrows 'an edit meanwhile'; [ "$(cat work/bu/product.txt) $(tr '\n' ' ' < saw)" = 'later changed changed ' ] || fail "an edit meanwhile reached the run: $(cat saw)"; git -C work/bu checkout -q product.txt
# 5: the set-up's own
rm -f work/again-seen; echo 'pwd -P >> "$SP_T/where"' > do-ROW-021-one; once_ ROW-034-one; own --select "$Q" --whole --together 5; inrows '--whole --together 5'; each '--whole --together 5'; clone '--whole --together 5'; noword '--whole --together 5'; [ "$(st ROW-034-one)" = failed ] && [ ! -d "$L/checkout" ] || fail '--whole --together 5: its first result does not stand'
rm -f do-ROW-034-one
# 6: the selection in the record's form
echo 'echo "$SELECTION" >> "$SP_T/given"; case $SELECTION in */*) SELECTION=ROW-021 ;; "rows: "*" end") SELECTION=${SELECTION#rows: }; SELECTION=$(echo "${SELECTION% end}" | tr " " "|") ;; *) SELECTION=ROW-021 ;; esac; exec sh tests/runner.sh' > work/run.sh
{ sed 's|^run: .*|run: sh "$SP_T/work/run.sh"|' base; echo 'select-form: rows: <words> end'; } > "$S"; W='ROW-021 ROW-022 ROW-023 ROW-034 ROW-035'
own --select "$W"; inrows 'the ids alone'; cat "$L"/units/1/rows/[1-5].files > ids; [ "$(sort -u given)" = "rows: $W end" ] || fail "the ids alone: $(cat given)"; rm -f given
own --select "rows: $W end"; inrows 'the form around ids'; each 'the form around ids'; cat "$L"/units/1/rows/[1-5].files | cmp -s - ids && [ "$(sort -u given)" = "rows: $W end" ] || fail "the form around ids: $(cat given)"
for w in '-x 1' "rows: ROW-021 $F/a.sh end" 'rows: about/prices end'; do rm -f given; own --select "$w"; [ "$(cat given)" = "$w" ] || fail "'$w' reached the runner as: $(cat given)"; plain "$w"; clone "$w"; done
echo 'run-rows-own: ok'
