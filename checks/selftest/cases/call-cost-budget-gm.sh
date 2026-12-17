#!/bin/sh
# Purpose: selftest case — the call-cost budget court, GitHub manual (CALL-COST-DESIGN §3.4, §10.3; part 1). A GitHub manual project
# is generated at two sizes (fixtures/call-cost.sh: cc_size 1, and 2, twice it), and on each the work of these operations is
# counted (G W X N D H, §3.2): the refresh's check; a /vid next call with nothing new (after one call before it), each of its parts
# and its sum; the call naming one amendment, after a recorded plan change moving a row between two open tickets of one stage
# (and a call that listed it); the call naming two team-change moves, after the team took two tests off a ticket on GitHub (and a
# call that listed them), each done; and last one step of ViD's own work, switched on, with nothing owed (cc_own). Every count is held
# to its line of fixtures/call-cost-budgets (cc_court): over its budget, a constant that differs between the sizes, a growth past its
# slope, or an operation that failed fails the case, naming the operation, the unit, the count and the budget. The counts of both sizes
# are printed. Env: CHECKS.
# selftest-limit: 3600 s — 1187 s alone, stopped at the default limit in the suite (the runner's rule, ×3)
# selftest-reads: the files checks/selftest/fixtures/call-cost-budgets — the budgets the counts are held to
set -eu
TOP=$(mktemp -d); trap 'rm -rf "$TOP"' EXIT
fail() { echo "call-cost-budget-gm: $*" >&2; exit 1; }
size() ( T=$TOP/k$1; HOME=$T/home; mkdir -p "$T" "$HOME"; GIT_CONFIG_GLOBAL=/dev/null; export T HOME GIT_CONFIG_GLOBAL; unset CLAUDE_CODE_SESSION_ID 2>/dev/null || :
  . "$CHECKS/selftest/fixtures/call-cost.sh"; cc_size "$1"; cc_gen "$T/proj" || exit 1; cc_shims "$T/shims"
  CC_TABLE=/dev/null cc_call warm > /dev/null; CC_TABLE=$TOP/c$1; export CC_TABLE
  cc_run gm-refresh sh "$CHECKS/refresh.sh" --check > /dev/null
  cc_call gm-call > /dev/null
  # one amendment: the first ROW row of the first open step moved into the next, both of stage 1
  a=$(sed -n "$(( $1 + 1 ))p" "$T/cc-reg" | cut -d' ' -f2); b=$(sed -n "$(( $1 + 2 ))p" "$T/cc-reg" | cut -d' ' -f2); cc_amend "$a" "$b" || exit 1
  CC_TABLE=/dev/null cc_call listing > /dev/null; grep -q "^move	amend	#$(cc_tn "$a")" "$T/cc-call/lines.out" || { echo "no amend move of #$(cc_tn "$a") listed" >&2; exit 1; }
  n=$(cc_tn "$a"); cc_call gm-amend amend "#$n" "Yes, amend #$n" > /dev/null
  grep -q "^done amend #$n" "$T/cc-call/show.out" || { echo "the amendment of #$n was not done: $(grep -v '^[[:space:]]*$' "$T/cc-call/show.out" | tail -n 2)" >&2; exit 1; }
  # two tests the team took off a ticket, named in the next call
  m=$(cc_tn "$b"); cc_drop2 "$m"; set -- $CC_DROP; [ $# = 2 ] || { echo "no two tests to drop from #$m" >&2; exit 1; }
  CC_TABLE=/dev/null cc_call listing > /dev/null
  cc_call gm-twomove team-change "#$m" "$1" yes "Yes, move them" -- team-change "#$m" "$2" yes "Yes, move them" > /dev/null
  [ "$(grep -c "^done team-change #$m" "$T/cc-call/show.out")" = 2 ] || { echo "the two-test move on #$m was not done twice: $(grep -v '^[[:space:]]*$' "$T/cc-call/show.out" | tail -n 2)" >&2; exit 1; }
  cc_own gm-own > /dev/null || exit 1 )
size 1 || fail 'size 1 could not be generated or run'
size 2 || fail 'size 2 could not be generated or run'
echo '--- counts at size 1'; cat "$TOP/c1"; echo '--- counts at size 2'; cat "$TOP/c2"
T=$TOP/top; mkdir -p "$T"; . "$CHECKS/selftest/fixtures/call-cost.sh"
grep '^gm-' "$CHECKS/selftest/fixtures/call-cost-budgets" > "$TOP/b" || fail 'the budgets file holds no gm- line'
cc_court "$TOP/b" "$TOP/c1" "$TOP/c2" || fail 'a count passed its budget (the lines above)'
# the court convicts: one budget planted below its count is named
awk '$1 " " $2 == "gm-call G" { $3 = 0 } { print }' "$TOP/b" > "$TOP/b0"; cc_court "$TOP/b0" "$TOP/c1" "$TOP/c2" > "$TOP/o" && fail "a budget below its count passed"
grep -q "^over gm-call G: " "$TOP/o" || fail "the planted budget is not named: $(head -n 1 "$TOP/o")"
echo 'call-cost-budget-gm: ok'
