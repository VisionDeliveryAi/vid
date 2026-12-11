#!/bin/sh
# Purpose: selftest case — the round says a step's stop once (a step's convergence, R4), in GitHub manual (fixtures/accept.sh): the ticket
# decided at one commit of main with ROW-001 passing, then at a later commit with ROW-001 failing too, which goes backwards: `round.sh
# accept` prints its `decided` line, then `stopped #<n> <commit 12> — it went backwards, 0 of 2 accepted, 1 before`, the posted decision
# holding the `stopped —` line. The same accept again prints neither; a ruling on one stopped row decided again at that commit prints the
# `decided` line and no `stopped` line. Env: CHECKS.
set -eu
unset VID_CALLER CLAUDE_CODE_SESSION_ID 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "round-stop-line: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the manual toy could not be made'
ac_red; h=$(printf %s "$AC_C" | cut -c1-12); ac_head "$AC_C" 1 ROW-001=pass ROW-012=fail:x; ac_grade "$AC_C"; ac_ask "$AC_C"; ac_round accept "$AC_N"; [ "$RC" = 0 ] || fail "accept exited $RC"
grep -q "^decided #$AC_N $h ticket: not yet" "$T/out" || fail 'the scene is wrong: no not-yet decision at the first commit'; ! grep -q '^stopped ' "$T/out" || fail 'a stopped line at the first decision'
tk_dev 'the next'; C2=$(git -C "$T/dev" rev-parse HEAD); h2=$(printf %s "$C2" | cut -c1-12); ac_head "$C2" 1 ROW-001=fail:x ROW-012=fail:x; ac_ask "$C2"; ac_round accept "$AC_N" "$C2"; [ "$RC" = 0 ] || fail "accept at the second commit exited $RC"
grep -q "^decided #$AC_N $h2 " "$T/out" || fail 'no decided line at the second commit'
grep -qx "stopped #$AC_N $h2 — it went backwards, 0 of 2 accepted, 1 before" "$T/out" || fail 'no stopped line after the decided line'
[ "$(grep -n '^stopped ' "$T/out" | cut -d: -f1)" -gt "$(grep -n '^decided ' "$T/out" | cut -d: -f1)" ] || fail 'the stopped line does not follow the decided line'
ac_last | grep -q '^stopped — it went backwards, 0 of 2 accepted, 1 before: ' || { ac_last > "$T/out"; fail 'the posted decision has no stopped line'; }
ac_round accept "$AC_N" "$C2"; [ "$RC" = 0 ] || fail "accept again exited $RC"; ! grep -q '^stopped ' "$T/out" || fail 'the unchanged decision said the stop again'
sh "$CHECKS/decide.sh" rule ROW-012 limit > /dev/null 2>&1 || fail 'the ruling on ROW-012 was refused'; ac_ask "$C2"; ac_round accept "$AC_N" "$C2"; [ "$RC" = 0 ] || fail "accept after a ruling exited $RC"
grep -q "^decided #$AC_N $h2 " "$T/out" || fail 'the scene is wrong: the ruling did not change the decision'; ! grep -q '^stopped ' "$T/out" || fail 'a ruling on one stopped row said the stop again'
exit 0
