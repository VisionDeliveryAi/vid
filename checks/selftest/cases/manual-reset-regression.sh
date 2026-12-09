#!/bin/sh
# Purpose: selftest case — a regression row a landing reset after the ticket's publication is not asked of that ticket, in GitHub
# manual, on the toy and the fake gh (fixtures/accept.sh), by results.sh read and decide.sh. The step ticket lists the rule row
# RULE-002 under `## Regression rows`; a landing after its publication resets RULE-002 and one of the ticket's own rows (ROW-012);
# results at a commit with no RULE-002 case: no RULE-002 line in the evidence or the decision, and the ticket is accepted; ROW-012,
# its own row, keeps its evidence from the publication. A second ticket, published after that landing and listing RULE-002 and the
# rule row RULE-001 (never reset) as regression rows, is still asked both: each is `evidence missing`. A third ticket, published
# before the landing and listing the same two, is asked RULE-001 and not RULE-002. Env: CHECKS.
# selftest-reads: its fixture alone — the toy, the fake gh and the reports it pushes
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "manual-reset-regression: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
row() { awk -F'\t' -v r="$1" '$1 == r { print $3 " " $4; exit }' "$T/ev"; }
rd() { sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1 || fail 'results-fetch failed'; sh "$CHECKS/results.sh" read --ticket "$1" --at "$2" > "$T/ev" 2>&1 || { cp "$T/ev" "$T/out"; fail "the read at $2 failed"; }; }
ac_project "$T/p" || fail 'the toy could not be made'
c12=$(printf %s "$AC_C" | cut -c1-12)
printf '\n## Regression rows\n\n- RULE-002\n' >> ".vid/tw/out/issue-$AC_N.md"
N3=$(gh_issue 'Step S04'); { mn_ticket "$N3" S04 step ROW-006; printf '\n## Engines\n\n- primary: alpha\n\n## Regression rows\n\n- RULE-001\n- RULE-002\n'; } > ".vid/tw/out/issue-$N3.md"
printf 'published %s kind=step step=S04 rows=ROW-006 at=2026-11-19T10:00:00Z\n' "$N3" >> .vid/tw/log
printf 'landed draft=1 ids=RULE-002,ROW-012 at=2026-11-19T12:00:00Z\n' >> .vid/tw/log
ac_good "$AC_C"; sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the round read failed'
rd "$AC_N" "$AC_C"; ! grep -q '^RULE-002	' "$T/ev" || { cp "$T/ev" "$T/out"; fail 'the reset regression row is still read for the ticket published before its landing'; }
[ "$(row ROW-012)" = 'red passed' ] || { cp "$T/ev" "$T/out"; fail "the ticket's own row, landed after its publication, lost its evidence: $(row ROW-012)"; }
sh "$CHECKS/decide.sh" decide --ticket "$AC_N" --at "$AC_C" > "$T/out" 2>&1 || fail 'the decision failed'
! grep -q '^RULE-002 ' "$T/out" || fail 'the decision holds a line for the reset regression row'
ac_round accept "$AC_N" "$AC_C"; [ "$RC" = 0 ] && grep -q "^accepted #$AC_N $c12" "$T/out" || fail "the ticket is not accepted for a regression row reset after it: exit $RC"
# a ticket published after the landing: its regression rows, reset before it or never, are asked
N2=$(gh_issue 'Step S03'); AC_N=$N2; { mn_ticket "$N2" S03 step ROW-006; printf '\n## Engines\n\n- primary: alpha\n\n## Regression rows\n\n- RULE-001\n- RULE-002\n'; } > ".vid/tw/out/issue-$N2.md"
printf 'published %s kind=step step=S03 rows=ROW-006 at=2026-11-20T09:00:00Z\n' "$N2" >> .vid/tw/log
_i=red-$N2-1; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-006' "$AC_RED")"; rr_put "$_i" cases-alpha.xml "$(rr_cases ROW-006=fail:no)"; ac_send "$_i"
ac_head "$AC_C" 1 ROW-006=pass; ac_grade "$AC_C" 'ROW-006 kept — seen'
sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the round read failed'; rd "$N2" "$AC_C"; sh "$CHECKS/decide.sh" decide --ticket "$N2" --at "$AC_C" > "$T/out" 2>&1 || fail 'the second decision failed'
grep -q '^RULE-001 evidence missing' "$T/out" || fail 'a regression row never reset is no longer asked'
grep -q '^RULE-002 evidence missing' "$T/out" || fail 'a regression row reset before the ticket was published is no longer asked'
# a ticket published before the landing: the reset row is not asked, the row never reset still is
AC_N=$N3; _i=red-$N3-1; rr_put "$_i" results.txt "$(printf 'by: TM\ncommit: %s\nrows: ROW-006' "$AC_RED")"; rr_put "$_i" cases-alpha.xml "$(rr_cases ROW-006=fail:no)"; ac_send "$_i"
ac_head "$AC_C" 1 ROW-006=pass; ac_grade "$AC_C" 'ROW-006 kept — seen'
sh "$CHECKS/round.sh" read > "$T/out" 2>&1 || fail 'the round read failed'; rd "$N3" "$AC_C"; sh "$CHECKS/decide.sh" decide --ticket "$N3" --at "$AC_C" > "$T/out" 2>&1 || fail 'the third decision failed'
grep -q '^RULE-001 evidence missing' "$T/out" || fail 'a regression row never reset is no longer asked of a ticket published before a landing'
! grep -q '^RULE-002 ' "$T/out" || fail 'the reset regression row is asked of a second ticket published before its landing'
exit 0
