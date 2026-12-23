#!/bin/sh
# Purpose: selftest case — how a stage went, in numbers (the testing strategy, part P), checks/metrics.sh stage-numbers and close.sh summary and
# close-stage, in GitHub auto and in GitHub manual, on the toys and the fake gh. With no record each of the ten numbers reads `not recorded`,
# never 0, and nothing is refused; in a project whose tickets were accepted by an older ViD, what it never kept reads so too, beside what it
# did keep. Each from a planted record: hours from the first reading to the acceptance, middle and longest; the points open after a ticket went
# out, of the readings and asked on it; weak tests; confirmed problems open at acceptance, an `unmet #<n> of <step>` fix line's among them;
# asks refused for missing proof alone, of all asks, by the word each posted decision recorded;
# tests never tried; tests that refused a right product by their `why:`, the unsaid said; faults found after acceptance; running time;
# questions to the owner, two on one row as one asked twice, one ViD answered left out. Another stage's tickets and rows count nowhere. The
# summary's facts hold them, with the findings taken as work; no summary is refused for them, and the stage's report has them under How it went.
# A report's `why:` is kept by the read in GitHub manual as in GitHub auto (results-rows). Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T0=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "${T0:?}"' EXIT
HOME=$T0/home; export HOME; mkdir -p "$HOME"   # a home of the case's own
. "$CHECKS/selftest/fixtures/tw-toy.sh"; T=$T0; MODE=''; TB=$(printf '\t'); D=.vid/decide
fail() { echo "stage-numbers${MODE:+ ($MODE)}: $*" >&2; cat "$T/out" >&2 2>/dev/null || :; exit 1; }
nb() { RC=0; sh "$CHECKS/metrics.sh" stage-numbers "${1:-1}" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 0 ] || fail "stage-numbers exited $RC"; }
is() { grep -qxF -- "- $1: $2" "$T/out" || fail "not read: $1: $2"; }
H1="hours from a ticket's first reading to its acceptance"; H2='points still open after a ticket went out'; H3='weak tests'; H4='confirmed problems open at acceptance'; H5='tests never tried with a planted fault'
H6='tests that refused a right product'; H7='faults found after acceptance'; H8='running time'; H9='questions to the owner'; NR='not recorded'
H10='asks refused for missing proof alone, of all asks'
for MODE in auto manual; do T=$T0/$MODE; mkdir -p "$T"; cd "$T0"; : > "$T/out"
tw_toy "$T/toy"; sh "$CHECKS/github.sh" spec-setup > "$T/out" 2>&1 || fail 'spec-setup failed'; mkdir -p $D/queue .vid/results .vid/plan
[ "$MODE" = auto ] || { printf 'setup-answered key=github-mode value="manual" words="manual" at=2026-11-03T09:00:00Z\n' >> .vid/plan/setup; git rev-parse HEAD > .vid/tw/applied; }
# no record: none is 0
nb; for w in "$H1" "$H2" "$H3" "$H4" "$H10" "$H5" "$H6" "$H7" "$H8" "$H9"; do is "$w" "$NR"; done; [ "$(grep -c '^- ' "$T/out")" = 10 ] || fail 'not ten numbers'
sed -n '/^to decide by:$/,/^beside them:$/p' "$T/out" | grep -c '^- ' | grep -qx 5 || fail 'not five to decide by'
h=0123456789ab; if [ "$MODE" = auto ]; then P7=40; P8=41; E7=pr-40; E8=pr-41; V7="ticket 7, pull request 40, head $h"; V8="ticket 8, pull request 41, head $h"; else P7=step-7; P8=step-8; E7=step-7; E8=step-8; V7="ticket 7, at $h"; V8="ticket 8, at $h"; fi
pub() { printf 'published %s kind=%s step=%s rows=%s at=2026-11-%sZ\n' "$@" >> .vid/tw/log; }
pub 5 step S01 ROW-003 09T10:00:00; pub 7 step S02 ROW-001,ROW-002 10T10:00:00; pub 8 step S03 ROW-005,ROW-007 11T10:00:00; pub 9 fix S02 ROW-001 12T10:00:00
for r in ROW-001 ROW-002 ROW-003 ROW-005 ROW-007; do tw_hand "row $r accepted"; done
# a project of an older ViD: the tickets accepted, no reading, no count of what was open, its evidence with no why
printf '%s 5 %s at=2026-11-10T09:00:00Z\n%s 7 %s at=2026-11-10T18:00:00Z\n%s 8 %s at=2026-11-13T09:00:00Z\n' "${P7%7}5" $h "$P7" $h "$P8" $h > $D/accepted-at; printf 'vid: decision\nticket: accepted\n' | tee "$D/$E7-$h.txt" > "$D/$E8-$h.txt"; : > $D/queue/questions
{ echo "$V7"; printf 'ROW-001\trow\tred\tpassed\tproven\t\nROW-002\trow\tred\tpassed\tproven\t\n'; } > ".vid/results/$E7-$h.txt"; { echo "$V8"; printf 'ROW-005-T1\ttransition\tred\tpassed\tmissing\t\nROW-007\trow\tred\tpassed\tmissing\t\n'; echo 'retested: ROW-005 ROW-007'; } > ".vid/results/$E8-$h.txt"
nb; is "$H1" "$NR"; is "$H2" '0 asked on a ticket; those of the readings not recorded'; is "$H3" 0; is "$H4" "$NR"; is "$H10" "$NR"; is "$H5" '2 of 4 accepted'; is "$H6" "$NR; 2 changed and retested with no why (unsaid)"; is "$H7" "$NR"; is "$H8" "$NR"; is "$H9" "$NR"
# each from its record
printf 'read S01 line=a spec=b ROW-003=c at=2026-11-01T08:00:00Z\nfinding S01 1 number ROW-003 | how long\nread S02 line=a spec=b ROW-001=c at=2026-11-10T08:00:00Z\nfinding S02 1 number ROW-001 | how long\nfinding S02 2 world ROW-002 | product | the mail\nfinding S02 9 design ROW-001 | once | "a day" (REQ-001) | x | y | How?\nsettled S02 1 decision D-001 at=2026-11-10T09:00:00Z | an hour\nsettled S02 2 question Q3 at=2026-11-10T12:00:00Z | asked\n' > .vid/plan/ready
nb; is "$H1" 'middle 10.0, longest 10.0, of 1 ticket; 1 more not recorded'; is "$H2" '1 (1 of the readings, 0 asked on a ticket); 1 reading not recorded'
printf 'read S03 line=a spec=b ROW-005=c at=2026-11-11T09:00:00Z\nread S02 line=a spec=b ROW-001=c at=2026-11-20T08:00:00Z\nfinding S02 3 number ROW-001 | found later\n' >> .vid/plan/ready
printf '7:1\t7\tQuestion: how late?\tseen\n8:1\t8\tQuestion: which mail?\tanswered\n5:1\t5\tQuestion: which page?\tseen\n' > $D/queue/questions
nb; is "$H1" 'middle 29.0, longest 48.0, of 2 tickets'; is "$H2" '3 (1 of the readings, 2 asked on a ticket)'
{ echo "ticket 7, $(echo "$V7" | sed 's/^ticket 7, //; s/0123456789ab/ba9876543210/')"; printf 'ROW-002\trow\tred\tpassed\tnot-proven\tit passed under the fault\n'; echo 'retested: ROW-001'; echo 'retested-why: ROW-001 weak'; } > ".vid/results/$E7-ba9876543210.txt"
echo 'retested-why: ROW-005 unsaid, ROW-007 wrong' >> ".vid/results/$E8-$h.txt"; nb; is "$H3" 2; is "$H6" '1; 1 changed and retested with no why (unsaid)'
tw_hand 'lesson ROW-002 | refused a right product: it asked for a title nobody promised'; tw_hand 'lesson ROW-003 | refused a right product: another stage'; nb; is "$H6" '2; 1 changed and retested with no why (unsaid)'
echo 'request not met — ROW-001: no test was added since abcdefabcdef (a late feed)' >> "$D/$E7-$h.txt"; nb; is "$H4" '1, of 1 ticket; 1 more not recorded'
sed "s/^\($P8 8 .*\) at=/\1 open=0 at=/" $D/accepted-at > "$T/a"; cat "$T/a" > $D/accepted-at; nb; is "$H4" '1, of 2 tickets'
tw_hand 'fix ROW-007 | no test shows a page opened twice | unmet #8 of S03, sort-pr-41-0123456789ab-1'; nb; is "$H4" '2, of 2 tickets'
# the asks, by each decision posted (.vid/decide/asks): refused for missing proof alone, by its word; a second ask at one head counted; another stage's not
dask() { printf '%s\t%s\t%s\t2026-11-15T09:00:00Z\t%s\n' "$@" >> $D/asks; }
dask 7 "$E7" $h accepted; dask 8 "$E8" $h accepted; dask 7 "$E7" aaaaaaaaaaaa proof; dask 7 "$E7" aaaaaaaaaaaa accepted; dask 8 "$E8" bbbbbbbbbbbb other; dask 8 "$E8" cccccccccccc other
dask 8 "$E8" eeeeeeeeeeee proof; dask 99 pr-90 ffffffffffff proof; nb; is "$H10" '2 of 7'
mkdir -p $D/stage/1/1/cs $D/close/S02/1; printf 'ROW-001\tgreen\nROW-003\tred\n' > $D/stage/1/1/result; nb; is "$H7" "0 (0 tests failed in a later run, 0 findings of the stage's grade and walk)"
printf 'ROW-005-T2\tred\nROW-005-T1\tred\n' > $D/stage/1/1/cs/result; printf 'ROW-001\tred\n' > $D/close/S02/1/result
an() { printf '2026-11-15T10:00:00Z\t%s\t%s\tthe words\t%s\tnoted\n' "$@" >> $D/queue/answers; }; an stage:1:1:2 row owner; an stage:1:1:3 no owner; an stage:1:1:w1 fix RM; an stage:2:1:1 row owner
nb; is "$H7" "4 (2 tests failed in a later run, 2 findings of the stage's grade and walk)"
# the questions: two on one row are one asked twice; one ViD answered itself is none; another stage's is none
printf '%s\tQ%s\t2026-11-15T09:00:00Z\n' held:ROW-001 1 unmet:ROW-001 2 question:7:1 3 finding:8:1 4 stage:1:1:2 5 held:ROW-003 6 stage:2:1:1 7 stage:1:1:w1 8 > $D/queue/ids; an finding:8:1 row RM; nb; is "$H9" '4, 1 of them asked twice'
# the running time, from the full run's reports
X=$(git --git-dir="$T/code.git" rev-parse main); printf 'issue\t90\ncommit\t%s\nasked\t2026-11-15T10:00:00Z\nchunk\tp1c1\talpha\tROW-001\n' "$X" > $D/stage/1/1/ask; echo "$X" > $D/stage/1/1/commit; : > $D/stage/1/1/named
mkdir -p "$T/x/req-90-p1c1-1"; printf 'by: TM\ncommit: %s\n' "$X" > "$T/x/req-90-p1c1-1/results.txt"; printf '<?xml version="1.0"?><testsuite name="toy"><testcase name="ROW-001 a" time="30.4"/><testcase name="ROW-002 b" time="11"/></testsuite>\n' > "$T/x/req-90-p1c1-1/cases-alpha.xml"
git -C "$T/x" init -q; git -C "$T/x" add -A; git -C "$T/x" -c user.name=a -c user.email=a@b commit -qm r; git -C "$T/x" push -q -f "$T/code.git" HEAD:refs/heads/vid-results/req-90-p1c1-1; sh "$CHECKS/github.sh" results-fetch > "$T/out" 2>&1 || fail 'the fetch failed'
nb; is "$H8" '41 seconds in the full run, 2 timed tests'; ! grep -q "$NR" "$T/out" || fail 'a number with its record reads not recorded'; cp "$T/out" "$T/all"
sh "$CHECKS/close.sh" summary --stage 1 > "$T/out" 2>&1 || fail 'the summary was not made'; F=$D/stage/1/1/facts.txt; sed -n 's/^- \([^:]*\): \(.*\)$/number	\1	\2/p' "$T/all" > "$T/w"; grep "^number$TB" "$F" | cmp -s - "$T/w" || { cp "$F" "$T/out"; fail 'the facts do not hold the numbers'; }
# the findings taken as work, the stage's and its tickets', with what was found; none ruled otherwise, and no other stage's
printf 'finding of one\nbug high — the second\n' > $D/stage/1/1/findings; mkdir -p $D/stage/1/1/w1; printf 'W1-1\tW1 the page is blank\n' > $D/stage/1/1/w1/findings; printf '%s\t8\n' "${P8}" > $D/queue/prs; echo 'rule medium — the mail is late' > "$D/queue/f.$P8"; an finding:8:1 fix owner; an finding:9:1 no owner
sh "$CHECKS/close.sh" summary --stage 1 > "$T/out" 2>&1 || fail 'the summary was not made'; grep "^taken$TB" "$F" > "$T/out" || :; printf 'taken\t%s\t%s\tthe words\n' stage:1:1:2 'bug high — the second' stage:1:1:w1 'the page is blank' finding:8:1 'rule medium — the mail is late' | cmp -s - "$T/out" || fail 'the findings taken as work are not the facts'
nb 2; is "$H1" "$NR"; is "$H7" "1 (0 tests failed in a later run, 1 finding of the stage's grade and walk)"
RC=0; sh "$CHECKS/metrics.sh" stage-numbers > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] || fail "no stage named, and exit $RC"
done
# the close: no summary is refused for a number, and the stage's report holds them
MODE=''; T=$T0/close; mkdir -p "$T"; cd "$T0"; . "$CHECKS/selftest/fixtures/sign-off.sh"
ok_cl; ok_okay 1; proved "$O"; mkdir -p "$K/d1" "$K/cs" "$K/w1"; : > "$K/d1/passed"; : > "$K/cs/passed"; : > "$K/cs/done"; echo 'no screens' > "$K/w1/none"; so_paid 1
cs summary --stage 1; [ "$RC" = 0 ] || fail 'no facts'; W1=$(awk -F'\t' '$1 == "working" { print $3; exit }' "$K/facts.txt"); DI=$(awk -F'\t' '$1 == "decided" { print $2 }' "$K/facts.txt" | paste -sd ',' -); WK=$(sed -n 's/^walk	//p' "$K/facts.txt" | head -n 1)
printf '**Working now:** %s · **Went back:** nothing · **Decided for you:** %s · %s\n' "$W1" "${DI:-nothing}" "$WK" > "$K/summary.md"; cs close-stage --stage 1; [ "$RC" = 0 ] || fail 'the close failed'; ok '^stage-closed 1 at '
cp "$K/report.md" "$T/out"; sed -n '/^## How it went$/,/^## Known limits$/p' "$T/out" | grep -c "^- .*: " | grep -qx 10 || fail 'the report has no ten numbers under How it went'
sed -n '/^## How it went$/,/^## Known limits$/p' "$T/out" | grep -v '^$' | sed -n '/^To decide by:$/,/^Beside them:$/p' | grep -c '^- ' | grep -qx 5 || fail 'not five to decide by in the report'
# GitHub manual: a team's report names the why too, and the read keeps it
MODE=manual; T=$T0/acc; mkdir -p "$T"; cd "$T0"; : > "$T/out"; . "$CHECKS/selftest/fixtures/accept.sh"; ac_project "$T/p" || fail 'the toy could not be made'
ac_head "$AC_C"; i=step-$AC_N-$(printf %.12s "$AC_C")-1; { cat "$T/r/$i/results.txt"; echo 'retested: ROW-001 | why: wrong'; echo 'retested: ROW-012'; } > "$T/l"; cat "$T/l" > "$T/r/$i/results.txt"; ac_send "$i"; sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1 || fail 'results-fetch failed'
sh "$CHECKS/results.sh" read --ticket "$AC_N" --at "$AC_C" > "$T/out" 2>&1 || fail 'the read failed'; grep -qx 'retested: ROW-001 ROW-012' "$T/out" && grep -qx 'retested-why: ROW-001 wrong, ROW-012 unsaid' "$T/out" || fail 'the why of a retested line is not kept'
ac_report unit-2 'A. Person' "$AC_C" 'u.xml=ROW-012=pass'; { cat "$T/r/unit-2/results.txt"; echo 'retested: ROW-012 | why: weak'; } > "$T/l"; cat "$T/l" > "$T/r/unit-2/results.txt"; ac_send unit-2; sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1 || fail 'results-fetch failed'
sh "$CHECKS/results.sh" read --ticket "$AC_N" --at "$AC_C" > "$T/out" 2>&1 || fail 'the read failed'; grep '^retested-why: ' "$T/out" | grep 'ROW-001 wrong' | grep 'ROW-012 unsaid' | grep -q 'ROW-012 weak' || fail 'a second report at the commit loses its why'
echo 'stage-numbers: ok'
