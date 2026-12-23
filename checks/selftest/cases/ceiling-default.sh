#!/bin/sh
# Purpose: selftest case — rule A's default (the testing strategy, part L): 120 unproven rows open at once where more than half of the
# inventory's ROW- rows carry `cases:`, 60 for any other, read alike by the planner's page and its flag (P12), by the admission in local
# develop, and by the warning of the GitHub modes; `.vid/budget`'s unverified-rows=, a raise on record, stands over each, and stacks=
# multiplies each. Env: CHECKS.
# selftest-reads: its fixtures alone — the planner's toy, and a plan of its own
set -eu
unset CLAUDE_CODE_SESSION_ID VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME="$T/home"; mkdir -p "$HOME"; export HOME
fail() { echo "ceiling-default: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
# the page
pt_toy "$T/toy"; ceiling() { sh "$CHECKS/planner.sh" page > "$T/out" 2>&1 || fail 'page failed'; grep -oE "Rule A's ceiling: [0-9]+ rows" .vid/plan/PLAN-PAGE.md | tr -dc 0-9; }
cases() { awk -F'|' '/^ROW-/ { $0 = $0 " | cases: [1] one; [2] two" } { print }' INVENTORY.md > "$T/i" && cat "$T/i" > INVENTORY.md; }
is() { c=$(ceiling); [ "$c" = "$1" ] || fail "the page: $c, not $1 ($2)"; }
is 60 'no cases'; echo 'unverified-rows=40' > .vid/budget; is 40 'a budget under'; echo 'stacks=2' > .vid/budget; is 60 'stacks alone'; echo 'unverified-rows=100' > .vid/budget; is 60 'a raise not on record'
printf 'plan-change what=other hash=0 decision=0 why="unverified-rows=100, as the owner said" at=2026-11-20T09:00:00Z\n' >> .vid/metrics-events; is 100 'a raise on record'
rm .vid/budget; cases; is 120 'cases'; echo 'unverified-rows=40' > .vid/budget; is 40 'a budget under, with cases'; echo 'unverified-rows=110' > .vid/budget; is 110 'no raise, with cases'; echo 'unverified-rows=150' > .vid/budget; is 120 'a raise not on record, with cases'; echo 'unverified-rows=100' > .vid/budget; is 100 'the owner'"'"'s number'
# the warning of the GitHub modes, its third field: the ceiling
mkdir -p .vid/tw; printf 'devagent: A | lanes: - | stage | engineer: e-a\n' >> .vid/tw/settings; printf 'step-start step=S01 plan=0 at=2026-11-30T09:00:00Z\n' >> .vid/metrics-events
warn() { sh "$CHECKS/plan.sh" rule-a 2> "$T/out" | awk -F'\t' 'NF == 4 { print $3; exit }'; }
is2() { c=$(warn); [ "$c" = "$1" ] || fail "the warning: '$c', not $1 ($2)"; }
rm .vid/budget; is2 120 'cases'; echo 'unverified-rows=100' > .vid/budget; is2 100 'the owner'"'"'s number'; rm .vid/budget; sed 's/ | cases: \[1\] one; \[2\] two$//' INVENTORY.md > "$T/i"; cat "$T/i" > INVENTORY.md; is2 60 'no cases'
. "$CHECKS/lib.sh"
# the reading itself: none, half, more than half; a line of no ROW-, or outside the block, counts nothing
inv() { printf '```vid-inventory\n'; i=0; while [ $i -lt "$1" ]; do i=$((i + 1)); echo "ROW-$i | behavior | a$([ $i -gt "$2" ] || echo ' | cases: [1] b')"; done; printf 'hostility | HOS-1 | a | cases: [1] b\n```\nROW-99 | x | cases: [1] b\n'; }
for x in '4 0 60' '4 2 60' '4 3 120' '4 4 120' '0 0 60'; do set -- $x; [ "$(inv "$1" "$2" | radef)" = "$3" ] || fail "radef: $x"; done
[ "$(radef < /dev/null)" = 60 ] || fail 'radef: no inventory'
# the admission of local develop: 30 rows out, then a step of 40; with cases it starts, and a budget of 50 holds it
. "$CHECKS/selftest/fixtures/gated-run.sh"
. "$CHECKS/selftest/fixtures/plan-run.sh"
plan_repo "$T/repo"; cp "$CHECKS/lib.sh" checks/; rows s1 1 30; rows s2 31 70
plan 'step S1 | name: first | modules: app/s1 | builds-on: - | rows: ROW-001..ROW-030' 'step S2 | name: second | modules: app/s2 | builds-on: - | rows: ROW-031..ROW-070' "shared: $PLANS_SHARED"; commit_all rows
sh checks/plan.sh change create 'two steps' --trigger initial --expect 'in order' > /dev/null; sh checks/plan.sh start S1 > "$T/out" 2>&1 || fail 'S1 was refused'
st() { RC=0; sh checks/plan.sh start S2 > "$T/out" 2>&1 || RC=$?; }
st; [ "$RC" != 0 ] && grep -q 'rule A: 70 unverified rows would exceed unverified-rows=60' "$T/out" || fail 'no cases: 70 rows are not over 60'
cases; commit_all 'the rows carry cases'
echo 'unverified-rows=50' > .vid/budget; st; [ "$RC" != 0 ] && grep -q 'would exceed unverified-rows=50' "$T/out" || fail 'the budget does not stand over the 120'; rm .vid/budget
st; [ "$RC" = 0 ] || fail 'with cases: 70 rows are not admitted'
exit 0
