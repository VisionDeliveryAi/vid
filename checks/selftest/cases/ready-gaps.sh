#!/bin/sh
# Purpose: selftest case — DevAgent's check before its ask, `run.sh ready` (the testing strategy, amendment 1, R), on made-up reports
# in a local bare repository as origin. Each of the four kinds planted alone gives its own gap line, exit 1: no head report (none at
# the head, its newest attempt not whole, or one naming another commit), a needed fault with no folder, no grade report, no sort report
# while the grade holds a line to sort, a row with no case of it. A complete set gives `ready`, exit 0. A known limit and a deploy-owed
# row give no gap; a row with one part under *Not shown here* and no case for the rest gives one. A follow-up ticket with no grade gives
# no gap, nor a grade with no line to sort and no sort. A record, a head or a ticket it cannot read is not checked, exit 2. Skips where
# devagent/ is absent. Env: CHECKS.
set -eu
[ -d "$CHECKS/../devagent" ] || { echo 'needs devagent/'; exit 77; }
RUN=$CHECKS/../devagent/test-manager/run.sh
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "ready-gaps: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
rr_project; W=$T/work; mkdir -p "$W/tickets"; printf 'repo: %s/p/.vid/code\n' "$T" > "$W/dev-setup.txt"; O="git --git-dir=$T/p/.vid/code"
# the plain ticket, DevAgent's own copy of the published one, asking T5
plain() { awk '{ print } $0 == "## Roles" { print ""; print "- T5 (GR, SR): at the ticket'"'"'s first head alone, two graders." }' ".vid/tw/out/issue-$1.md" > "$W/tickets/$1-plain.md"; }
rd() { RC=0; sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 3 --pr 4 --head "${1:-$RR_H}" > "$T/out" 2>&1 || RC=$?; }
is() { [ "$RC" = 1 ] && [ "$(cat "$T/out")" = "$1" ] || fail "not just '$1' with exit 1 (exit $RC)"; }
ok() { [ "$RC" = 0 ] && [ "$(cat "$T/out")" = ready ] || fail "not ready with exit 0 after $1 (exit $RC)"; }
del() { $O update-ref -d "refs/heads/vid-results/$1"; }
plain 3; rr_good; H=$RR_H12; A=pr-4-$H-2
# the complete set: the head report again, with the needed faults of ROW-002-T1 and HOS-001
mkdir -p "$T/r/$A"; cp "$T/r/pr-4-$H-1/results.txt" "$T/r/pr-4-$H-1/cases-alpha.xml" "$T/r/$A/"
fa() { rr_put "$A" "faults/$1/control.txt" ROW-001; rr_put "$A" "faults/$1/cases-alpha.xml" "$(rr_cases "$1=fail:x&#10;vid-forbidden-effect: $1" ROW-001=pass)"; }
fa ROW-002-T1; fa HOS-001; rr_send "$A"; rd; ok 'the complete set'
# the deploy-owed rows, DIF-001 and SEAM-001, have no case in any report and give no gap: the line above shows it
# no head report: none at the head; its newest attempt not whole; one naming another commit
del "pr-4-$H-1"; del "$A"; rd; is 'gap ticket — no head report'
rr_send "pr-4-$H-1"; rr_send "$A"; B=pr-4-$H-3; mkdir -p "$T/r/$B"; cp "$T/r/$A/results.txt" "$T/r/$B/"; printf '<?xml version="1.0"?><testsuite name="toy">\n<testcase name="ROW-001" time="1"/>\n' > "$T/r/$B/cases-alpha.xml"
rr_send "$B"; rd; is 'gap ticket — no head report'; del "$B"; rd; ok 'the cut-off attempt'
cp "$T/r/$A/cases-alpha.xml" "$T/r/$B/"; printf 'by: TM\ncommit: %s\n' "$RR_H2" > "$T/r/$B/results.txt"; rr_send "$B"; rd; is 'gap ticket — no head report'; del "$B"
# a needed fault with no folder: ROW-002-T1's alone
rm -rf "$T/r/$A/faults/ROW-002-T1"; rr_send "$A"; rd; is 'gap ROW-002-T1 — no fault folder'; fa ROW-002-T1; rr_send "$A"; rd; ok 'the fault again'
# no grade report; then no sort report while the grade holds a line to sort (SEAM-001 unclear)
del "grade-pr-4-$H-1"; rd; is 'gap ticket — no grade report'; rr_send "grade-pr-4-$H-1"
del "sort-pr-4-$H-1"; rd; is 'gap ticket — no sort report'
# a grade with nothing to sort needs no sort
G=grade-pr-4-$H-1; cp -R "$T/r/$G" "$T/g-kept"; rr_put "$G" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-001 kept — seen\nSEAM-001 kept — seen\nfinding: bug — a stray route' "$RR_H")"; rr_send "$G"; rd; ok 'a grade with no line to sort'
rm -rf "$T/r/$G"; cp -R "$T/g-kept" "$T/r/$G"; rr_send "$G"; rr_send "sort-pr-4-$H-1"; rd; ok 'the sort again'
# a row with no case of it: one the newest attempt leaves out is read from the one before, so none holds it
C=pr-4-$H-4; mkdir -p "$T/r/$C"; cp -R "$T/r/$A/." "$T/r/$C/"; rr_put "$C" cases-alpha.xml "$(rr_cases ROW-002-T1=pass ROW-002-T2=pass HOS-001=pass RULE-001=pass ROW-009=pass)"; rr_send "$C"
rd; ok 'a row only the attempts before hold'; del "$A"; del "pr-4-$H-1"; rd; is 'gap ROW-001 — no case of it in the results'
# a known limit gives no gap
echo 'ROW-001 a known limit' > "$W/known-limits.txt"; rd; ok 'a known limit with no case'; rm -f "$W/known-limits.txt"
# a row with one part under Not shown here still needs a case for the rest
awk '$0 == "## Rows" && !d { print "## Read this first"; print ""; print "*Not shown here*"; print ""; print "- ROW-001 (2), the digest is sent late: it needs a real day. Shown by ROW-090."; print ""; d = 1 } { print }' "$W/tickets/3-plain.md" > "$T/pl"; cp "$T/pl" "$W/tickets/3-plain.md"
rd; is 'gap ROW-001 — no case of it in the results'; del "$C"; rr_send "pr-4-$H-1"; rr_send "$A"; plain 3
# a follow-up ticket with no grade gives no gap
awk '{ print } /^- kind: / && !d { print "- follows: #1"; d = 1 }' ".vid/tw/out/issue-3.md" > "$W/tickets/3-plain.md"
del "grade-pr-4-$H-1"; del "sort-pr-4-$H-1"; rd; ok 'a follow-up with no grade'; plain 3; rd; is 'gap ticket — no grade report'
# not checked: no record, a head that is no full id, no plain ticket
RC=0; sh "$RUN" ready --setup "$W/none.txt" --ticket 3 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] && grep -q 'no dev setup record' "$T/out" || fail "no record is not refused with exit 2 (exit $RC)"
RC=0; sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 3 --pr 4 --head "$H" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] || fail "a short head is not refused with exit 2 (exit $RC)"
RC=0; sh "$RUN" ready --setup "$W/dev-setup.txt" --ticket 9 --pr 4 --head "$RR_H" > "$T/out" 2>&1 || RC=$?; [ "$RC" = 2 ] && grep -q 'no plain ticket' "$T/out" || fail "no plain ticket is not refused with exit 2 (exit $RC)"
echo 'ready-gaps: ok'
