#!/bin/sh
# Purpose: selftest case — the trend at every decision (a step's convergence, R1). Two heads of one ticket on a pull request of its own
# (fixtures/results-reports.sh rr_hold): the first decision's line `trend — 1 of 4 decisions: <a> of <n> rows accepted`; at the second head a
# row accepted at the first now fails and another passes: `2 of 4 decisions: <a> of <n> rows accepted, <a'> at <head 1>; reopened: <row>`;
# that head decided again keeps the second decision, and head 1 decided again after it is the first decision still, with no head before it and no stop; .vid/decide/trend holds one line a head. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-trend: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
rr_hold; rr_good; mkdir -p "$T/gh/prs/6/comments"
nh() { rr_git -C "$T/w" commit -q --allow-empty -m "$1"; X=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; h=$(printf %s "$X" | cut -c1-12); }
d6() { sh "$RS" read --ticket 3 --pr 6 --head "$X" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr 6 --head "$X" > "$T/out" 2>&1 || fail 'decide failed'; }
r6() { rr_put "pr-6-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$X")"; rr_put "pr-6-$h-1" cases-alpha.xml "$(rr_cases "$@")"; rr_put "pr-6-$h-1" faults/ROW-002-T1/control.txt ROW-009; rr_put "pr-6-$h-1" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-009=pass)"; rr_send "pr-6-$h-1"; d6; }
tl() { grep '^trend — ' "$T/out" || true; }
J='ROW-002-T1=pass ROW-002-T2=pass ROW-009=pass HOS-001=pass'
rm -rf .vid/decide; nh t1; r6 ROW-001=fail:a RULE-001=pass $J; h1=$h; X1=$X
L1=$(tl); [ "$(printf '%s\n' "$L1" | grep -c .)" = 1 ] || fail "the first decision has not one trend line: $L1"
printf '%s\n' "$L1" | grep -Eq '^trend — 1 of 4 decisions: [0-9]+ of [0-9]+ rows accepted$' || fail "the first decision's trend line: $L1"
A1=$(printf '%s\n' "$L1" | sed 's/^.*: \([0-9]*\) of \([0-9]*\) rows.*/\1/'); N1=$(printf '%s\n' "$L1" | sed 's/^.*: \([0-9]*\) of \([0-9]*\) rows.*/\2/')
grep -q '^RULE-001 accepted$' "$T/out" || fail 'the scene is wrong: RULE-001 is not accepted at head 1'
grep -q '^ROW-001 failing' "$T/out" || fail 'the scene is wrong: ROW-001 is not failing at head 1'
nh t2; r6 ROW-001=pass RULE-001=fail:c $J; h2=$h
grep -q '^RULE-001 .*failing, a product failure' "$T/out" || fail 'the scene is wrong: RULE-001 is not failing at head 2'
L2=$(tl); A2=$(printf '%s\n' "$L2" | sed 's/^.*: \([0-9]*\) of \([0-9]*\) rows.*/\1/')
[ "$L2" = "trend — 2 of 4 decisions: $A2 of $N1 rows accepted, $A1 at $h1; reopened: RULE-001" ] || fail "the second decision's trend line: $L2"
! grep -q '^stopped — ' "$T/out" || [ "$A2" -lt "$A1" ] || fail 'a decision that did not go backwards stopped'
d6; [ "$(tl)" = "$L2" ] || fail "head 2 decided again changed its trend line: $(tl)"
X2=$X; X=$X1; d6; tl | grep -Eq '^trend — 1 of 4 decisions: [0-9]+ of [0-9]+ rows accepted$' || fail "head 1 decided again after head 2 is not the first decision with no head before it: $(tl)"; ! grep -q '^stopped — ' "$T/out" || fail 'head 1 decided again stopped'; X=$X2
[ "$(awk -F'\t' '$1 == 3' .vid/decide/trend | grep -c .)" = 2 ] || fail "the trend record has not one line a head: $(cat .vid/decide/trend)"
awk -F'\t' -v h="$h1" '$1 == 3 && $3 == h && $4 == 1' .vid/decide/trend | grep -q . || fail 'no trend record of the first decision'
awk -F'\t' -v h="$h2" '$1 == 3 && $3 == h && $4 == 2' .vid/decide/trend | grep -q . || fail 'no trend record of the second decision'
grep -q '^trend — 2 of 4 decisions' ".vid/decide/pr-6-$h2.txt" || fail 'the decision file has no trend line'
exit 0
