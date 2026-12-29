#!/bin/sh
# Purpose: selftest case — what a report says of the speed (AUTO-START R2; devagent/test-manager/run.sh), on the fixture project with rows of test files. A head report and a close's part hold a speed:
# line a feature that has a state, and took:, and the contract's check finds no fault in them. Rows that ran whole: on, with their number, but never in place of a due that no setup pass has seen; test files nobody has sorted, and a shares: that fails: due, with the
# words; rows not whole: due only at the second long run in a row. A due that three setup passes did not mend is stuck, with their number and last day; with a limit of one environment, that is said from the first report on, whatever stands. A red run, one with --together 1 and an own run
# change nothing and say nothing; a run too short says what stood. A red result stays red. Then ViD's side (R11; checks/results.sh speedk, checks/speed.sh), on the writer's toy: on, off, due and stuck said
# once each, by the DevAgent's name, in the owner's words, and again only when the state changes, off's reason too; an older report read late, one of a DevAgent no longer registered and one with no speed:
# line say nothing, take no state away, and status has one sentence for a feature with no state; a line kept by an older version is passed over; the round says it. GitHub manual says nothing and keeps nothing. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh, contract/check.sh, checks/speed.sh, checks/results.sh, checks/round.sh, checks/queue.sh — the scripts it runs
set -eu
[ -d "$CHECKS/../devagent" ] && [ -f "$CHECKS/../contract/check.sh" ] || { echo 'needs devagent/ and contract/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); R=$RT/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P)
trap 'for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 2; rm -rf "$T"' EXIT
unset DEVAGENT_ENVIRONMENTS; HOME=$T/home; mkdir "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/devagent-project.sh"
fail() { echo "speed-report: $*" >&2; cat "$T/out" "$T/rep" "$W"/speed* >&2 2>/dev/null || true; exit 1; }
sp_project; sp_split; cd "$T"; W=$T/work; O="git -C $T/origin.git"; F='side by side'; K=0
sp_rows f1=ROW-034-one f2=ROW-035-one; printf '%s\n' 'a nothing' 'data nothing' 'sub/a nothing' 'f1 nothing' 'f2 nothing' > shares; cp work/rows.txt work/dev-setup.txt; echo 'max-environments: 1' >> work/dev-setup.txt; cp work/dev-setup.txt rec
t() { for x in "$@"; do echo "${x#*=}" > "time-${x%%=*}"; done; sp_times "$@"; }
t ROW-021-one=200 ROW-021-two=100 ROW-022-one=300 ROW-023-one=300 ROW-034-one=300 ROW-035-one=200
# go <report id, less its attempt> [<option>…]: a run, its report's results.txt in rep
go() { a=$1; shift; sh "$R" run --setup "$W/dev-setup.txt" --commit "$SP_C" --engines alpha --select 'ROW-021|ROW-022|ROW-023|ROW-034|ROW-035' --ask "$a" "$@" > out 2>&1 || fail "$a failed"; $O show "vid-results/$a-1:$a-1/results.txt" > rep; }
says() { [ "$(grep "^speed: $F" rep || true)" = "${1:+speed: $F | $1}" ] || fail "$2"; }
took() { grep -qE '^took: [0-9]+ of 1400$' rep || fail "$1: no took:"; }
echo 'echo wrong; r=1' > do-ROW-035-one
go "pr-1-$H"; says 'on | 5 at once' 'rows that ran whole'; took 'a head report'; grep -qxF 'speed: several environments | off | cap' rep && [ "$(grep -c '^speed: ' rep)" = 2 ] || fail 'the limit is not said in the first report'
$O show "vid-results/pr-1-$H-1:pr-1-$H-1/cases-alpha.xml" | grep 'name="ROW-035-one"' | grep -q failure || fail 'a red result is no longer red'; rm -f do-ROW-035-one
printf 'several environments\tdue\twords\trun\n' >> work/speed; printf 'several environments\t3\t2026-01-02\tx\twords\n' > work/speed.tries
go req-31-p1c1; grep -qxF 'speed: several environments | off | cap' rep || fail 'the limit does not come before what stands'; grep -v '^max-environments: ' rec > work/dev-setup.txt; cp work/dev-setup.txt rec
go req-31-p1c3; says 'on | 5 at once' 'a close part'; took 'a close part'; grep -qxF 'speed: several environments | stuck | 3 tries, last 2026-01-02 — words' rep || fail 'stuck does not say its number and day'
# what says nothing and changes nothing
cp work/speed s; go req-31-p1c2 --together 1; ! grep -qE '^(speed|took): ' rep || fail '--together 1 speaks of speed'; go red-31 --line 'rows: ROW-021 ROW-022'; ! grep -qE '^(speed|took): ' rep || fail 'a red run speaks of speed'
git clone -q origin.git work/own; sh "$R" run --setup "$W/dev-setup.txt" --here work/own --select ROW-021 > out 2>&1 || fail 'the own run failed'; cmp -s work/speed s || fail 'one of these changed the state'
# test files that nobody has sorted; a shares: that fails
printf '%s\n' 'a nothing' 'sub/a nothing' > shares; go "pr-2-$H"; says 'due | 3 test files could not be sorted' 'files nobody has sorted'
cp shares s2; printf '%s\n' 'a nothing' 'data nothing' 'sub/a nothing' 'f1 nothing' 'f2 nothing' > shares; go req-31-p2c1; says 'due | 3 test files could not be sorted' 'a later part that ran whole takes a due away'; cp s2 shares
sed 's/^shares: .*/shares: exit 3/' rec > work/dev-setup.txt; go "pr-3-$H"; says "due | the record's shares: failed, exit 3" 'a shares: that fails'; cp rec work/dev-setup.txt; rm -f work/speed*
printf '%s\n' 'a nothing' 'data nothing' 'sub/a nothing' 'f1 nothing' 'f2 nothing' > shares
# rows not whole: a runner that dies, the first time in each run
echo '[ "$(grep -c " ROW-022-one start " "$SP_T/ran")" != 1 ] || { kill -9 "$PPID"; sleep 3; }' > do-ROW-022-one; rm -f ran; go "pr-4-$H"; grep -q ' not whole, ' out || fail 'the scene: the rows were whole'; says '' 'rows not whole, once'
rm -f ran; go "pr-5-$H"; says 'due | the tests were not whole side by side' 'rows not whole, twice'; rm -f do-*
# too short: what stood
t ROW-021-one=5 ROW-021-two=5 ROW-022-one=5 ROW-023-one=5 ROW-034-one=5 ROW-035-one=5; go "pr-6-$H"; says 'due | the tests were not whole side by side' 'a run too short'
mkdir -p posts/issues posts/prs; sh "$RT/contract/check.sh" posts auto "$T/posts" "$T/origin.git" > rep 2>&1 || fail 'the contract check'; grep -q 'M-72' rep && grep -q 'M-77' rep || fail 'the check read no report'
# ViD's side
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true; . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/tell.sh"; fail() { echo "speed-report, ViD: $*" >&2; cat "$T/out" .vid/results/speed.txt >&2 2>/dev/null; exit 1; }
rm -rf "$T/dev"; te_toy "$T/toy"; mkdir -p .vid/results; SP=$CHECKS/speed.sh; C=$(git --git-dir="$T/code.git" rev-parse main); H2=$(printf %.12s "$C"); k=0; E='several environments'; hr=8
# rep <hour> <line>…: a head report of ticket 1 made at that hour, read by ViD; said <words or -> what the round says of it now
rep() { k=$((k + 1)); Q=pr-9-$H2-$k; _h=$(printf %02d "$1"); shift; rm -rf "$T/x"; mkdir -p "$T/x/$Q"; { printf 'by: TM\ncommit: %s\nengines: alpha\n' "$C"; for l in "$@"; do printf '%s\n' "$l"; done; } > "$T/x/$Q/results.txt"; rr_cases ROW-003=pass > "$T/x/$Q/cases-alpha.xml"
  ( cd "$T/x"; git init -q; git add -A; GIT_COMMITTER_DATE="2026-12-01T$_h:00:00Z" git -c user.name=a -c user.email=a@b commit -qm r; git push -q "$T/code.git" "HEAD:refs/heads/vid-results/$Q" ); sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1; sh "$CHECKS/results.sh" read --ticket 1 --pr 9 --head "$C" > "$T/out" 2>&1 || fail 'the report was not read'; }
said() { sh "$SP" say > "$T/out" 2>&1 || fail 'say failed'; [ "$(cat "$T/out")" = "$1" ] || fail "$2: not '$1'"; }
v() { hr=$((hr + 1)); _w=$1; _y=$2; shift 2; rep "$hr" "$@"; said "$_w" "$_y"; said '' "$_y, a second time"; }
# w <words> <what> <token> <feature> <state> <why> <environments>: the same with that state kept already
w() { hr=$((hr + 1)); awk -F'\t' -v t="$3" -v f="$4" '!($1 == t && $3 == f)' .vid/results/speed.txt > "$T/sf"; printf '%s\t%s\t%s\t%s\t%s\tpr-1\t%s\n' "$3" $((1796083200 + hr * 3600)) "$4" "$5" "$6" "$7" >> "$T/sf"; cat "$T/sf" > .vid/results/speed.txt; said "$1" "$2"; said '' "$2, a second time"; }
grep -q '^devagent: ' .vid/tw/settings && fail 'the scene: a registry'; sh "$SP" status > "$T/out"; grep -qx 'speed: DevAgent, test files side by side: not known yet.' "$T/out" && grep -qx 'speed: DevAgent, several test environments: not known yet.' "$T/out" || fail 'status with no report'
v '' 'an older DevAgent'; sh "$CHECKS/queue.sh" status > "$T/out" 2>&1; [ "$(grep -c '^speed: DevAgent, .*: not known yet[.]$' "$T/out")" = 2 ] || fail 'status does not show that it is not known'; [ ! -s .vid/results/speed.txt ] || fail 'a report without lines keeps one'
printf -- '-\t1796083200\t-\t0\t-\tpr-0\t\n' > .vid/results/speed.txt; sh "$SP" status > "$T/out"; [ "$(grep -c '^speed: DevAgent, .*: not known yet[.]$' "$T/out")" = 2 ] || fail 'a line of an older version is not passed over'
printf 'devagent: Ada | lanes: devagent | stage | engineer: eng-a\n' >> .vid/tw/settings
v 'speed DevAgent Ada now runs 5 test files at once.' on "speed: $F | on | 5 at once" 'took: 700 of 3000'; ! grep -q "	-	" .vid/results/speed.txt || fail 'a line of an older version stays'; sh "$SP" status > "$T/out"; [ "$(grep -c '^speed: DevAgent Ada, several test environments: not known yet[.]$' "$T/out")$(grep -c 'not known yet' "$T/out")" = 11 ] || fail 'status beside a known state'
 w '' 'on with another number' ada "$F" on '4 at once' ''
v 'speed DevAgent Ada runs its test files one after another. Why: the tests were not whole side by side. It sets this up again before its next long run; you need do nothing.' due "speed: $F | due | the tests were not whole side by side"
w '' 'due with another why' ada "$F" due '3 test files could not be sorted' ''; hr=$((hr - 5)); rep $hr "speed: $F | on | 5 at once"; said '' 'an older report read late'; hr=$((hr + 5))
w 'speed DevAgent Ada runs its test files one after another. That is right as things stand: cfg.txt must change first.' off ada "$F" off 'needs cfg.txt' ''; w 'speed DevAgent Ada runs its test files one after another. That is right as things stand: b.txt must change first.' "off's reason" ada "$F" off 'needs b.txt' ''
w 'speed DevAgent Ada uses 1 test environment. That is right as things stand: you allow one on this computer.' 'off at the cap' ada "$E" off cap 1; w 'speed DevAgent Ada used one test environment in its last long runs. That is right as things stand: all test environments were taken (you allow 2 on this computer).' 'all taken' ada "$E" off 'all were taken (max-environments: 2)' 1
w '' 'too little memory after it' ada "$E" off 'too little memory was free' 1; w '' 'a DevAgent no longer registered' bea "$F" on '9 at once' ''
v 'speed DevAgent Ada now uses 2 test environments at once.' 'environments on' "speed: $E | on | 2 at once" 'environments: 2'; v '' 'no speed: line' 'took: 700 of 3000'; grep -q "^ada	.*	$F	off	" .vid/results/speed.txt && grep -q "^ada	.*	$E	on	" .vid/results/speed.txt || fail 'a report without lines took a state away'
printf 'Bea\tbea\n' >> .vid/tw/devagents-dropped; printf 'issue\t1\tticket\tvid: claimed bea\t2026-12-01T10:00:00Z\n' > .vid/round/read; v '' "a retiring DevAgent's, its claim on the ticket" "speed: $F | stuck | 3 tries, last 2026-12-01 — x"; grep -q '^bea.*stuck' .vid/results/speed.txt || fail 'its report is not kept under its own name'; rm .vid/tw/devagents-dropped .vid/round/read
sh "$SP" status > "$T/out"; grep -qx 'speed: DevAgent Ada now uses 2 test environments at once.' "$T/out" && grep -q '^speed: DevAgent Ada runs its test files one after another\. That is right' "$T/out" || fail 'status after them'
hr=$((hr + 1)); [ "$hr" -le 23 ] || fail 'the scene: a day has 24 hours'; rep "$hr" "speed: $F | on | 6 at once"; rd step; [ "$(grep -c '^speed DevAgent Ada now runs 6 test files at once\.$' "$T/out")" = 1 ] || fail 'the round does not say it'; rd step; ! grep -q '^speed ' "$T/out" || fail 'the round says it again'
# GitHub manual: nothing kept, nothing said
rm -f .vid/results/speed*; te_manual; k=$((k + 1)); rep 23 "speed: $F | on | 7 at once" || :; [ ! -s .vid/results/speed.txt ] || fail 'GitHub manual keeps a DevAgent state'; said '' 'GitHub manual'; sh "$SP" status > "$T/out"; [ ! -s "$T/out" ] || fail 'GitHub manual shows a DevAgent'
echo 'speed-report: ok'
