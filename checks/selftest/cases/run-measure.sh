#!/bin/sh
# Purpose: selftest case — the measure of a test run (devagent/test-manager/run.sh, devagent/dev-manager/dm.sh measure): what its time went to. From known times each figure of the
# line and of `measure` is right: three environments, a part of the record's alone: and a wait for memory while it ran; a run in one piece whose first try gave no report and one long file, neither a lack
# of environments; an engine run again in one piece; faults; a case with no time or no file, `-` for what needs it. On the fixture project: a wait for an
# environment and one for memory stand apart, neither in the clock; a later one for memory is in it; a file run again by itself is a second try; a run against an address; a run with
# no report has its waits alone; the line is in no report. dm.sh measure adds the runs up, reads the older lines of seven fields, and the readers of runs.txt read the longer
# line as before. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/test-manager/run.sh and devagent/dev-manager/dm.sh — the scripts it runs; checks/watch.sh — the reader of runs.txt
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RT=$(cd "$CHECKS/.." && pwd -P); R=$RT/devagent/test-manager/run.sh; T=$(cd "$(mktemp -d)" && pwd -P); PS=''
# what the case started is stopped by its recorded id alone
trap 'for p in $PS; do kill "$p" 2>/dev/null || true; done; for d in "$T"/work/runs/2*/; do [ ! -f "$d/pid" ] || [ -f "$d/exit" ] || kill "$(cat "$d/pid")" 2>/dev/null || true; done; for p in $(cat "$T"/up/* 2>/dev/null || true); do kill "$p" 2>/dev/null || true; done; sleep 3; rm -rf "$T"' EXIT
fail() { echo "run-measure: $*" >&2; cat "$T/out" "$T/m" >&2 2>/dev/null || true; exit 1; }
TAB=$(printf '\t'); cd "$T"
# --- the sums, from known times: `u`, `t` and `c` lines as run.sh gives them, a | for each tab
sed -n "/^MEASX='/,/'\$/p" "$R" > x.sh; . ./x.sh; [ -n "${MEASX:-}" ] || fail 'no MEASX in run.sh'
sums() { tr '|' '\t' | awk -v T0=1000 -v EV="$1" -v WHY="$2" -v FA="${3:-}" -v MF="$T/m" "$MEASX" > out; tr '\t' '|' < m > m.t; mv m.t m; }
is() { [ "$(cat "$T/m")" = "$2" ] || fail "$1: not $2"; }
sums 3 '' <<'I'
u|1|only||1000|1|
u|2|only||1010|1|
u|3|not||1030|1|
u|4|alone||1300|1|
t|0|place|980|987|-
t|0|memory|987|990|-
t|0|start|1000|1005|-
t|0|tests|1005|1205|1
t|0|pass|1005|1206|1
t|0|run|1000|1210|1
t|0|start|1300|1304|-
t|0|tests|1304|1364|4
t|0|pass|1304|1364|4
t|0|run|1300|1370|4
t|2|start|1010|1015|-
t|2|tests|1015|1285|2
t|2|pass|1015|1285|2
t|2|run|1010|1290|2
t|3|mem|1000|1020|-
t|3|start|1030|1035|-
t|3|tests|1035|1135|3
t|3|pass|1035|1135|3
t|3|run|1030|1140|3
c|1|alpha|one|passed|a|150
c|1|alpha|two|failed|a|50
c|2|alpha|three|passed|b|150
c|2|alpha|four|passed|c|120
c|3|alpha|five|passed|d|100
c|3|alpha|six|skipped||
c|4|alpha|seven|passed|e|60
I
is 'three environments' '630.0|364.0|3|5.0|200.0|alpha a|205.0|100.0|-|30.0|20.0|9.0|310.0|7|3'
[ "$(cat out)" = 'ran: 10.5 minutes of tests in 6.1, 1.7 at once, 3 environments; with no limit on environments 3.4, 3.1 at once (longest: alpha a, 3.3). Lost: 1.7 one behind another, 0.5 too few environments, 0.3 memory, 0.1 starts, stops and second tries; idle 5.2. Waited before: 0.1 for an environment, 0.1 for memory' ] || fail 'the line'
sums 1 'environments: 1' <<'I'
u|1|all||1000|1|
t|0|start|1000|1005|-
t|0|tests|1005|1105|1
t|0|start|1110|1115|-
t|0|tests|1115|1415|1
t|0|pass|1115|1415|1
t|0|run|1000|1420|1
c|1|alpha|one|passed|a|300
I
is 'a second try and one long file' '300.0|415.0|1|5.0|300.0|alpha a|305.0|0.0|environments: 1|0.0|0.0|110.0|0.0|0|0'; grep -q '1 environment; .* 0.0 one behind another (not cut: environments: 1), 0.0 too few' out || fail 'why it was not cut'
sums 1 'environments: 1' <<'I'
u|1|all||1000|1|
u|2|all||1100|1|
t|0|start|1000|1000|-
t|0|tests|1000|1100|1
t|0|pass|1000|1100|1
t|0|run|1000|1100|1
t|0|tests|1100|1200|2
t|0|pass|1100|1200|2
t|0|run|1100|1200|2
c|1|alpha|one|passed|a|60
c|1|alpha|two|passed|b|40
c|2|beta|one|passed|a|60
c|2|beta|two|passed|b|40
I
is 'two engines, one environment' '200.0|200.0|1|0.0|60.0|alpha a|60.0|40.0|environments: 1|100.0|0.0|0.0|0.0|0|0'
sums 2 '' <<'I'
u|1|only||1000||
u|2|not||1000||
u|3|all|1100|1100|1|
t|0|start|1000|1000|-
t|0|tests|1000|1100|1
t|0|pass|1000|1100|1
t|0|run|1000|1100|1
t|0|tests|1100|1300|3
t|0|pass|1100|1300|3
t|0|run|1100|1300|3
t|0|tests|1310|1330|again
t|0|pass|1310|1330|again
t|0|run|1300|1340|again
t|0|mem|1340|1400|-
t|2|run|1200|1290|3
t|2|tests|1000|1050|2
t|2|run|1000|1050|2
c|3|alpha|one|passed|a|100
c|3|alpha|two|passed|b|100
I
# helper 2's folder of the round given up is read after its new one
is 'an engine again in one piece, a file again by itself' '200.0|330.0|2|0.0|100.0|alpha a|100.0|100.0|-|0.0|0.0|130.0|10.0|0|0'
sums 1 'environments: 1' list <<'I'
u|1|fault:1||1000|1|ROW-1
u|2|fault:2||1050|1|ROW-2
t|0|start|1000|1000|-
t|0|tests|1000|1040|1
t|0|pass|1000|1040|1
t|0|run|1000|1050|1
t|0|tests|1050|1140|2
t|0|pass|1050|1140|2
t|0|run|1050|1150|2
c|1|alpha|one|failed||30
c|1|alpha|two|passed||10
c|2|alpha|one|failed||90
I
is 'faults' '130.0|140.0|1|0.0|90.0|fault ROW-2|90.0|0.0|environments: 1|40.0|0.0|10.0|0.0|0|0'
for x in 'one|passed|a| - - a case with no time' 'one|passed||60 60.0 - a case with no file'; do c=${x%% *}; set -- ${x#* }; t=$1; shift 2
  printf 'u|1|all||1000|1|\nt|0|start|1000|1005|-\nt|0|tests|1005|1065|1\nt|0|pass|1005|1065|1\nt|0|run|1000|1070|1\nc|1|alpha|%s\n' "$c" | sums 1 --whole; is "$*" "$t|65.0|1|5.0|-|-|-|-|--whole|-|-|-|0.0|0|0"; done
# --- the runs of the fixture project
DEVAGENT_ENVIRONMENTS=$T/slots; export DEVAGENT_ENVIRONMENTS; . "$CHECKS/selftest/fixtures/devagent-project.sh"
sp_project; sp_split; S=$T/work/split.txt; O="git -C $T/origin.git"; H=$(printf %.12s "$SP_C"); mkdir -p slots work/runs/other
run() { rm -f ran envs m; A=$(date +%s); RC=0; sh "$R" run --setup "$S" --commit "$SP_C" "$@" > out 2>&1 || RC=$?; Z=$(($(date +%s) - A)); got; }
got() { D=$(ls -d work/runs/2*/ | grep -v '+' | sort | tail -n 1); D=${D%/}; cp "$D/measure" m || fail 'no measure'; [ "$(wc -l < m | tr -d ' ')" = 1 ] && [ "$(awk -F'\t' '{ print NF }' m)" = 15 ] || fail 'measure is not one line of 15 fields'; }
f() { cut -f"$1" "$T/m"; }; ge() { awk -v a="$1" -v b="$2" 'BEGIN { exit !(a + 0 >= b + 0) }'; }
# all adds up to the clock: the least, and the four causes
adds() { awk -F'\t' '{ d = $2 - $7 - $8 - $10 - $11 - $12; exit !(d < 0.5 && d > -0.5) }' m || fail "$1: the causes do not add up to the clock"; }
until_() { i=0; until eval "$1"; do i=$((i + 1)); [ "$i" -le 90 ] || fail "$2"; sleep 1; done; }
# an own run told to go in rows, in a work folder and a repository with no times yet: its result says so
{ cat work/split.txt; printf 'shares: for f in a data sub/a; do printf "tests/files/%%s.sh\\tnothing\\n" "$f"; done\n'; } > work/shares.txt; git clone -q origin.git work/bu
RC=0; sh "$R" run --setup "$T/work/shares.txt" --here work/bu --select 'ROW-021|ROW-022|ROW-023' --engines alpha --whole --together 5 > out 2>&1 || RC=$?; [ "$RC" = 0 ] && grep -qx 'one test file after another: alpha — no test file that may stand beside another has a known time' out || fail "an own run in rows with no known times ($RC)"; rm -rf work/runs/2*
# two waits: for an environment, another run holding the machine's one, then for memory, a run of this work folder being up; the results say nothing of them
sleep 600 & HP=$!; PS="$PS $HP"; mkdir -p else/runs/r; echo "$HP" > else/runs/r/pid; printf 'run\n%s\n\n' "$T/else/runs/r" > slots/run-else; echo "$HP" > work/runs/other/pid; : > work/runs/other/admitted; echo 0 > free
{ sed 's/^environments: .*/environments: 1/' work/split.txt; echo 'max-environments: 1'; echo 'measured: here 1000'; echo 'free-memory: cat "$SP_T/free"'; } > work/one.txt; S=$T/work/one.txt
echo 'sleep 3' > do-ROW-021-one; cp do-ROW-021-one do-ROW-021-two; A=$(date +%s); D=$(sh "$R" start --setup "$S" --commit "$SP_C" --ask "pr-1-$H" --select 'ROW-021|ROW-022' --engines alpha)
until_ 'grep -q "^waiting for a test environment" "$D/log" 2>/dev/null' 'no wait for an environment'; sleep 6; rm -f slots/run-else; until_ 'grep -qx "waiting for memory" "$D/log"' 'no wait for memory'; sleep 6; echo 99999 > free
RC=0; sh "$R" wait "$D" > out 2>&1 || RC=$?; Z=$(($(date +%s) - A)); got; [ "$RC" = 0 ] || fail "the run that waited ($RC)"; rm -f work/runs/other/admitted
ge "$(f 14)" 5 && ge "$(f 15)" 5 && ge "$((Z + 1))" "$(awk -F'\t' '{ print $2 + $14 + $15 }' m)" || fail "the two waits, apart and not in the clock (all of it took $Z s)"
adds 'the run that waited'; ge "$(f 1)" 6 && ge "$(f 2)" "$(f 1)" && [ "$(f 3)$TAB$(f 6)$TAB$(f 9)$TAB$(f 10)$TAB$(f 11)" = "1${TAB}alpha tests/files/a.sh${TAB}environments: 1${TAB}0.0${TAB}0.0" ] || fail 'one piece'
[ "$(grep -c '^ran: ' out)" = 1 ] && grep -Eq '^ran: [0-9.]+ minutes of tests in [0-9.]+, [0-9.]+ at once, 1 environment; .* Waited before: [0-9.]+ for an environment, [0-9.]+ for memory$' out || fail 'the line in the result'
! $O show "vid-results/pr-1-$H-1:pr-1-$H-1/results.txt" | grep -q '^ran' || fail 'the measure is in the report'; cp m m1
# three environments: memory keeps the helpers off once the first is up; a file fails beside them and runs again by itself; alone: last
sp_times ROW-021-one=300 ROW-021-two=300 ROW-022-one=500 ROW-023-one=400; { cat work/split.txt; echo 'measured: here 1000'; echo 'free-memory: cat "$SP_T/free"'; echo 'alone: tests/files/data.sh'; } > work/three.txt; S=$T/work/three.txt
echo 'echo 0 > "$SP_T/free"' > do-start; echo 'sleep 12; echo 99999 > "$SP_T/free"; rm -f "$SP_T/do-start"' > do-ROW-021-one; echo 'i=0; until [ "$(grep "^up " "$SP_T/envs" | cut -d" " -f2 | sort -u | wc -l)" -ge 2 ] || [ $i -ge 50 ]; do sleep 1; i=$((i + 1)); done' > do-ROW-021-two
echo '[ "$(grep -c " ROW-023-one start " "$SP_T/ran")" -gt 1 ] || r=1; sleep 2' > do-ROW-023-one; run --ask "pr-2-$H" --select 'ROW-021|ROW-022|ROW-023' --engines alpha
[ "$RC" = 0 ] && grep -q '^again: alpha tests/files/sub/a.sh' out || fail "three environments ($RC)"; adds 'three environments'; ge "$(f 3)" 2 && [ "$(f 9)" = - ] && grep -q "^pass$TAB.*${TAB}again\$" "$D/times" && ge "$(f 2)" "$(f 11)" || fail 'three environments'
grep -q "^mem$TAB" "$D"+[23]/times && ge "$(awk -F'\t' '{ print $10 + $11 }' m)" 1 || fail 'the later wait for memory is not in the clock'; cp m m2; rm -f do-*
# a run that gives no times, against an address
sed 's|^run: .*|run: sh tests/runner.sh; sed "s/ time=[^ >/]*//" "$RESULTS" > "$RESULTS.n"; mv "$RESULTS.n" "$RESULTS"|' work/split.txt > work/no.txt; S=$T/work/no.txt; run --ask req-5-p1c1 --select 'ROW-021|ROW-022' --engines alpha --against http://127.0.0.1:9
[ "$RC" = 0 ] && [ "$(cut -f1,3-12 m | tr '\t' '|')" = '-|0|0.0|-|-|-|-|--against|-|-|-' ] && grep -q '^ran: - minutes of tests in .* - at once, no environment; ' out || fail "no times, against an address ($RC)"; cp m m3
# no report
S=$T/work/split.txt; run --ask "pr-3-$H" --select noreport --engines alpha; [ "$RC" = 2 ] && [ "$(tr '\t' '|' < m)" = '-|-|-|-|-|-|-|-|-|-|-|-|-|0|0' ] && ! grep -q '^ran: ' out || fail "a run with no report ($RC)"; cp m m4
# --- added up: the four, an older line of seven fields, a folded one, a run with none
{ printf 'before\t3\t90\n'; printf 'old\tpr-1\t-\t2026-12-01T00:00:00Z\t2026-12-01T00:00:10Z\t10\t0\n'; for k in 1 2 3 4; do printf 'r%s\tpr-1\tpr-1-%s\ta\tb\t100\t0\t%s\n' "$k" "$k" "$(cat "m$k")"; done; printf 'g\there\t-\ta\tb\t7\tgone\t-\n'
  printf 'h\there\t-\ta\tb\t7\t0\t7200.0\t3600.0\t1\t60.0\t1200.0\tbeta tests/long\t1260.0\t1800.0\tenvironments: 1\t0.0\t540.0\t0.0\t0.0\t36000\t0\n'; } > runs.txt
sh "$RT/devagent/dev-manager/dm.sh" measure "$T/runs.txt" > out 2>&1 || fail 'dm.sh measure'
grep -q '3 older runs are folded' out && grep -qx 'all runs: 7 read' out && ! grep -q '^the newest' out && grep -q '^  hours of tests 2\.[0-9] (3), on the clock 1\.[0-9] (4), waited before 10\.0 (5) for an environment, 0\.0 (5) for memory$' out || fail 'dm.sh measure: the hours'
grep -Eq '^  at once [0-9.]+ \(3\); with no limit on environments [0-9.]+ \(3\)$' out && grep -Eq '^  hours lost: 0\.5 \(3\) one behind another, 0\.5 \(2\) of them in runs not cut \(environments: 1 0\.5 \(2\)\); [0-9.]+ \(3\) too few environments; 0\.[12] \(3\) memory; ' out || fail 'dm.sh measure: the causes'
grep -qx '  longest in 1: beta tests/long, 20.0 minutes on average' out || fail 'dm.sh measure: the longest'
i=0; while [ "$i" -lt 50 ]; do tail -n 1 runs.txt; i=$((i + 1)); done >> runs.txt.2; cat runs.txt.2 >> runs.txt; sh "$RT/devagent/dev-manager/dm.sh" measure "$T/runs.txt" > out 2>&1; grep -qx 'the newest 50 runs: 50 read' out && [ "$(grep -c 'hours of tests 100\.0 (50), on the clock 50\.0 (50)' out)" = 1 ] || fail 'dm.sh measure: the newest 50'
# ViD's reader takes the longer line's seconds and report as the old one's (when, which live calls, is defined here: mawk refuses a call of a missing function)
sed -n '/^function live(/,/^function when(/p' "$RT/checks/watch.sh" | sed '$d' > live.awk; echo 'function when(t) { return t }' >> live.awk; head -n 8 runs.txt | awk "$(cat live.awk)"' { NTL["runs.txt", ++NTN["runs.txt"]] = $0 } END { live(); print TSEC, RSEC["pr-1-2"] }' > out; [ "$(cat out)" = '514 100' ] || fail 'the reader of runs.txt'
echo 'run-measure: ok'
