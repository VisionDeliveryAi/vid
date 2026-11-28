#!/bin/sh
# Purpose: selftest case — GitHub manual with a registry (PARALLEL-DEVAGENTS §6, §0: the registry changes nothing in GitHub manual but the
# lane alias), on the manual toy and the fake gh (fixtures/accept.sh): .vid/tw/settings holds two `devagent:` lines, as a project switched
# from GitHub auto keeps them; a skeleton accepted with a report at its commit declaring `environments: 2` still writes the budget's
# stacks=2 and unverified-rows=120, as with no registry. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "devagent-manual-budget: $*" >&2; cat "$T/out" .vid/budget >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'; c12=$(printf %s "$AC_C" | cut -c1-12)
sed 's/^- kind: step$/- kind: skeleton/' ".vid/tw/out/issue-$AC_N.md" > "$T/i" && cat "$T/i" > ".vid/tw/out/issue-$AC_N.md"; sed "s/^published $AC_N kind=step /published $AC_N kind=skeleton /" .vid/tw/log > "$T/l" && cat "$T/l" > .vid/tw/log
printf 'devagent: toy-a | lanes: - | stage | engineer: ann\ndevagent: toy-b | lanes: - | engineer: bo\n' >> .vid/tw/settings
put() { rr_put "$1" results.txt "$(printf 'by: %s\ncommit: %s\n%s' "$2" "$3" "$4")"; rr_put "$1" suite.xml "$(rr_cases ROW-001=pass ROW-012=pass)"; ac_send "$1"; }
put ci-9 'A. Person' "$AC_C" "$(printf 'engines: alpha\nenvironments: 2')"
ac_grade "$AC_C"; ac_ask "$AC_C"; ac_round accept "$AC_N"; [ "$RC" = 0 ] && grep -qx "accepted #$AC_N $c12" "$T/out" || fail "the skeleton was not accepted: exit $RC"
grep -qx 'stacks=2' .vid/budget && grep -qx 'unverified-rows=120' .vid/budget || fail 'in GitHub manual a registry kept the environments a report declares out of the budget'
exit 0
