#!/bin/sh
# Purpose: selftest case — in GitHub manual, a report of one row under the next number does not hide the team's whole run of the same
# commit (PD-4), on GitHub manual's toy and the fake gh (fixtures/accept.sh): attempt 1 holds both rows of the ticket, one skipped;
# attempt 2 that one alone, passed: the ticket is accepted. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; HOME=$T/home; mkdir -p "$HOME"; export HOME
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "manual-partial-attempt: $*" >&2; cat "$T/out" .vid/results/step-*.txt >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; c12=$(printf %s "$AC_C" | cut -c1-12); ac_grade "$AC_C"
ac_report "run-$c12-1" 'A. Person' "$AC_C" 'all.xml=ROW-001=pass ROW-012=skip'; ac_report "run-$c12-2" 'A. Person' "$AC_C" 'all.xml=ROW-012=pass'
ac_ask "$AC_C"; ac_round step; ac_round accept "$AC_N"
grep -qx "decided #$AC_N $c12 ticket: accepted" "$T/out" || fail 'the second attempt, of one row, hides the row only the first holds'
exit 0
