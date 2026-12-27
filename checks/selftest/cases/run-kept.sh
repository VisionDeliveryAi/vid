#!/bin/sh
# Purpose: selftest case — after a change to test files alone, only those run (devagent/test-manager/run.sh), on the fixture project with split: files. A changed test, one that
# did not pass before and a new file run, whole; the others' cases and their covers: come from the report before, which the new one names, kept:. A changed test that
# now fails is reported failed. A report that itself kept something is never the base, and a fault run's copy leads to the head run it was made from. The whole
# selection runs, the log saying why, after a product file's, a helper's, or a merge's change, a deleted test, a changed file another names, a changed record,
# environment script or ticket, for another selection or engine, with no --ticket, with --whole, with no split: line; and again after a row with no case, or a
# new file that gives none. Numbers of environments and what ViD said since change nothing, nor does LANE in a command. A red run names each row, and each transition, no
# case name holds. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh — the script it runs
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
R=$(cd "$CHECKS/.." && pwd -P)/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); L=''
# what the case started is stopped by its recorded id alone
trap 'for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; rm -rf "$T"' EXIT
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "run-kept: $*" >&2; cat "$T/out" "$T/ran" >&2 2>/dev/null || true; grep 'nothing kept' "$L/log" >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; S=$T/work/split.txt; O="git -C $T/origin.git"; mkdir -p work/env work/tickets
echo 'exec sh -c "$1"' > work/env/go.sh; sed -e 's/^environments: .*/environments: 1/' -e "s|^run: .*|run: SP_LANE=\$LANE; sh \"$T/work/env/go.sh\" \"sh tests/runner.sh\"|" "$S" > x; cp x "$S"
printf '## Header\n- kind: step\n## Rows\n> ROW-031 | orders\n> ROW-032 | stock\n> ROW-033 | parts\n> ROW-034 | invoices\n> ROW-035 | none\n> ROW-036 | a journey, transitions: 1. in 2. out\n' > work/tickets/5-plain.md
new() { sed "s/^# case .*/# case $2/" tpl > "dev/tests/files/$1.sh"; }; cp dev/tests/files/data.sh tpl; new orders ROW-031-one; new stock ROW-032-one; new parts ROW-033-one; ( cd dev && git checkout -q -b step )
push() { ( cd dev && git add -A && sp_git commit -qm "$1" && git push -q origin HEAD:step ); C=$(git -C dev rev-parse HEAD); H=$(printf %.12s "$C"); }
edit() { echo "# $1" >> "dev/tests/files/$1.sh"; }
E=alpha; Q='ROW-031|ROW-032|ROW-033'; TI='--ticket 5'
run() { rm -f ran envs; RC=0; sh "$R" run --setup "$S" --ask "pr-1-$H" --commit "$C" --select "$Q" --engines "$E" $TI "$@" > out 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "exit $RC"; I=$(sed -n 's|^pushed vid-results/||p' out); L=$(ls -d work/runs/2* | grep -v '+' | tail -n 1); }
did() { awk '$5 == "start" { print $3 }' ran | sort -u | sed 's|.*/||; s/\.sh$//' | tr '\n' ' '; }
rep() { $O show "vid-results/$I:$I/$1"; }
res() { rep cases-alpha.xml | tr '<' '\n' | sed -n "s/^testcase.* name=\"$1\".*\\/>.*/passed/p; s/^testcase.* name=\"$1\".*[^\\/]>.*/failed/p"; }
# kept <what ran> <base> <cases> <files>; whole <why, as the log says it>
kept() { [ "$(did)" = "$1 " ] || fail "$5: ran $(did), not $1"; k=$(rep results.txt | grep '^kept: ') || fail "$5: no kept: line"; w=$(for f in $1; do printf ', tests/files/%s.sh' "$f"; done | sed 's/^, //')
  [ "$k" = "kept: $2 — $3 cases of $4 test files that did not change; run here: $w" ] || fail "$5: $k"; grep -qxF "$k" out || fail "$5: the result does not say it"; }
whole() { ! rep results.txt | grep -q '^kept: ' || fail "$1: a kept: line"; [ "$(did)" = "${2:-orders parts stock} " ] || fail "$1: ran $(did)"; [ -z "$1" ] || grep -q "nothing kept, the whole selection runs: .*$1" "$L/log" || fail "the log does not say why: $1"; B=$I; }
echo 'echo "covers: ROW-032 7"' > do-ROW-032-one; echo 'r=1' > do-ROW-033-one
push one; run; whole 'no earlier whole report'; [ "$(res ROW-033-one)" = failed ] || fail 'the scene: parts did not fail'
# a changed test, which now fails, and one that had not passed; numbers of environments and what ViD said since change nothing
sed 's/^environments: 1/environments: 2/' "$S" > x; cp x "$S"; printf 'measured: 3 100 x\n' >> "$S"; printf '## What ViD said since\nmore\n' >> work/tickets/5-plain.md
rm do-ROW-033-one; echo 'r=1' > do-ROW-031-one; edit orders; push two; run; kept 'orders parts' "$B" 1 1 'a changed test'
[ "$(res ROW-031-one)" = failed ] && [ "$(res ROW-033-one)" = passed ] && [ "$(res ROW-032-one)" = passed ] && [ "$(rep cases-alpha.xml | grep -c '<testcase')" = 3 ] && rep results.txt | grep -qx 'covers: ROW-032 7' && rep results.txt | grep -qx "commit: $C" || fail 'the report is not whole, or an old result stands'
# the base is never a report that kept something; a count of a file that ran again is the new one alone
rm do-ROW-031-one do-ROW-032-one; edit stock; push three; run; whole 'no file of it is unchanged'; edit stock; push four; run; kept stock "$B" 2 2 'one of three'; ! rep results.txt | grep -q '^covers: ' || fail 'an old count stands'
edit orders; push five; run; kept 'orders stock' "$B" 1 1 'the base is not the report that kept'
# after each of these the whole selection runs
for x in 'product|product.txt is no test file|echo good >> dev/product.txt' 'helper|tests/runner.sh is no test file|echo "# x" >> dev/tests/runner.sh' 'deleted|tests/files/data.sh is no test file|rm dev/tests/files/data.sh' \
  'named|notes.md names tests/files/orders.sh|sp_named' 'script|a script of the record changed|echo "# x" >> work/env/go.sh; edit orders' 'record|the record changed|sed "s/^case-limit: .*/case-limit: 50/" $S > x; cp x $S; edit orders' \
  'ticket|the ticket changed|sed "s/| stock/| the stock/" work/tickets/5-plain.md > x; cp x work/tickets/5-plain.md; edit orders' 'merge|a merge since|sp_merge'; do
  sp_named() { echo 'see orders' > dev/notes.md; push named; run; whole 'notes.md gave no case'; edit orders; }
  sp_merge() { ( cd dev && git checkout -q -b other && echo "# m" >> tests/files/stock.sh && git add -A && sp_git commit -qm m && git checkout -q step && echo "# n" >> tests/files/parts.sh && git add -A && sp_git commit -qm n && sp_git merge -q --no-edit other ); echo '# o' >> dev/tests/files/parts.sh; }
  n=${x%%|*}; y=${x#*|}; w=${y%%|*}; eval "${y#*|}"; push "$n"; run; whole "$w"; [ "$n" != named ] || { rm dev/notes.md; push un; run; whole 'no test file'; }; done
edit orders; push six; run --whole; whole ''; edit orders; push seven; TI=''; run; whole 'no --ticket'; TI='--ticket 5'; edit orders; push eight; E='alpha beta'; run; whole 'has no beta'; E=alpha
grep -v '^split:' "$S" > x; cp "$S" y; cp x "$S"; edit orders; push nine; run; whole ''; cp y "$S"
# scripts of the record that cannot be told: the work folder named alone, or a variable of the command's own
for x in "( cd $T/work \&\& sh env/go.sh true ) \&\& sh tests/runner.sh" "V=$T/work; sh \"\$V/env/go.sh\" \"sh tests/runner.sh\""; do sed "s|^run: .*|run: $x|" y > "$S"; edit orders; push told; run; whole 'the scripts of the record cannot be told'; done; cp y "$S"
# another selection; a row with no case at all: what changed runs, and then the whole; a new file; one with no case
edit orders; push ten; Q="$Q|ROW-034"; run; whole 'another selection'; edit orders; push eleven; run; whole 'ROW-034 has no case in alpha'; [ "$(grep -c ' ROW-031-one start ' ran)" = 2 ] || fail 'a row with no case'
new invoices ROW-034-one; push twelve; run; kept invoices "$B" 3 3 'a new file'; [ "$(res ROW-034-one)" = passed ] || fail 'the new file'
new invoices ROW-034-one; edit invoices; push thirteen; run --whole; whole '' 'invoices orders parts stock'; echo '# nothing' > dev/tests/files/plain.sh; push fourteen; run; whole 'tests/files/plain.sh gave no case' 'invoices orders parts stock'
# a fault run in between: its copy is the newest report, the run behind it the head run
( cd dev && echo bad > product.txt && git diff > "$T/work/p.patch" && git checkout -q product.txt ); printf 'ROW-031\tp.patch\tROW-032\tROW-031|ROW-032\n' > work/list; sh "$R" run --setup "$S" --ask "pr-1-$H" --commit "$C" --faults work/list > out 2>&1 || fail 'the fault run'
edit parts; push fifteen; run; kept parts "${B%-*}-2" 3 3 'after a fault run'
# the red run names what no case name holds
new trip ROW-036-T1; push sixteen; sh "$R" run --setup "$S" --ask red-5 --commit "$C" --select 'ROW-031|ROW-035|ROW-036' --ticket 5 --line 'rows: ROW-031 ROW-035 ROW-036' > out 2>&1 || fail 'the red run'
[ "$(grep '^no case named ' out | tr '\n' ' ')" = 'no case named ROW-035 no case named ROW-036-T2 ' ] || fail 'the red run does not name what has no case'
! sh "$R" run --setup "$S" --here dev --ticket 5 > out 2>&1 && grep -q 'red run and the head run alone' out || fail 'an own run took --ticket'
echo 'run-kept: ok'
