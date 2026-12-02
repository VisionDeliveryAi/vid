#!/bin/sh
# Purpose: selftest case — a correction's red report runs the changed rows alone (FP-P4 §3, design 1). The test manager says
# that a correction before the builder's first commit takes a red report of the rows whose test it changed, as its hand-back
# names them, and no others, its `rows:` line those ids; the earlier red report still counts for the rest. The old words, a
# correction's "new red report" of every row, are gone. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
set -eu
R=$CHECKS/..; [ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-red-scoped: $*" >&2; exit 1; }
TM=$R/devagent/test-manager/SKILL.md
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
one "$TM" | grep -qF "first commit is a new tests-only commit and a new red report, and for each row" && fail 'a correction still takes a whole red report'
for w in "A correction before the builder's first commit is a new tests-only commit and a red report of the rows whose test the correction changed, as its hand-back names them, and no others" \
  '`--line "rows: <those ids>"`' 'The earlier red report still counts for the rest' 'for each row the newest report that lists it counts'; do
  one "$TM" | grep -qF -- "$w" || fail "the test manager lacks: $w"; done
echo 'devagent-red-scoped: ok'
