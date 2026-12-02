#!/bin/sh
# Purpose: selftest case — a helper's own runs (FP-P4 §4, §5 step 1). The fixer's own runs cover the job note's rows and the
# rows whose cases share a test file with them, never the whole ticket: the head run is the whole check; the old words, its
# own run of the ticket's other rows and regression rows, are gone; its hand-back says, after the rows, whether the rows run beside
# them passed, no longer whether the others stayed as they were. The setup pass, the builder, the fixer and the test author
# each hand back only once every run they started has ended, waited on with `run.sh wait`, a run given up on stopped with
# `run.sh stop`, and never say they wait on work of their own. Skips where devagent/ is absent (a project's layout). Env: CHECKS.
set -eu
R=$CHECKS/..; [ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-fixer-scope: $*" >&2; exit 1; }
A=$R/devagent/agents; SU=$R/devagent/test-manager/setup.md
one() { tr '\n' ' ' < "$1" | tr -s ' '; }
# the fixer's scope
one "$A/fixer.md" | grep -qF "ticket's other rows and regression rows" && fail 'the fixer still runs the whole ticket'
for w in "your own runs show the job note's rows passing, and the rows whose cases share a test file with them" \
  'never the whole ticket: the head run is the whole check'; do
  one "$A/fixer.md" | grep -qF -- "$w" || fail "the fixer lacks: $w"; done
# the fixer's hand-back: then whether the rows run beside them passed; the old words are gone
one "$A/fixer.md" | grep -qF 'then whether the rows run beside them passed' || fail 'the fixer hand-back lacks: then whether the rows run beside them passed'
one "$A/fixer.md" | grep -qF 'whether the others stayed as they were' && fail 'the fixer hand-back still reads: whether the others stayed as they were'
# every helper waits for its own runs
for f in "$SU" "$A/builder.md" "$A/fixer.md" "$A/test-author.md"; do
  for w in 'only once every run you started has ended, waited on with `run.sh wait`' 'a run you give up on, stop with `run.sh stop`' \
    'never says you wait on work of your own'; do
    one "$f" | grep -qF -- "$w" || fail "$(basename "$f") lacks: $w"; done; done
echo 'devagent-fixer-scope: ok'
