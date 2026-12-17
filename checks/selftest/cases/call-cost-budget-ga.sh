#!/bin/sh
# Purpose: selftest case — the call-cost budget court, GitHub auto (CALL-COST-DESIGN §3.4, §8.2, §10.3; part 1). The writer's toy
# grown as round-large-quick grows it (fixtures/call-cost.sh cc_ga), at two sizes: 10 steps of 20 rows, 5 merged and 230 landed
# lines; and twice that. On each the work of the round's operations is counted (G W X N D H, §3.2): close.sh owed and why,
# round.sh step, one idle wait tick, round.sh next and next again, and ViD's console, which each save makes. Every count is held to
# its line of fixtures/call-cost-budgets (cc_court), as call-cost-budget-gm holds GitHub manual's. The counts of both sizes are
# printed. Env: CHECKS.
# selftest-reads: the files checks/selftest/fixtures/call-cost-budgets — the budgets the counts are held to
set -eu
TOP=$(mktemp -d); trap 'rm -rf "$TOP"' EXIT
fail() { echo "call-cost-budget-ga: $*" >&2; exit 1; }
size() ( T=$TOP/k$1; HOME=$T/home; mkdir -p "$T" "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; export T HOME GIT_CONFIG_GLOBAL; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || :
  . "$CHECKS/selftest/fixtures/call-cost.sh"; cc_ga "$1" || exit 1; cc_shims "$T/shims"; CC_TABLE=$TOP/c$1; export CC_TABLE
  cc_round ga > /dev/null )
size 1 || fail 'size 1 could not be generated or run'
size 2 || fail 'size 2 could not be generated or run'
echo '--- counts at size 1'; cat "$TOP/c1"; echo '--- counts at size 2'; cat "$TOP/c2"
T=$TOP/top; mkdir -p "$T"; . "$CHECKS/selftest/fixtures/call-cost.sh"
grep '^ga' "$CHECKS/selftest/fixtures/call-cost-budgets" > "$TOP/b" || fail 'the budgets file holds no ga line'
cc_court "$TOP/b" "$TOP/c1" "$TOP/c2" || fail 'a count passed its budget (the lines above)'
# the court convicts: one budget planted below its count is named
awk '$1 " " $2 == "ga:next G" { $3 = 0 } { print }' "$TOP/b" > "$TOP/b0"; cc_court "$TOP/b0" "$TOP/c1" "$TOP/c2" > "$TOP/o" && fail "a budget below its count passed"
grep -q "^over ga:next G: " "$TOP/o" || fail "the planted budget is not named: $(head -n 1 "$TOP/o")"
echo 'call-cost-budget-ga: ok'
