#!/bin/sh
# Purpose: selftest case — a step's stop (a step's convergence, R2). On a pull request of its own (fixtures/results-reports.sh rr_hold),
# each scene from an empty record. The budget: a row failing at four heads, no stop at the first three decisions, the stop at 4 (the row held
# `held — the step stopped`, its halted `s` line, one stops line, the `stopped —` line, not yet); the same head decided again, no second
# stop; another ticket sharing the row, not stopped; a fifth head where the row passes, still held; `more 2` ruled, no stop at 6, a stop at 7. A `more 3` ruled before any stop, at
# the second decision: no stop at 4, a stop at 5. Backwards: a row accepted at head 1 failing at head 2 stops it there; rows only missing their
# evidence at head 2 are no stop. A ticket accepted at its fourth decision is not stopped. Env: CHECKS.
# selftest-limit: 2880 s — 342 s (plugin) and 955 s (project) at loads of 30 to 70, its first measured runs (the runner's rule, ×3)
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/tickets.sh"
. "$CHECKS/selftest/fixtures/results-reports.sh"
fail() { echo "decide-stop: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
rr_hold; rr_good; mkdir -p "$T/gh/prs/6/comments"
nh() { rr_git -C "$T/w" commit -q --allow-empty -m "$1"; X=$(git -C "$T/w" rev-parse HEAD); git -C "$T/w" push -q "$T/p/.vid/code" main; h=$(printf %s "$X" | cut -c1-12); }
d6() { sh "$RS" read --ticket 3 --pr 6 --head "$X" > /dev/null 2>&1; sh "$DS" decide --ticket 3 --pr 6 --head "$X" > "$T/out" 2>&1 || fail 'decide failed'; }
r6() { rr_put "pr-6-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$X")"; rr_put "pr-6-$h-1" cases-alpha.xml "$(rr_cases "$@")"; rr_put "pr-6-$h-1" faults/ROW-002-T1/control.txt ROW-009; rr_put "pr-6-$h-1" faults/ROW-002-T1/cases-alpha.xml "$(rr_cases ROW-002-T1=fail:x ROW-009=pass)"; rr_put "pr-6-$h-1" faults/HOS-001/inconclusive.txt 'it would not plant'; rr_send "pr-6-$h-1"; d6; }
hn() { rm -rf .vid/decide; for g in $(git --git-dir=.vid/code for-each-ref --format='%(refname)' 'refs/heads/vid-results/grade-pr-6-*' 'refs/heads/vid-results/sort-pr-6-*'); do git --git-dir=.vid/code update-ref -d "$g"; done; }
ns() { { cat .vid/decide/stops 2>/dev/null || true; } | grep -c . || true; }
nostop() { ! grep -q '^stopped — ' "$T/out" || fail "$1: a stopped line"; [ "$(ns)" = "${2:-0}" ] || fail "$1: $(ns) stops on record"; }
J='ROW-002-T1=pass ROW-002-T2=pass ROW-009=pass HOS-001=pass'; F="ROW-001=fail:a RULE-001=pass $J"
# the budget, and more after the stop
hn; nh a1; r6 $F; nostop 'the first decision'; grep -q '^trend — 1 of 4 decisions: ' "$T/out" || fail 'no trend line'
nh a2; r6 $F; nostop 'the second decision'; nh a3; r6 $F; nostop 'the third decision'; nh a4; r6 $F; h4=$h
grep -q '^ROW-001 held — the step stopped — failing, a product failure' "$T/out" || fail 'ROW-001 is not held by the stop'
grep -qx "6	ROW-001	s" .vid/decide/halted || fail 'no halted s line for ROW-001'
[ "$(ns)" = 1 ] || fail "not one stop on record: $(cat .vid/decide/stops)"
awk -F'\t' -v h="$h4" '$1 == 3 && $2 == 6 && $3 == h && $4 == 4 && $6 == "the budget is spent, 4 of 4"' .vid/decide/stops | grep -q . || fail "the stop's record: $(cat .vid/decide/stops)"
grep -qx "stopped — the budget is spent, 4 of 4: each row not accepted waits on the owner's ruling" "$T/out" || fail 'no stopped line'
sed -n 2p "$T/out" | grep -qx 'ticket: not yet' || fail 'the stop is not not yet'
d6; [ "$(ns)" = 1 ] || fail 'head 4 decided again recorded a second stop'
X4=$X; mkdir -p "$T/gh/prs/7/comments"; nh o1; rr_put "pr-7-$h-1" results.txt "$(printf 'by: TM\ncommit: %s\ncovers: RULE-001 2' "$X")"; rr_put "pr-7-$h-1" cases-alpha.xml "$(rr_cases ROW-001=pass RULE-001=pass $J)"; rr_send "pr-7-$h-1"
sh "$RS" read --ticket 5 --pr 7 --head "$X" > /dev/null 2>&1; sh "$DS" decide --ticket 5 --pr 7 --head "$X" > "$T/out" 2>&1 || fail 'ticket 5 decide failed'
! grep -q '^stopped — \|the step stopped' "$T/out" || fail "another ticket's decision reads ticket 3's stop"; X=$X4
nh a5; r6 ROW-001=pass RULE-001=pass $J; grep -q '^ROW-001 held — the step stopped — ' "$T/out" || fail 'ROW-001 passing at a later head lost the stop'
grep -q '^stopped — the budget is spent, 4 of 4' "$T/out" || fail 'the stopped line is gone before a ruling'; [ "$(ns)" = 1 ] || fail 'a fifth head with no failing row recorded a stop'
sh "$DS" rule ROW-001 more 2 > "$T/q" 2>&1 || { cat "$T/q" >&2; fail 'more 2 refused on the stopped row'; }; ! grep -q "	ROW-001	s" .vid/decide/halted || fail 'the ruling left the s line'
nh a6; r6 $F; nostop 'the sixth decision, within more 2' 1; grep -q '^trend — 6 of 7 decisions: ' "$T/out" || fail "the budget after more 2: $(grep '^trend' "$T/out")"
nh a7; r6 $F; [ "$(ns)" = 2 ] || fail 'no stop'; grep -q '^stopped — the budget is spent, 7 of 7' "$T/out" || fail 'no stopped line'
# more before any stop
hn; nh m1; r6 $F; nh m2; r6 $F; grep -q '^ROW-001 held' "$T/out" || fail 'the scene is wrong: ROW-001 is not held'
sh "$DS" rule ROW-001 more 3 > "$T/q" 2>&1 || { cat "$T/q" >&2; fail 'more 3 refused'; }
nh m3; r6 $F; nostop 'the third decision after more 3'; nh m4; r6 $F; nostop 'the fourth decision after more 3: the owner granted rounds to 5'
nh m5; r6 $F; [ "$(ns)" = 1 ] || fail 'no stop at the fifth decision after more 3 at 2'
# backwards
hn; nh b1; r6 $F; A1=$(sed -n 's/^trend — 1 of 4 decisions: \([0-9]*\) of .*/\1/p' "$T/out"); nh b2; r6 ROW-001=fail:a RULE-001=fail:c $J
grep -q '^RULE-001 held — the step stopped — failing' "$T/out" || fail 'the reopened RULE-001 is not held by the stop'
grep -q "^stopped — it went backwards, [0-9]* of [0-9]* accepted, $A1 before: " "$T/out" || fail 'no backwards stop'
grep -q '; reopened: RULE-001$' "$T/out" || fail 'the trend does not name the reopened row'
# rows only missing their evidence: no stop
hn; nh e1; r6 $F; nh e2; r6 ROW-001=fail:a; nostop 'evidence missing alone'
# accepted at the fourth decision: no stop
hn; nh c1; rr_put "grade-pr-6-$h-1" grade.txt "$(printf 'by: GR\ncommit: %s\nROW-001 kept — seen\nROW-002-T1 kept — seen\nROW-002-T2 kept — seen\nHOS-001 kept — seen\nRULE-001 kept — seen\nDIF-001 kept — seen\nSEAM-001 kept — seen' "$X")"; rr_send "grade-pr-6-$h-1"
r6 ROW-001=pass RULE-001=pass $J; nh c2; r6 ROW-001=pass RULE-001=pass $J; nh c3; r6 ROW-001=pass RULE-001=pass $J; nh c4; r6 ROW-001=pass RULE-001=pass $J
if sed -n 2p "$T/out" | grep -qx 'ticket: accepted'; then nostop 'an accepted fourth decision'; else ! grep -q '^stopped — ' "$T/out" || fail 'the fourth decision with no failing row stopped'; fi
exit 0
