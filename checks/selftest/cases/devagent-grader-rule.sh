#!/bin/sh
# Purpose: selftest case — a rule over the tests has a break (FP-P4 §11). The grader's breaks are the smallest change that makes
# the row's fail-if true in what the fail-if speaks of: for a rule row whose census reads the tests and their fixtures alone, a
# planted test file or fixture its census convicts; for every other row, the product. The old words, a change to the product
# alone, are gone. The doors other DevAgents left in the code explain a door found there, to the grader and the second reviewer, and nothing
# of the run (SHARED-LISTS R4). Skips where devagent/ is absent (a project's layout). Env: CHECKS.
# selftest-reads: the files devagent/agents/grader.md, devagent/agents/second-reviewer.md — the documents it reads by name
set -eu
R=$CHECKS/..; [ -d "$R/devagent" ] || { echo 'needs devagent/'; exit 77; }
fail() { echo "devagent-grader-rule: $*" >&2; exit 1; }
B=$(awk '/^\*\*The breaks\.\*\*/ { on = 1 } on && /^$/ { exit } on' "$R/devagent/agents/grader.md" | tr '\n' ' ' | tr -s ' ')
[ -n "$B" ] || fail 'the grader has no breaks paragraph'
printf '%s' "$B" | grep -qF 'the smallest change to the product that makes' && fail 'the grader still breaks the product alone'
for w in "the smallest change that makes exactly that row's fail-if true, in what the fail-if speaks of" \
  'for a rule row whose census reads the tests and their fixtures alone, a planted test file or fixture its census convicts, and nothing else' \
  'for every other row, the product'; do
  printf '%s' "$B" | grep -qF -- "$w" || fail "the breaks lack: $w"; done
for f in grader second-reviewer; do F=$(tr '\n' ' ' < "$R/devagent/agents/$f.md" | tr -s ' ')
  printf '%s' "$F" | grep -qF 'those of *other DevAgents*' || fail "$f.md does not name the other DevAgents' doors"
  printf '%s' "$F" | grep -qF "they explain a door or switch you find in the code, and say nothing of this run's environment or of any result" || fail "$f.md does not say what the other DevAgents' doors are"; done
echo 'devagent-grader-rule: ok'
