#!/bin/sh
# Purpose: selftest case — the test author's setup rule and the one test clock, in words. The test author's setup line
# (devagent/agents/test-author.md), the contract's setup paragraph (contract/CONTRACT.md) and the test-writing skill's
# ### Setup each say that, with the product running, an outcome a fail-if of the row names is the row's promise, never a door
# on the way: asserted, failing on its assertion, never setup:; that a check that a prerequisite is there is never the row's
# evidence; and that the run without the product is apart. The test author's line keeps its clause on a 404 on the way, and
# the format's sentence follows "before its row's own promise". ### Setup says one test clock drives dates, timers, queued
# delays and expiry alike, a test that waits on time uses it or names its real-time bound, and a clock that moves dates but
# not timers counts as two. Env: CHECKS.
# selftest-reads: the files devagent/agents/test-author.md, contract/CONTRACT.md, skills/vid-test-writing/SKILL.md — the texts it reads by name
set -eu
R=$(cd "$CHECKS/.." && pwd -P); [ -d "$R/skills" ] && [ -d "$R/devagent" ] || exit 77
fail() { echo "test-strength-text: $*" >&2; exit 1; }
TA=$R/devagent/agents/test-author.md; RF=$R/contract/CONTRACT.md; TWS=$R/skills/vid-test-writing/SKILL.md
[ -f "$RF" ] || fail 'no contract/CONTRACT.md'
# each text, its lines joined
ta() { awk '/^- A case that needs something the environment lacks/ { on = 1 } on && /^- / && !/^- A case that needs/ { exit } on' "$TA" | tr '\n' ' ' | tr -s ' '; }
rf() { awk '/^A case that needs something the test environment does not have/ { on = 1 } on && /^[[:space:]]*$/ { exit } on' "$RF" | tr '\n' ' ' | tr -s ' '; }
st() { awk '/^### Setup/ { on = 1; next } on && /^#/ { exit } on' "$TWS" | tr '\n' ' ' | tr -s ' '; }
has() { printf '%s' "$2" | grep -qF -- "$3" || fail "$1 lacks: $3"; }
for w in ta rf st; do X=$($w); [ -n "$X" ] || fail "$w: the text is not found"
  has "$w" "$X" 'With the product running, an outcome a fail-if of the row names (a '
  has "$w" "$X" ', a status, an absence) is the row'"'"'s promise, never a door on the way: '
  has "$w" "$X" 'a check that a prerequisite is there is set-up, never the row'"'"'s evidence'
  has "$w" "$X" 'the run without the product'
  printf '%s' "$X" | grep -qE 'the run without the product( \([^)]*\))? is apart' || fail "$w does not set the run without the product apart"
done
has ta "$(ta)" 'whatever the skill says of a 404 on the way to it'
for w in ta rf; do has "$w" "$($w)" 'it is asserted, and fails on its assertion, never `setup:`'; done
has st "$(st)" 'the test asserts it and fails on that assertion, never `setup:`'
rf | grep -qF "before its row's own promise. With the product running, an outcome a fail-if" || fail "the format's sentence does not follow \"before its row's own promise\""
st | grep -qF 'A setup failure is reported as setup, never as the row failing. With the product running' || fail "### Setup's sentence does not follow its setup-failure sentence"
X=$(st)
has st "$X" 'One test clock drives dates, timers, queued delays and expiry alike'
has st "$X" 'a test that waits on time uses it or names its real-time bound in its test argument'
has st "$X" 'a clock that moves dates but not timers counts as two clocks'
exit 0
