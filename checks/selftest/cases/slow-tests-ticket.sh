#!/bin/sh
# Purpose: selftest case — the slow test files (docs/specs/SLOW-TESTS-SPEC.md, R2, R4 to R6), checks/results.sh slow and checks/close.sh close-stage, on stage 1's toy and the
# fake gh, in GitHub auto. The count: a file's time over chunks, each engine apart; 5 minutes, and one second less; 3 minutes with 2 hours in all, and without; slow once only, slow in a
# failed run, or under a fault, is not slow twice; a carried file's hours once; two names of one file; a retry that holds only some criteria; a skipped case; an attempt at another commit, an earlier report of another than its id names; one run under two names, or sent for two chunks;
# a head report's kept: line; no `classname`; no time. The stage's close: three of four files in one task of the next stage, them on record; raised once, again at twice the time; none
# while the task is open; the settings' line, and a broken one. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T:?}" "${T:?}.k"' EXIT
fail() { echo "slow-tests-ticket: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/sign-off.sh"
ok_cl; ok_okay 1; proved "$O"; mkdir -p "$K/d1" "$K/cs" "$K/w1"; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; echo 'no screens' > "$K/w1/none"; so_paid 1
. "$CHECKS/selftest/fixtures/slow-files.sh"
OTH=$(git --git-dir=.vid/code rev-parse "$X^")
sl() { RC=0; sh "$RS" slow --stage 1 > "$T/out" 2> "$T/err" || RC=$?; [ "$RC" = 0 ] || { cat "$T/err" >> "$T/out"; fail "slow exited $RC"; }; }
none_() { sl; [ ! -s "$T/out" ] || fail "said slow: $1"; sf_wipe; }
is_() { sl; [ "$(cat "$T/out")" = "$1" ] || fail "$2: not '$1'"; sf_wipe; }
A=req-$C3N-p1c1; B=req-$C3N-p2c1; R=req-$C3N-p1cx
sl; [ ! -s "$T/out" ] || fail 'the toy, of a few seconds, has slow files'
# two chunks of one engine added, the other engine apart; two names of one file; a file in the history alone is none of the close's
two() { sf "$A-2" alpha "e2e/long.spec.js|ROW-001 saves|$1"; sf "$R-2" alpha 'long.spec.js|another thing|100' 'b.spec.js|x|900'; sf "$B-2" beta 'e2e/long.spec.js|ROW-001 saves|250'; sf pr-70-aaaaaaaaaaaa-1 alpha 'tests/e2e/long.spec.js|ROW-001 saves|310' 'old.spec.js|y|900'; }
two 201; is_ "long.spec.js${TAB}5.02${TAB}0.2${TAB}4${TAB}ROW-001" 'over 5 minutes'; two 200; none_ 'five minutes, not over'
# seen in no other passing run: none, a failed one, one under a fault
now() { sf "$R-2" alpha "a.spec.js|ROW-001 saves|$1"; }
now 400; none_ 'slow once only'; now 400; sf red-3-1 alpha 'a.spec.js|ROW-001 saves|400|fail'; none_ 'slow in a failed run'
now 400; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|20'; sf pr-70-aaaaaaaaaaaa-2 alpha 'a.spec.js|ROW-001 saves|20'; sff pr-70-aaaaaaaaaaaa-2 ROW-001 alpha 'a.spec.js|ROW-001 saves|400'; none_ 'slow under a fault'
sf "$R-2" alpha 'a.spec.js|ROW-001 saves|400|fail'; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|400'; none_ 'a case of it failed in the close'
# over 3 minutes: with two hours in all, the red run's and the fault's in them; one second short of it; a file carried on into a later attempt counted once
h2() { now 181; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|200'; sf red-3-1 alpha "a.spec.js|ROW-001 saves|$1|fail"; sf pr-71-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|10'; sff pr-71-aaaaaaaaaaaa-1 ROW-001 alpha 'a.spec.js|ROW-001 saves|1000|fail'; }
h2 5809; is_ "a.spec.js${TAB}3.02${TAB}2.0${TAB}5${TAB}ROW-001" 'over 3 minutes, 2 hours'; h2 5808; none_ 'a second under 2 hours'
now 181; for k in 1 2; do sf "pr-70-aaaaaaaaaaaa-$k" alpha 'a.spec.js|ROW-001 saves|200'; sf "red-3-$k" alpha 'a.spec.js|ROW-001 saves|3500|fail'; done; none_ 'a carried file counted twice'
# each criterion from the newest attempt that holds it: ROW-001's 201 of the third, ROW-006's 100 of the second; an attempt at another commit is not read
sf "$A-2" alpha 'a.spec.js|ROW-001 saves|900' 'a.spec.js|ROW-006 lists|100'; sf "$A-3" alpha 'a.spec.js|ROW-001 saves|201'; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|310'
is_ "a.spec.js${TAB}5.02${TAB}0.4${TAB}3${TAB}ROW-001, ROW-006" 'a retry with some criteria'
SFC=$OTH; sf "$A-2" alpha 'a.spec.js|ROW-001 saves|900'; SFC=''; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|900'; none_ 'an attempt at another commit'
now 400; SFC=$OTH; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|401'; SFC=''; none_ 'an earlier report of another commit than its id names'
# one run sent twice: under a name before the close's own, no second run; for two chunks, its time once
two1() { sf "$A-2" alpha 'a.spec.js|ROW-001 saves|350' 'a.spec.js|ROW-006 lists|50'; }
two1; sf main-x-1 alpha 'a.spec.js|ROW-001 saves|350' 'a.spec.js|ROW-006 lists|50'; none_ 'the same run under another name'
two1; sf "$R-2" alpha 'a.spec.js|ROW-001 saves|350' 'a.spec.js|ROW-006 lists|50'; sf main-x-1 alpha 'a.spec.js|ROW-001 saves|401'; is_ "a.spec.js${TAB}6.67${TAB}0.2${TAB}2${TAB}ROW-001, ROW-006" 'one file sent for two chunks'
# a skipped case hides no file; no classname, the case's own name; `file` before `classname`; no time, never
now 400; sf "$A-2" alpha 'a.spec.js|ROW-006 lists||skip'; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|400' 'a.spec.js|ROW-006 lists||skip'; is_ "a.spec.js${TAB}6.67${TAB}0.2${TAB}3${TAB}ROW-006, ROW-001" 'a skipped case'
sf "$R-2" alpha '|ROW-001 saves &amp; more|400'; sf pr-70-aaaaaaaaaaaa-1 alpha '|ROW-001 saves &amp; more|401'; is_ "ROW-001 saves & more${TAB}6.67${TAB}0.2${TAB}2${TAB}ROW-001" 'no classname'
sf "$R-2" alpha 'a.spec.js|ROW-001 saves|'; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|400'; none_ 'no time'
# a head report that kept the cases of files that did not change: only those it ran itself are its own run
kept() { now 400; SFK="kept: pr-70-bbbbbbbbbbbb-1 — 9 cases of 2 test files that did not change; run here: e2e/z.spec.js, $1"; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|401'; SFK=''; }
kept e2e/y.spec.js; none_ 'a kept result taken for a second run'; kept e2e/a.spec.js; is_ "a.spec.js${TAB}6.67${TAB}0.2${TAB}2${TAB}ROW-001" 'a file it ran itself'
# the settings' line, and a broken one, said and not used
now 70; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|80'; echo 'slow-files: 1 1 1 2' >> .vid/tw/settings; is_ "a.spec.js${TAB}1.17${TAB}0.0${TAB}2${TAB}ROW-001" 'the settings line'; [ ! -s "$T/err" ] || fail 'a good line is said'
sed 's/^slow-files: .*/slow-files: five 3 2/' .vid/tw/settings > "$T/st"; cat "$T/st" > .vid/tw/settings; now 70; sf pr-70-aaaaaaaaaaaa-1 alpha 'a.spec.js|ROW-001 saves|80'; none_ 'a broken settings line'
grep -q 'slow-files: five 3 2 is not four numbers; 5 3 2 10 are used' "$T/err" || fail 'a broken settings line is not said'; grep -v '^slow-files:' "$T/st" > "$T/st2"; cat "$T/st2" > .vid/tw/settings
[ "$(sh "$RS" slow --stage 1 --total | awk '{ print ($2 > 0) }')" = 1 ] || fail 'slow --total'

# the stage's close: the summary written, as the owner's reads
SFP=1; cs summary --stage 1; [ "$RC" = 0 ] || fail 'no facts'; W1N=$(awk -F'\t' '$1 == "working" { print $3; exit }' "$K/facts.txt"); DI=$(awk -F'\t' '$1 == "decided" { print $2 }' "$K/facts.txt" | paste -sd ',' -); WK=$(sed -n 's/^walk	//p' "$K/facts.txt" | head -n 1)
printf '**Working now:** %s · **Went back:** nothing · **Decided for you:** %s · %s\n' "$W1N" "${DI:-nothing}" "$WK" > "$K/summary.md"
G=$T/gh; ni() { ls "$G/issues" | grep -c .; }; keep; n0=$(ni); SF=.vid/decide/slow-files
close_() { cs close-stage --stage 1; [ "$RC" = 0 ] || fail "the close exited $RC ($1)"; ok '^stage-closed 1 at [0-9a-f]*$'; }
again_() { { grep -v '^stage-closed 1 ' .vid/tw/handed || :; } > "$T/h"; cat "$T/h" > .vid/tw/handed; close_ "$1"; }
close_ 'nothing slow'; no '^slow-tests'; [ "$(ni)" = "$n0" ] && [ ! -e "$SF" ] || fail 'nothing slow, and a ticket or a record'; back_
four() { sf "$R-$1" alpha "a.spec.js|ROW-001 saves|$2" "b.spec.js|ROW-002 lists|$3" 'c.spec.js|ROW-003 shows|500' 'd.spec.js|ROW-006 sorts|400' 'q.spec.js|ROW-004 pays|20'; sf "pr-70-aaaaaaaaaaaa-$1" alpha "a.spec.js|ROW-001 saves|$2" "b.spec.js|ROW-002 lists|$3" 'c.spec.js|ROW-003 shows|501' 'd.spec.js|ROW-006 sorts|401'; }
four 2 700 600; close_ 'four slow files'; ok '^slow-tests 1 3 files #[0-9]*$'; m=$(sed -n 's/^slow-tests 1 3 files #\([0-9]*\)$/\1/p' "$T/out"); ok "^published $m\$"; Bd=$G/issues/$m/body; [ "$(ni)" = $((n0 + 1)) ] || fail 'not one ticket'
cp "$Bd" "$T/out"; for l in '- kind: task' '- serves: stage 2' '> a.spec.js: 11.67 minutes now, 0.4 hours in all, 2 runs, criteria: ROW-001' '> c.spec.js: 8.33 minutes now, 0.3 hours in all, 2 runs, criteria: ROW-003'; do grep -qxF -- "$l" "$Bd" || fail "the ticket has no line: $l"; done
ok 'over 5 minutes a time, or over 3 once a file has used 2 hours in all'; ok "the run asked in #$C3N at $(printf %.12s "$X"), the close of stage 1, "; no 'd.spec.js'; no 'q.spec.js'; no '^- tooling: yes$'
ok '^# .*[Mm]ake the slowest tests faster, each criterion.s promise unchanged'; ok '^> TASK-[0-9]*-1 | Each test changed for this ticket still proves its criterion.s whole promise, and fails again under a break of it'
[ "$(cut -f1,2 "$SF" | tr '\t\n' '  ')" = 'a.spec.js 700 b.spec.js 600 c.spec.js 500 ' ] && [ "$(cut -f3 "$SF" | sort -u)" = t1 ] || { cp "$SF" "$T/out"; fail 'the record'; }; grep -q "^slow-tests stage=1 files=3 task=t1:#$m " .vid/metrics-events || fail 'no event'
# while the task is open none is made and nothing recorded; once it is merged, the fourth file; then nothing until a time is twice what it was
again_ 'the task open'; no '^slow-tests'; [ "$(ni)" = $((n0 + 1)) ] && [ "$(grep -c . "$SF")" = 3 ] || fail 'a second task beside an open one'
mt "$m"; again_ 'the task merged'; ok '^slow-tests 1 1 files #'; m2=$(sed -n 's/^slow-tests 1 1 files #//p' "$T/out"); grep -q '^> d.spec.js: ' "$G/issues/$m2/body" && ! grep -q 'a.spec.js' "$G/issues/$m2/body" || fail 'the fourth file'
mt "$m2"; again_ 'all raised'; no '^slow-tests'; four 3 1399 600; again_ 'under twice its time'; no '^slow-tests'; four 4 1400 600; again_ 'twice its time'; ok '^slow-tests 1 1 files #'; m3=$(sed -n 's/^slow-tests 1 1 files #//p' "$T/out"); grep -q '^> a.spec.js: 23.33 minutes now' "$G/issues/$m3/body" || fail 'not raised again at twice its time'
[ "$(grep -c '^a.spec.js	' "$SF")" = 2 ] || fail 'the second raise is not on record'
echo 'slow-tests-ticket: ok'
