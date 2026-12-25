#!/bin/sh
# Purpose: selftest case — the trial decision names what is not accepted (decide.sh decide --dry), on GitHub manual's toy and the fake gh
# (fixtures/accept.sh). A report that is not complete: one `not accepted <row>: <why>` line for each test it lacks or fails, an earlier step's
# test the ticket lists among them, and none for one that passes; with every test in, `review` and no such line; a request of the review
# holds the decision, and is named; with nothing in the way, nothing. The trial writes and posts nothing. Env: CHECKS.
set -eu
unset VID_CALLER 2>/dev/null || true
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
HOME=$T/home; export HOME; mkdir -p "$HOME"
. "$CHECKS/selftest/fixtures/accept.sh"
fail() { echo "decide-dry-names: $*" >&2; cat "$T/out" >&2 2>/dev/null; exit 1; }
ac_project "$T/p" || fail 'the toy could not be made'
kept() { ls .vid/decide/step-* .vid/decide/pr-* .vid/decide/rows 2>/dev/null || :; cat .vid/decide/counts .vid/decide/log .vid/decide/record .vid/decide/trend 2>/dev/null || :; }
try() { sh "$CHECKS/github.sh" own-refs > /dev/null 2>&1 || :; sh "$CHECKS/results.sh" read --ticket "$AC_N" --at "$1" > /dev/null 2>&1 || fail 'the reports could not be read'; kept > "$T/l0"; c0=$(ac_comments)
  sh "$CHECKS/decide.sh" decide --ticket "$AC_N" --at "$1" --dry > "$T/out" 2>&1 || fail 'the trial exited not 0'; kept > "$T/l1"; cmp -s "$T/l0" "$T/l1" && [ "$(ac_comments)" = "$c0" ] || { diff "$T/l0" "$T/l1" >&2; fail 'the trial wrote or posted something'; }; }
printf '\n## Regression rows\n\n- ROW-006\n' >> ".vid/tw/out/issue-$AC_N.md"
ac_report part 'A. Person' "$AC_C" 'u.xml=ROW-001=pass ROW-012=fail:broken'; ac_round read; sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1 || true
try "$AC_C"
[ "$(grep -c '^not accepted ' "$T/out")" = 2 ] && grep -q '^not accepted ROW-012: failing, .*its test failed' "$T/out" && grep -q '^not accepted ROW-006: .*no case of it' "$T/out" && ! grep -q 'ROW-001\|^review$' "$T/out" || fail 'the tests not accepted are not named, each with why'
[ "$(awk '{ if (length($0) > m) m = length($0) } END { print m }' "$T/out")" -le 160 ] || fail 'a line is not a few words'
# every test in: the review is what is missing, and nothing is named
tk_dev 'all in'; C=$(git -C "$T/dev" rev-parse HEAD); ac_report whole 'A. Person' "$C" 'u.xml=ROW-001=pass ROW-012=pass ROW-006=pass'; sh "$CHECKS/github.sh" results-fetch > /dev/null 2>&1; ac_round read
try "$C"; [ "$(cat "$T/out")" = review ] || fail 'a complete report is not said to lack the review alone'
# the review asks one test: it holds the decision, so it is named; the review with nothing to ask: nothing in the way
ac_grade "$C" 'ROW-001 breached product — it takes a second digest' 'ROW-012 kept — seen'; ac_sort "$C" 'ROW-001 test it — a second digest is refused — ROW-001 breached product — it takes a second digest'
try "$C"; grep -q '^request ROW-001 — a second digest is refused' "$T/out" && ! grep -q '^not accepted\|^review$' "$T/out" || fail 'a request that holds the decision is not named'
rm -rf .vid/decide/review; ac_grade "$C"; try "$C"; [ ! -s "$T/out" ] || fail 'a decision with nothing in its way says something'
echo 'decide-dry-names: ok'
