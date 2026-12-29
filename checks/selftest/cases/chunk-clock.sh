#!/bin/sh
# Purpose: selftest case — the size of a step close's parts follows the clock (AUTO-START R5; checks/close-step.sh cmin, checks/results.sh speedk), on the writer's toy in GitHub auto: a step of three rows,
# 25 minutes of tests each. With no took: line a part holds 20 minutes, so three parts; 98 minutes of tests in 27: 72, two parts; 1000 in 10: 120, one part; of the newest three the smallest counts, a
# fourth no longer; less than 10 minutes of tests is not looked at; a written close-chunk-minutes: wins, and status says so. A stage's full run and the run on staging keep 20 whatever the
# reports say. Env: CHECKS.
set -eu
unset CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
. "$CHECKS/selftest/fixtures/tw-toy.sh"; . "$CHECKS/selftest/fixtures/results-reports.sh"; . "$CHECKS/selftest/fixtures/closes.sh"
fail() { echo "chunk-clock: $*" >&2; cat "$T/out" .vid/results/speed.txt >&2 2>/dev/null; exit 1; }
CL_NOASK=1 cl_toy; sed '/^close-chunk-minutes:/d' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings; H=$(git --git-dir="$T/code.git" rev-parse main); H12=$(printf %.12s "$H")
{ grep -v '^closed S01 ' .vid/tw/handed || true; } > "$T/h" && cat "$T/h" > .vid/tw/handed; mkdir -p .vid/results
# 1500 seconds each, by the head report their secs come from
sed 's/^published 2 .*/published 2 kind=step step=S01 rows=ROW-003,ROW-006,ROW-002 at=2026-11-09T10:00:00Z/' .vid/tw/log > "$T/l" && cat "$T/l" > .vid/tw/log
printf '# t\n\n## Header\n\n- number: 2\n- kind: step\n\n## Rows\n\n' > .vid/tw/out/issue-2.md; for r in ROW-003 ROW-006 ROW-002; do printf '> %s | behavior | a | b | n/a | x | REQ-001 | o\n- %s marks: none\n' "$r" "$r" >> .vid/tw/out/issue-2.md; printf 'x\t20\t%s\t%s\n' "$H12" "$r" >> .vid/decide/log; done
k=0
# rep <took: line or ->: ticket 2's next head report, read by ViD
rep() { k=$((k + 1)); Q=pr-20-$H12-$k; rm -rf "$T/r/$Q"; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s' "$H"; [ "$1" = - ] || printf '\n%s' "$1")"
  rr_put "$Q" cases-alpha.xml "$(rr_cases ROW-003=pass ROW-006=pass ROW-002=pass | sed 's/time="1"/time="1500"/')"; GIT_COMMITTER_DATE="2026-11-10T1$k:00:00Z"; export GIT_COMMITTER_DATE; send "$Q"; unset GIT_COMMITTER_DATE
  sh "$GS" results-fetch > /dev/null 2>&1; sh "$RS" read --pr 20 --head "$H" --ticket 2 > "$T/out" 2>&1 || :; }
# parts: the phase 1 parts of S01's close asked now, and that ask put away
parts() { cs ask S01; [ "$RC" = 0 ] || fail 'the ask failed'; _n=$(grep -c '^chunk	p1c' .vid/decide/close/S01/1/ask); rm -rf .vid/decide/close/S01; [ "$_n" = "$1" ] || fail "$2: $_n parts, not $1"; }
rep -; parts 3 'no took: line'
rep 'took: 60 of 599'; parts 3 'less than 10 minutes of tests'
rep 'took: 1620 of 5880'; parts 2 '98 minutes of tests in 27'
sh "$CHECKS/speed.sh" status > "$T/out" 2>&1; ! grep -q 'minutes of tests' "$T/out" || fail 'status speaks of a setting nobody wrote'
echo 'close-chunk-minutes: 20' >> .vid/tw/settings; parts 3 'a written setting'; sh "$QS" status > "$T/out" 2>&1; grep -q '20 minutes of tests, as written' "$T/out" || fail 'status does not say the setting is written'
sed '/^close-chunk-minutes:/d' .vid/tw/settings > "$T/s" && cat "$T/s" > .vid/tw/settings
rep 'took: 600 of 60000'; parts 2 'of two the smallest'; rep 'took: 600 of 60000'; parts 2 'of three the smallest'; rep 'took: 600 of 60000'; parts 1 '1000 minutes of tests in 10, the smaller one no longer of the newest three'
# the stage's full run and the run on staging, on the same records: 20 minutes, so a part a row of 25; with 120 they would be one
for r in DIF-001 ROW-007 SEAM-001 SEAM-002; do printf 'x\t20\t%s\t%s\n' "$H12" "$r" >> .vid/decide/log; done; R3='ROW-003 ROW-006 ROW-002 DIF-001 ROW-007 SEAM-001 SEAM-002'
k=$((k + 1)); Q=pr-20-$H12-$k; rr_put "$Q" results.txt "$(printf 'by: TM\ncommit: %s\ntook: 600 of 60000' "$H")"; rr_put "$Q" cases-alpha.xml "$(rr_cases $(for r in $R3; do echo "$r=pass"; done) | sed 's/time="1"/time="1500"/')"; send "$Q"
tw_closed S01; cl_ask; [ "$(grep -c '^chunk	p1c[0-9]' "$K/ask")" -ge 3 ] || fail "a full run's parts grew: $(cat "$K/ask")"; [ ! -f "$K/s1ask" ] || cl_s1
awk -F'\t' '$1 == "chunk"' "$K/ask" > "$T/ch"; while IFS=$TAB read -r _w c e rows <&3; do ROWS=$rows; rq "$c-1" "$X" "$e" $(if [ "$c" = p1cx ]; then echo test_other=pass; else allof pass; fi); done 3< "$T/ch"; fetch; cs decide --stage 1
cl_d1; cl_cs; n=$(grep -c '^chunk	p1c[0-9]' "$K/cs/ask"); [ "$n" = "$(wc -w < "$K/cs/rows" | awk '{ print $1 / 2 }')" ] && [ "$n" -ge 2 ] || fail "a staging run's parts grew: $(cat "$K/cs/ask")"
[ "$(awk -F'\t' '$3 == "took"' .vid/results/speed.txt | wc -l | tr -d ' ')" = 3 ] || fail 'not the newest three are kept'
exit 0
