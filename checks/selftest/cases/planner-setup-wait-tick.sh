#!/bin/sh
# Purpose: selftest case — the setup's wait tick, the seconds between two checks of the round's wait (checks/planner.sh setup
# wait-tick). On the planner's toy (fixtures/planner-toy.sh): `setup wait-tick 120 --words …` records `wait-tick: 120` in
# .vid/tw/settings and its setup-answered line; 30 and 600, the ends, record; 10, 900, x and 1.5 are refused, nothing written;
# `default` takes the line out. Env: CHECKS.
set -eu
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "planner-setup-wait-tick: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
. "$CHECKS/selftest/fixtures/planner-toy.sh"
pt_toy "$T/toy"
st() { RC=0; sh "$CHECKS/planner.sh" setup wait-tick "$1" --words 'check every two minutes' > "$T/out" 2>&1 || RC=$?; }
tick() { sed -n 's/^wait-tick: //p' .vid/tw/settings 2>/dev/null; }
st 120; [ "$RC" = 0 ] && [ "$(tick)" = 120 ] || fail "wait-tick 120 was not recorded ($RC)"
grep -q '^setup-answered key=wait-tick value="120" ' .vid/plan/setup || fail 'no setup-answered line for wait-tick'
for v in 30 600; do st "$v"; [ "$RC" = 0 ] && [ "$(tick)" = "$v" ] || fail "wait-tick $v was not recorded ($RC)"; done
[ "$(grep -c '^wait-tick:' .vid/tw/settings)" = 1 ] || fail 'wait-tick: is written more than once'
cp .vid/tw/settings "$T/s0"; cp .vid/plan/setup "$T/u0"
for v in 10 900 x 1.5 29 601; do st "$v"; [ "$RC" != 0 ] || fail "wait-tick $v was recorded"
  cmp -s "$T/s0" .vid/tw/settings && cmp -s "$T/u0" .vid/plan/setup || fail "the refused wait-tick $v wrote something"; done
st default; [ "$RC" = 0 ] && [ -z "$(tick)" ] || fail "wait-tick default did not take the line out ($RC)"
exit 0
