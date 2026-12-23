#!/bin/sh
# Purpose: selftest case — an inconclusive fault counts as evidence missing (FP-P4 §8). On the results reader's made-up reports, a row
# with no red, its test passing and its fault inconclusive: at its first decision `evidence missing — fault inconclusive, <report>`,
# not held, no halt and no line on the owner's list; at a second decision still inconclusive, the same head's next attempt or a new
# head, held, with its `i` halt and its line on the list; a later head that proves it releases it and drops its count, so it reads
# accepted, its halt gone and its count none. Line check: a transition inconclusive at its first decision, held only because its
# journey's own count is at its limit, gets no halt, and once that count is dropped reads evidence missing, not held. Review r1 (3): a journey whose first transition's inconclusive hold is released while its
# second lacks evidence leaves `held` in the handed record, failing, and leaves it when both pass. A row accepted on its proof,
# then a decision whose report was refused, twice at that head, then a head with no fault folder: accepted, its proof standing;
# one failing before the refused report still owes its break (PT-10). A head report with no commit line is
# refused with its reason, said once and not on the rows (PT-2). Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-inconclusive: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
RS=$CHECKS/results.sh; DS=$CHECKS/decide.sh; rr_project; : > .vid/RUN-STATE.md; printf 'repo: owner/code\nlabels-prefix:\n' > .vid/tw/settings
git init -q --bare "$T/code.git"; gh_fake; mv "$T/bin/gh" "$T/bin/gh-fake"
cat > "$T/bin/gh" <<'G'
#!/bin/sh
case "$1 $2 ${7:-}" in 'pr view labels') echo; exit 0 ;; 'pr view body') printf 'ticket: #x\n\nDecisions: none\n'; exit 0 ;; esac
exec "$(dirname "$0")/gh-fake" "$@"
G
chmod +x "$T/bin/gh"; mkdir -p "$T/gh/issues/3/comments" "$T/gh/prs/4/comments" "$T/gh/prs/6/comments" "$T/gh/prs/8/comments" .vid/round; echo OPEN > "$T/gh/issues/3/state"
for n in 3 4 5 6 7 8 9 10; do echo "$n" > "$T/w/n$n"; git -C "$T/w" add -A; rr_git -C "$T/w" commit -qm "n$n"; eval "C$n=\$(git -C \"\$T/w\" rev-parse HEAD)"; done; git -C "$T/w" push -q "$T/p/.vid/code" main
is() { grep -q "^$1 $2" "$T/out" || fail "no line: $1 $2"; }
n() { awk -v r="$1" '$1 == r { c++ } END { print c + 0 }' .vid/decide/counts; }
# rep <pull request> <commit> <attempt> inc|prov: a head report, every test passing, ROW-001's fault inconclusive or proven; no red report is sent
rep() { h=$(printf %s "$2" | cut -c1-12); A=pr-$1-$h-$3; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$2")"; rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"
  case $4 in inc) rr_put "$A" faults/ROW-001/inconclusive.txt 'it would not plant' ;; prov) rr_put "$A" faults/ROW-001/control.txt ROW-009; rr_put "$A" faults/ROW-001/cases-alpha.xml "$(rr_cases ROW-001=fail:x ROW-009=pass)" ;; esac; rr_send "$A"; }
dc() { sh "$RS" read --ticket 3 --pr "$1" --head "$2" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr "$1" --head "$2" > "$T/out" 2>&1 || fail 'decide failed'; }
ql() { printf 'open\t%s\t3\t%s\tfalse\t\t\t\t\t\n' "$1" "$2" > .vid/round/read; sh "$CHECKS/queue.sh" list > "$T/ql" 2> "$T/qe" || { cat "$T/qe" > "$T/out"; fail 'queue list failed'; }; }
# the first decision: evidence missing, counted once, not held, nothing for the owner
h=$(printf %s "$C3" | cut -c1-12); rep 4 "$C3" 1 inc; dc 4 "$C3"
is ROW-001 "evidence missing — fault inconclusive, pr-4-$h-1"; ! grep -q '^ROW-001 held' "$T/out" || fail 'an inconclusive fault held the row at its first decision'
! grep -q '	ROW-001	' .vid/decide/halted || fail 'a halt at the first decision'; [ "$(n ROW-001)" = 1 ] || fail "the count is $(n ROW-001), not 1"
ql 4 "$C3"; ! grep -q '	held:ROW-001	' "$T/ql" || fail 'the owner is asked about an inconclusive fault at its first decision'
# the same head's next attempt, still inconclusive: held, its i halt, its line on the list
rep 4 "$C3" 2 inc; dc 4 "$C3"; is ROW-001 "held — evidence missing — fault inconclusive, pr-4-$h-2"; grep -qx "4	ROW-001	i" .vid/decide/halted || fail 'no inconclusive halt at the limit'
ql 4 "$C3"; grep -q '	held:ROW-001	' "$T/ql" || { cp "$T/ql" "$T/out"; fail 'the held row is not on the owner list'; }
# a later head that proves it: released, its count dropped, accepted
rep 4 "$C4" 1 prov; dc 4 "$C4"; is ROW-001 'accepted$'
! grep -q '	ROW-001	' .vid/decide/halted || fail "the proof left the halt: $(cat .vid/decide/halted)"; [ "$(n ROW-001)" = 0 ] || fail "the release left the count at $(n ROW-001)"
# a new head as the second decision: held there
rm -rf .vid/decide; rep 6 "$C5" 1 inc; dc 6 "$C5"; is ROW-001 'evidence missing — fault inconclusive'
h=$(printf %s "$C6" | cut -c1-12); rep 6 "$C6" 1 inc; dc 6 "$C6"; is ROW-001 "held — evidence missing — fault inconclusive, pr-6-$h-1"; grep -qx "6	ROW-001	i" .vid/decide/halted || fail 'no inconclusive halt at a new head'
# a journey: T1 held for an inconclusive fault; T1 proven while T2 has no case; then both pass
jrep() { h=$(printf %s "$2" | cut -c1-12); A=pr-8-$h-$1; rr_put "$A" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$2")"
  if [ "$4" = none ]; then rr_put "$A" cases-alpha.xml "$(rr_cases ROW-001=pass ROW-002-T1=pass HOS-001=pass RULE-001=pass ROW-009=pass)"; else rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_put "$A" faults/ROW-002-T2/control.txt ROW-009; rr_put "$A" faults/ROW-002-T2/cases-alpha.xml "$(rr_cases ROW-002-T2=fail:x ROW-009=pass)"; fi
  case $3 in inc) rr_put "$A" faults/ROW-002-T1/inconclusive.txt 'it would not plant' ;; prov) rr_put "$A" faults/ROW-002-T1/control.txt ROW-009; rr_put "$A" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-009=pass)" ;; esac; rr_send "$A"; dc 8 "$2"; }
hw() { sed -n 's/^row ROW-002 \([^ |]*\).*/\1/p' .vid/tw/handed 2>/dev/null | tail -n 1; }
rm -rf .vid/decide; jrep 1 "$C7" inc prov; jrep 2 "$C7" inc prov; is ROW-002-T1 'held — evidence missing — fault inconclusive'; [ "$(hw)" = held ] || fail "the journey is not held on the handed record: $(hw)"
jrep 1 "$C8" prov none; is ROW-002-T1 'accepted$'; is ROW-002-T2 'evidence missing'; [ "$(hw)" = failing ] || fail "a journey whose hold was released, one transition lacking evidence, reads $(hw), not failing"
jrep 1 "$C9" prov prov; is ROW-002-T1 'accepted$'; is ROW-002-T2 'accepted$'; [ -z "$(hw)" ] || fail "a journey whose transitions all pass reads $(hw) on the handed record"
# accepted, then a refused report, then a new head without that fault; and the same where the row failed first
nx() { h=$(printf %s "$C6" | cut -c1-12); A=pr-6-$h-1; rr_put "$A" results.txt 'by: TM'; rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_send "$A"; dc 6 "$C6"; is ROW-001 'evidence missing — report refused'; dc 6 "$C6"; is ROW-001 'evidence missing — report refused'
  rm -rf "$T/r/pr-6-$(printf %s "$C7" | cut -c1-12)-1"; rep 6 "$C7" 1 none; dc 6 "$C7"; }
rm -rf .vid/decide "$T"/r/pr-6-*; git --git-dir=.vid/code update-ref -d "refs/heads/vid-results/pr-6-$(printf %s "$C6" | cut -c1-12)-1"; rep 6 "$C5" 1 prov; dc 6 "$C5"; is ROW-001 'accepted$'; nx; is ROW-001 'accepted$'; [ "$(n ROW-001)" = 0 ] || fail 'the refused report still counts against an accepted row'
rm -rf .vid/decide; h=$(printf %s "$C5" | cut -c1-12); rep 6 "$C5" 1 prov; dc 6 "$C5"; rr_put "pr-6-$h-2" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$C5")"; rr_put "pr-6-$h-2" cases-alpha.xml "$(rr_cases ROW-001=fail:no ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass)"; rr_send "pr-6-$h-2"
dc 6 "$C5"; is ROW-001 'failing'; nx; is ROW-001 'evidence missing — no fault folder\|held — evidence missing — no fault folder'; rm -rf "$T"/r/pr-6-*
# a refused report: its reason once, beside every row's `report refused`
h=$(printf %s "$C10" | cut -c1-12); A=pr-8-$h-1; rr_put "$A" results.txt 'by: TM'; rr_put "$A" cases-alpha.xml "$(rr_cases $RR_ALL)"; rr_send "$A"; rm -rf .vid/decide; dc 8 "$C10"; is ROW-001 "evidence missing — report refused, $A"
[ "$(grep -c 'names no commit' "$T/out")" = 1 ] && grep -qx "report left out — vid-results/$A: results.txt names no commit; put that right and send the report again as its next attempt" "$T/out" || fail 'a refused report is not said once with its reason'; rm -rf "$T/r/$A"
# line check (§8): held only by its journey's count at its limit, an inconclusive transition gets no halt; that count dropped, it is not held
for h in "$C7" "$C8" "$C9"; do for k in 1 2; do git --git-dir=.vid/code update-ref -d "refs/heads/vid-results/pr-8-$(printf %s "$h" | cut -c1-12)-$k" 2>/dev/null || :; done; done   # else their proofs, at heads now on no record, stand
rm -rf .vid/decide; mkdir -p .vid/decide; printf 'ROW-002 x1\nROW-002 x2\n' > .vid/decide/counts; jrep 1 "$C10" inc prov; is ROW-002-T1 'held — evidence missing — fault inconclusive'
! grep -q '	ROW-002-T1	i' .vid/decide/halted || fail "a hold by its journey's count wrote the inconclusive halt: $(cat .vid/decide/halted)"
grep -v '^ROW-002 ' .vid/decide/counts > "$T/c" || :; cp "$T/c" .vid/decide/counts; dc 8 "$C10"; h=$(printf %s "$C10" | cut -c1-12)
grep -qx "ROW-002-T1 evidence missing — fault inconclusive, pr-8-$h-1" "$T/out" || fail 'the transition, its journey released, is not evidence missing alone'
exit 0
